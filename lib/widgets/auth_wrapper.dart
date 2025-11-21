import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../screens/onboarding_screen.dart';
import '../screens/home_screen.dart';
import '../screens/dashboard_screen.dart';
import '../screens/preference_setup_screen.dart';
import '../services/auth_service.dart';
import 'page_with_floating_settings.dart';

class AuthWrapper extends StatefulWidget {
  const AuthWrapper({super.key});

  @override
  State<AuthWrapper> createState() => _AuthWrapperState();
}

class _AuthWrapperState extends State<AuthWrapper> {
  bool _hasSeenOnboarding = false;
  bool _prefSetupDone = false;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _checkOnboardingStatus();
  }

  Future<void> _checkOnboardingStatus() async {
    final prefs = await SharedPreferences.getInstance();
    _hasSeenOnboarding = prefs.getBool('hasSeenOnboarding') ?? false;
    _prefSetupDone = prefs.getBool('prefSetupDone') ?? false;
    setState(() {
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    try {
      return StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, snapshot) {
          // Error handling
          if (snapshot.hasError) {
            print('AuthWrapper StreamBuilder error: ${snapshot.error}');
            // Hata durumunda da normal akışa devam et - giriş yapılmamış gibi davran
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(
              body: Center(
                child: CircularProgressIndicator(),
              ),
            );
          }

          // Kullanıcı giriş yapmışsa
          if (snapshot.hasData && snapshot.data != null) {
            return const PageWithFloatingSettings(
              child: DashboardScreen(),
            );
          }

          // Preferences setup yapılmamışsa
          if (!_prefSetupDone) {
            return const PageWithFloatingSettings(
              showFloatingSettings: false,
              child: PreferenceSetupScreen(),
            );
          }

          // Onboarding görülmemişse
          if (!_hasSeenOnboarding) {
            return const PageWithFloatingSettings(
              showFloatingSettings: false,
              child: OnboardingScreen(),
            );
          }

          // Varsayılan olarak HomeScreen (login/register ekranları)
          return const PageWithFloatingSettings(
            child: HomeScreen(),
          );
        },
      );
    } catch (e, stackTrace) {
      print('AuthWrapper build error: $e');
      print('Stack trace: $stackTrace');
      // Hata durumunda HomeScreen göster
      return const PageWithFloatingSettings(
        child: HomeScreen(),
      );
    }
  }
}
