import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'config/firebase_config.dart';
import 'providers/theme_provider.dart';
import 'providers/language_provider.dart';
import 'screens/onboarding_screen.dart';
import 'screens/preference_setup_screen.dart';
import 'screens/home_screen.dart';
import 'screens/login_screen.dart';
import 'screens/register_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/edit_profile_screen.dart';
import 'screens/discover_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/create_appointment_screen.dart';
import 'screens/appointments_screen.dart';
import 'screens/messages_screen.dart';
import 'screens/chat_screen.dart';
import 'screens/notifications_screen.dart';
import 'screens/calendar_screen.dart';
import 'screens/appointment_settings_screen.dart';
import 'screens/followers_following_screen.dart';
import 'services/auth_service.dart';
import 'widgets/auth_wrapper.dart';
import 'widgets/page_with_floating_settings.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await FirebaseConfig.initializeFirebase();
  await initializeDateFormatting('tr_TR', null);
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangePlatformBrightness() {
    // Sistem teması değiştiğinde ThemeProvider'ı güncelle
    final brightness = WidgetsBinding.instance.platformDispatcher.platformBrightness;
    context.read<ThemeProvider>().updateSystemTheme(brightness);
  }

  @override
  void didChangeLocales(List<Locale>? locales) {
    // Sistem dili değiştiğinde LanguageProvider'ı güncelle
    if (locales != null && locales.isNotEmpty) {
      context.read<LanguageProvider>().updateSystemLanguage(locales.first);
    }
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(create: (_) => LanguageProvider()),
        Provider<AuthService>(create: (_) => AuthService()),
      ],
      child: Consumer<ThemeProvider>(
        builder: (context, themeProvider, child) {
          return MaterialApp(
            title: 'Randeups',
            debugShowCheckedModeBanner: false,
            localizationsDelegates: const [
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: const [
              Locale('tr', 'TR'), // Türkçe
              Locale('en', 'US'), // İngilizce
            ],
            locale: const Locale('tr', 'TR'), // Varsayılan dil Türkçe
            theme: themeProvider.lightTheme.copyWith(
              pageTransitionsTheme: const PageTransitionsTheme(
                builders: {
                  TargetPlatform.android: CupertinoPageTransitionsBuilder(),
                  TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
                  TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
                  TargetPlatform.windows: CupertinoPageTransitionsBuilder(),
                  TargetPlatform.linux: CupertinoPageTransitionsBuilder(),
                },
              ),
            ),
            darkTheme: themeProvider.darkTheme.copyWith(
              pageTransitionsTheme: const PageTransitionsTheme(
                builders: {
                  TargetPlatform.android: CupertinoPageTransitionsBuilder(),
                  TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
                  TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
                  TargetPlatform.windows: CupertinoPageTransitionsBuilder(),
                  TargetPlatform.linux: CupertinoPageTransitionsBuilder(),
                },
              ),
            ),
            themeMode:
                themeProvider.isDarkMode ? ThemeMode.dark : ThemeMode.light,
            home: const AuthWrapper(),
            routes: {
              '/onboarding': (context) => const PageWithFloatingSettings(
                    child: OnboardingScreen(),
                    showFloatingSettings: false, // Don't show on onboarding
                  ),
              '/preferences': (context) => const PageWithFloatingSettings(
                    child: PreferenceSetupScreen(),
                    showFloatingSettings: false,
                  ),
              '/home': (context) => const PageWithFloatingSettings(
                    child: HomeScreen(),
                  ),
              '/login': (context) => const PageWithFloatingSettings(
                    child: LoginScreen(),
                    showFloatingSettings: false,
                  ),
              '/register': (context) => const PageWithFloatingSettings(
                    child: RegisterScreen(),
                    showFloatingSettings: false,
                  ),
              '/settings': (context) => const PageWithFloatingSettings(
                    child: SettingsScreen(),
                    showFloatingSettings: false,
                  ),
              // '/profile' route removed - handled in onGenerateRoute to support userId parameter
              '/edit-profile': (context) => const PageWithFloatingSettings(
                    child: EditProfileScreen(),
                    showFloatingSettings: false,
                  ),
              '/discover': (context) => const PageWithFloatingSettings(
                    child: DiscoverScreen(),
                    showFloatingSettings: false,
                  ),
              '/dashboard': (context) => const PageWithFloatingSettings(
                    child: DashboardScreen(),
                    showFloatingSettings: false,
                  ),
              '/create-appointment': (context) =>
                  const PageWithFloatingSettings(
                    child: CreateAppointmentScreen(),
                    showFloatingSettings: false,
                  ),
              // '/appointments' route removed - handled in onGenerateRoute to ensure refresh
              '/messages': (context) => const PageWithFloatingSettings(
                    child: MessagesScreen(),
                    showFloatingSettings: false,
                  ),
              '/notifications': (context) => const PageWithFloatingSettings(
                    child: NotificationsScreen(),
                    showFloatingSettings: false,
                  ),
              '/calendar': (context) => const PageWithFloatingSettings(
                    child: CalendarScreen(),
                    showFloatingSettings: false,
                  ),
              '/appointment-settings': (context) =>
                  const PageWithFloatingSettings(
                    child: AppointmentSettingsScreen(),
                    showFloatingSettings: false,
                  ),
            },
            onGenerateRoute: (settings) {
              // Backward compatibility: map legacy '/main' to '/home'
              if (settings.name == '/main') {
                return MaterialPageRoute(
                  builder: (context) => const PageWithFloatingSettings(
                    child: HomeScreen(),
                  ),
                  settings: const RouteSettings(name: '/home'),
                );
              }

              // Handle profile route with user ID
              if (settings.name == '/profile') {
                print(
                    'Profile route called with arguments: ${settings.arguments}');
                final String? userId = settings.arguments as String?;
                print('Navigating to profile with userId: $userId');
                return MaterialPageRoute(
                  builder: (context) => PageWithFloatingSettings(
                    showFloatingSettings: false,
                    child: ProfileScreen(userId: userId),
                  ),
                  settings: settings,
                );
              }

              // Handle chat route with arguments
              if (settings.name == '/chat' && settings.arguments != null) {
                final args = settings.arguments as Map<String, dynamic>;
                final userId = args['userId'] as String;
                final userName = args['userName'] as String;
                return MaterialPageRoute(
                  builder: (context) => PageWithFloatingSettings(
                    showFloatingSettings: false,
                    child: ChatScreen(userId: userId, userName: userName),
                  ),
                  settings: settings,
                );
              }

              // Handle followers/following route with arguments
              if (settings.name == '/followers-following' &&
                  settings.arguments != null) {
                final args = settings.arguments as Map<String, dynamic>;
                final userId = args['userId'] as String;
                final initialTab = args['initialTab'] as int? ?? 0;
                return MaterialPageRoute(
                  builder: (context) => PageWithFloatingSettings(
                    showFloatingSettings: false,
                    child: FollowersFollowingScreen(
                      userId: userId,
                      initialTab: initialTab,
                    ),
                  ),
                  settings: settings,
                );
              }

              // Handle appointments route - always create new instance to ensure refresh
              if (settings.name == '/appointments') {
                return MaterialPageRoute(
                  builder: (context) => const PageWithFloatingSettings(
                    showFloatingSettings: false,
                    child: AppointmentsScreen(),
                  ),
                  settings: settings,
                );
              }

              return null;
            },
            onUnknownRoute: (settings) => MaterialPageRoute(
              builder: (context) => const PageWithFloatingSettings(
                child: HomeScreen(),
              ),
              settings: const RouteSettings(name: '/home'),
            ),
          );
        },
      ),
    );
  }
}
