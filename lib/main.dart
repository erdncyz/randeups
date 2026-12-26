import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';

import 'config/firebase_config.dart';
import 'design_system/tokens/app_colors.dart';
import 'models/notification_model.dart';
import 'providers/language_provider.dart';
import 'providers/session.dart';
import 'providers/theme_provider.dart';
import 'screens/notifications_screen.dart';
import 'ui/kit.dart';
import 'widgets/auth_wrapper.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting();
  if (!kIsWeb) {
    await SystemChrome.setPreferredOrientations(
        [DeviceOrientation.portraitUp, DeviceOrientation.portraitDown]);
    await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  }
  await _boot();
}

Future<void> _boot() async {
  try {
    await FirebaseConfig.initializeFirebase();
    runApp(const RandeupsApp());
  } catch (e) {
    debugPrint('Startup failed: $e');
    runApp(const _StartupError());
  }
}

class RandeupsApp extends StatelessWidget {
  const RandeupsApp({super.key});

  @override
  Widget build(BuildContext context) => MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => ThemeProvider()),
          ChangeNotifierProvider(create: (_) => LanguageProvider()),
          ChangeNotifierProvider(create: (_) => Session()),
        ],
        child: const _App(),
      );
}

class _App extends StatefulWidget {
  const _App();
  @override
  State<_App> createState() => _AppState();
}

class _AppState extends State<_App> with WidgetsBindingObserver {
  final _navigator = GlobalKey<NavigatorState>();
  String? _userId;
  late final StreamSubscription<NotificationModel> _arrivals;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    context.read<Session>().addListener(_onSession);
    _arrivals = context.read<Session>().arrivals.listen(_announce);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _arrivals.cancel();
    super.dispose();
  }

  /// Uygulama açıkken gelen bildirimi üstte göster; dokununca ilgili yer açılır.
  void _announce(NotificationModel n) {
    final nav = _navigator.currentState;
    final overlay = nav?.overlay;
    if (nav == null || overlay == null) return;
    final english =
        context.read<LanguageProvider>().currentLanguage == 'en';
    final (title, message) = notificationText(n, english: english);
    showToast(overlay,
        title: title,
        message: message,
        icon: notificationLook(n.type, const AppColors(isDark: false)).$1,
        color: (c) => notificationLook(n.type, c).$2,
        fromTop: true,
        stay: const Duration(seconds: 5),
        onTap: () => openNotification(nav.context, n));
  }

  /// Giriş veya çıkışta açık alt ekranları kapatıp köke dön.
  void _onSession() {
    final id = context.read<Session>().userId;
    if (id == _userId) return;
    _userId = id;
    WidgetsBinding.instance.addPostFrameCallback(
        (_) => _navigator.currentState?.popUntil((r) => r.isFirst));
  }

  @override
  void didChangePlatformBrightness() =>
      context.read<ThemeProvider>().updateSystemTheme(
          WidgetsBinding.instance.platformDispatcher.platformBrightness);

  @override
  void didChangeLocales(List<Locale>? locales) {
    if (locales != null && locales.isNotEmpty) {
      context.read<LanguageProvider>().updateSystemLanguage(locales.first);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.watch<ThemeProvider>();
    final language = context.watch<LanguageProvider>().currentLanguage;
    return MaterialApp(
      title: 'Randeups',
      debugShowCheckedModeBanner: false,
      navigatorKey: _navigator,
      locale: language == 'en' ? const Locale('en', 'US') : const Locale('tr', 'TR'),
      supportedLocales: const [Locale('tr', 'TR'), Locale('en', 'US')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: theme.lightTheme,
      darkTheme: theme.darkTheme,
      themeMode: theme.isDarkMode ? ThemeMode.dark : ThemeMode.light,
      builder: (context, child) {
        final dark = context.isDark;
        // Büyük yazı tercihini uygula ama yerleşimi bozacak uçları sınırla.
        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: SystemUiOverlayStyle(
            statusBarColor: Colors.transparent,
            statusBarIconBrightness: dark ? Brightness.light : Brightness.dark,
            statusBarBrightness: dark ? Brightness.dark : Brightness.light,
            systemNavigationBarColor: Colors.transparent,
            systemNavigationBarIconBrightness:
                dark ? Brightness.light : Brightness.dark,
          ),
          child: MediaQuery.withClampedTextScaling(
              minScaleFactor: 0.9, maxScaleFactor: 1.3, child: child!),
        );
      },
      home: const AuthWrapper(),
    );
  }
}

class _StartupError extends StatelessWidget {
  const _StartupError();

  @override
  Widget build(BuildContext context) => MaterialApp(
        debugShowCheckedModeBanner: false,
        home: Builder(
          builder: (context) => const Scaffold(
            body: EmptyView(
              icon: Icons.cloud_off_rounded,
              title: 'Randeups başlatılamadı',
              message: 'Bağlantını kontrol edip tekrar dene.',
              action: 'Tekrar dene',
              onAction: _boot,
            ),
          ),
        ),
      );
}
