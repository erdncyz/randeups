import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'config/firebase_config.dart';
import 'providers/theme_provider.dart';
import 'providers/language_provider.dart';
import 'services/ad_service.dart';
import 'screens/onboarding_screen.dart';
import 'screens/preference_setup_screen.dart';
import 'screens/home_screen.dart';
import 'screens/login_screen.dart';
import 'screens/register_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/privacy_settings_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/edit_profile_screen.dart';
import 'screens/discover_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/create_appointment_screen.dart';
import 'screens/messages_screen.dart';
import 'screens/chat_screen.dart';
import 'screens/appointments_screen.dart';
import 'screens/notifications_screen.dart';
import 'screens/calendar_screen.dart';
import 'screens/appointment_settings_screen.dart';
import 'screens/followers_following_screen.dart';
import 'screens/help_screen.dart';
import 'screens/about_screen.dart';
import 'screens/support_screen.dart';
import 'services/auth_service.dart';
import 'widgets/auth_wrapper.dart';
import 'widgets/page_with_floating_settings.dart';
import 'design_system/transitions/page_transitions.dart';

void main() async {
  // Global error handling
  FlutterError.onError = (FlutterErrorDetails details) {
    FlutterError.presentError(details);
    print('Flutter Error: ${details.exception}');
    print('Stack trace: ${details.stack}');
  };

  // Zone error handling for async errors
  runZonedGuarded(() async {
    WidgetsFlutterBinding.ensureInitialized();

    // Sadece dikey (portrait) modu zorla - tüm platformlar için
    await SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);

    try {
      await FirebaseConfig.initializeFirebase();
    } catch (e) {
      print('Firebase initialization error in main: $e');
      // Firebase hatası olsa bile uygulamayı başlat
    }

    try {
      await initializeDateFormatting('tr_TR', null);
    } catch (e) {
      print('Date formatting initialization error: $e');
      // Date formatting hatası olsa bile uygulamayı başlat
    }

    try {
      await AdService.initialize();
    } catch (e) {
      print('AdMob initialization error: $e');
      // AdMob hatası olsa bile uygulamayı başlat
    }

    runApp(const MyApp());
  }, (error, stack) {
    print('Zone error: $error');
    print('Stack trace: $stack');
  });
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) {
            try {
              return ThemeProvider();
            } catch (e) {
              print('Error creating ThemeProvider: $e');
              // Fallback provider oluştur
              return ThemeProvider();
            }
          },
        ),
        ChangeNotifierProvider(
          create: (_) {
            try {
              return LanguageProvider();
            } catch (e) {
              print('Error creating LanguageProvider: $e');
              // Fallback provider oluştur
              return LanguageProvider();
            }
          },
        ),
        Provider<AuthService>(
          create: (_) {
            try {
              return AuthService();
            } catch (e) {
              print('Error creating AuthService: $e');
              return AuthService();
            }
          },
        ),
      ],
      child: const _AppWithObserver(),
    );
  }
}

class _AppWithObserver extends StatefulWidget {
  const _AppWithObserver();

  @override
  State<_AppWithObserver> createState() => _AppWithObserverState();
}

class _AppWithObserverState extends State<_AppWithObserver>
    with WidgetsBindingObserver {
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
    if (mounted) {
      final brightness =
          WidgetsBinding.instance.platformDispatcher.platformBrightness;
      context.read<ThemeProvider>().updateSystemTheme(brightness);
    }
  }

  @override
  void didChangeLocales(List<Locale>? locales) {
    // Sistem dili değiştiğinde LanguageProvider'ı güncelle
    if (mounted && locales != null && locales.isNotEmpty) {
      context.read<LanguageProvider>().updateSystemLanguage(locales.first);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, child) {
        try {
          return MaterialApp(
            title: 'Randeups',
            debugShowCheckedModeBanner: false,
            builder: (context, child) {
              // Error boundary - tüm widget tree'yi sarmalıyoruz
              return MediaQuery(
                data: MediaQuery.of(context)
                    .copyWith(textScaler: TextScaler.linear(1.0)),
                child: child ?? const SizedBox(),
              );
            },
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
                  TargetPlatform.android: CustomPageTransitionsBuilder(),
                  TargetPlatform.iOS: CustomPageTransitionsBuilder(),
                  TargetPlatform.linux: CustomPageTransitionsBuilder(),
                  TargetPlatform.macOS: CustomPageTransitionsBuilder(),
                  TargetPlatform.windows: CustomPageTransitionsBuilder(),
                },
              ),
            ),
            darkTheme: themeProvider.darkTheme.copyWith(
              pageTransitionsTheme: const PageTransitionsTheme(
                builders: {
                  TargetPlatform.android: CustomPageTransitionsBuilder(),
                  TargetPlatform.iOS: CustomPageTransitionsBuilder(),
                  TargetPlatform.linux: CustomPageTransitionsBuilder(),
                  TargetPlatform.macOS: CustomPageTransitionsBuilder(),
                  TargetPlatform.windows: CustomPageTransitionsBuilder(),
                },
              ),
            ),
            themeMode:
                themeProvider.isDarkMode ? ThemeMode.dark : ThemeMode.light,
            home: Builder(
              builder: (context) {
                try {
                  return const AuthWrapper();
                } catch (e, stackTrace) {
                  print('Error building AuthWrapper: $e');
                  print('Stack trace: $stackTrace');
                  return Scaffold(
                    body: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.error_outline,
                              size: 48, color: Colors.red),
                          const SizedBox(height: 16),
                          const Text('Uygulama başlatılamadı'),
                          const SizedBox(height: 8),
                          Text('$e', style: const TextStyle(fontSize: 12)),
                        ],
                      ),
                    ),
                  );
                }
              },
            ),
            routes: {
              '/onboarding': (context) => const PageWithFloatingSettings(
                    showFloatingSettings: false,
                    showBannerAd: false,
                    child: OnboardingScreen(), // Don't show on onboarding
                  ),
              '/preferences': (context) => const PageWithFloatingSettings(
                    showFloatingSettings: false,
                    showBannerAd: false,
                    child: PreferenceSetupScreen(),
                  ),
              '/home': (context) => const PageWithFloatingSettings(
                    child: HomeScreen(),
                  ),
              '/login': (context) => const PageWithFloatingSettings(
                    showFloatingSettings: false,
                    showBannerAd: false,
                    child: LoginScreen(),
                  ),
              '/register': (context) => const PageWithFloatingSettings(
                    showFloatingSettings: false,
                    showBannerAd: false,
                    child: RegisterScreen(),
                  ),
              '/settings': (context) => const PageWithFloatingSettings(
                    showFloatingSettings: false,
                    child: SettingsScreen(),
                  ),
              '/privacy-settings': (context) => const PageWithFloatingSettings(
                    child: PrivacySettingsScreen(),
                    showFloatingSettings: false,
                  ),
              // '/profile' route removed - handled in onGenerateRoute to support userId parameter
              '/edit-profile': (context) => const PageWithFloatingSettings(
                    showFloatingSettings: false,
                    child: EditProfileScreen(),
                  ),
              '/discover': (context) => const PageWithFloatingSettings(
                    showFloatingSettings: false,
                    child: DiscoverScreen(),
                  ),
              '/dashboard': (context) => const PageWithFloatingSettings(
                    showFloatingSettings: false,
                    child: DashboardScreen(),
                  ),
              '/create-appointment': (context) =>
                  const PageWithFloatingSettings(
                    showFloatingSettings: false,
                    child: CreateAppointmentScreen(),
                  ),
              // '/appointments' route removed - handled in onGenerateRoute to ensure refresh
              '/messages': (context) => const PageWithFloatingSettings(
                    showFloatingSettings: false,
                    child: MessagesScreen(),
                  ),
              '/notifications': (context) => const PageWithFloatingSettings(
                    showFloatingSettings: false,
                    child: NotificationsScreen(),
                  ),
              '/calendar': (context) => const PageWithFloatingSettings(
                    showFloatingSettings: false,
                    child: CalendarScreen(),
                  ),
              '/appointment-settings': (context) =>
                  const PageWithFloatingSettings(
                    showFloatingSettings: false,
                    child: AppointmentSettingsScreen(),
                  ),
              '/help': (context) => const PageWithFloatingSettings(
                    child: HelpScreen(),
                    showFloatingSettings: false,
                  ),
              '/about': (context) => const PageWithFloatingSettings(
                    child: AboutScreen(),
                    showFloatingSettings: false,
                  ),
              '/support': (context) => const PageWithFloatingSettings(
                    child: SupportScreen(),
                    showFloatingSettings: false,
                  ),
            },
            onGenerateRoute: (settings) {
              // Backward compatibility: map legacy '/main' to '/home'
              if (settings.name == '/main') {
                return SlidePageTransition(
                  page: const PageWithFloatingSettings(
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
                return SlidePageTransition(
                  page: PageWithFloatingSettings(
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
                return SlidePageTransition(
                  page: PageWithFloatingSettings(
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
                return SlidePageTransition(
                  page: PageWithFloatingSettings(
                    showFloatingSettings: false,
                    child: FollowersFollowingScreen(
                      userId: userId,
                      initialTab: initialTab,
                    ),
                  ),
                  settings: settings,
                );
              }

              // Handle appointments route
              if (settings.name == '/appointments') {
                return SlidePageTransition(
                  page: PageWithFloatingSettings(
                    showFloatingSettings: false,
                    child: AppointmentsScreen(),
                  ),
                  settings: settings,
                );
              }

              return null;
            },
            onUnknownRoute: (settings) => SlidePageTransition(
              page: const PageWithFloatingSettings(
                child: HomeScreen(),
              ),
              settings: const RouteSettings(name: '/home'),
            ),
          );
        } catch (e, stackTrace) {
          print('Error building MaterialApp: $e');
          print('Stack trace: $stackTrace');
          // Hata durumunda basit bir MaterialApp döndür
          return MaterialApp(
            title: 'Randeups',
            debugShowCheckedModeBanner: false,
            home: Scaffold(
              body: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.error_outline,
                        size: 48, color: Colors.red),
                    const SizedBox(height: 16),
                    const Text('Bir hata oluştu'),
                    const SizedBox(height: 8),
                    Text('$e', style: const TextStyle(fontSize: 12)),
                  ],
                ),
              ),
            ),
          );
        }
      },
    );
  }
}
