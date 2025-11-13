import 'package:flutter/material.dart';
import 'dart:ui' as ui;
import 'package:shared_preferences/shared_preferences.dart';

class LanguageProvider extends ChangeNotifier {
  static const String _languageKey = 'language';
  static const String _useSystemLanguageKey = 'use_system_language';
  
  String _currentLanguage = 'tr';
  bool _useSystemLanguage = true;

  String get currentLanguage => _currentLanguage;
  bool get useSystemLanguage => _useSystemLanguage;

  LanguageProvider() {
    _loadLanguage();
  }

  Future<void> _loadLanguage() async {
    final prefs = await SharedPreferences.getInstance();
    
    // Önce sistem dili kullanılıp kullanılmadığını kontrol et
    _useSystemLanguage = prefs.getBool(_useSystemLanguageKey) ?? true;
    
    if (_useSystemLanguage) {
      // Cihazın sistem dilini al
      final systemLocale = ui.PlatformDispatcher.instance.locale;
      _currentLanguage = _getLanguageFromLocale(systemLocale);
    } else {
      // Kullanıcının kaydettiği dili kullan
      _currentLanguage = prefs.getString(_languageKey) ?? 'tr';
    }
    
    notifyListeners();
  }

  String _getLanguageFromLocale(Locale locale) {
    // Desteklenen diller: tr, en
    if (locale.languageCode == 'tr') {
      return 'tr';
    } else if (locale.languageCode == 'en') {
      return 'en';
    }
    // Varsayılan olarak Türkçe
    return 'tr';
  }

  Future<void> setLanguage(String language) async {
    _currentLanguage = language;
    _useSystemLanguage = false; // Manuel değişiklik yapıldığında sistem dilini devre dışı bırak
    
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_languageKey, language);
    await prefs.setBool(_useSystemLanguageKey, false);
    
    notifyListeners();
  }

  Future<void> setUseSystemLanguage(bool value) async {
    _useSystemLanguage = value;
    
    if (value) {
      // Sistem dilini kullan
      final systemLocale = ui.PlatformDispatcher.instance.locale;
      _currentLanguage = _getLanguageFromLocale(systemLocale);
    }
    
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_useSystemLanguageKey, value);
    
    if (value) {
      // Sistem dili kullanılıyorsa, manuel dil tercihini temizle
      await prefs.remove(_languageKey);
    } else {
      // Manuel dil tercihini kaydet
      await prefs.setString(_languageKey, _currentLanguage);
    }
    
    notifyListeners();
  }

  Future<void> toggleLanguage() async {
    _currentLanguage = _currentLanguage == 'tr' ? 'en' : 'tr';
    _useSystemLanguage = false; // Manuel değişiklik yapıldığında sistem dilini devre dışı bırak
    
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_languageKey, _currentLanguage);
    await prefs.setBool(_useSystemLanguageKey, false);
    
    notifyListeners();
  }

  // Sistem dili değiştiğinde çağrılacak metod
  void updateSystemLanguage(Locale locale) {
    if (_useSystemLanguage) {
      _currentLanguage = _getLanguageFromLocale(locale);
      notifyListeners();
    }
  }

  String getText(String key) {
    final translations = _currentLanguage == 'tr' ? turkishTranslations : englishTranslations;
    return translations[key] ?? key;
  }

  static const Map<String, String> turkishTranslations = {
    'app_name': 'Randeups',
    'app_subtitle': 'Modern Randevu ve Takip Uygulaması',
    'welcome_title': 'Hoş Geldiniz',
    'welcome_subtitle': 'Hesabınıza giriş yapın',
    'register_title': 'Hesap Oluştur',
    'register_subtitle': 'Randeups\'a katılın',
    'email': 'E-posta',
    'password': 'Şifre',
    'confirm_password': 'Şifre Tekrarı',
    'name': 'Ad Soyad',
    'login': 'Giriş Yap',
    'register': 'Kayıt Ol',
    'forgot_password': 'Şifremi Unuttum',
    'already_have_account': 'Zaten hesabınız var mı?',
    'dont_have_account': 'Hesabınız yok mu?',
    'get_started': 'Hemen Başla',
    'already_have_account_button': 'Zaten Hesabım Var',
    'features_title': 'Ana Özellikler',
    'feature_profile': 'Kullanıcı Profili ve Takip Sistemi',
    'feature_profile_desc': 'Takip edin, takip edilin! Profilinizi kişiselleştirin ve başkalarını keşfedin.',
    'feature_appointments': 'Randevu Talepleri',
    'feature_appointments_desc': 'Kolayca randevu talep edin, karşı taraf kabul ederse tarih belirleyin.',
    'feature_calendar': 'Takvim Yönetimi',
    'feature_calendar_desc': 'Kendi takviminiz üzerinde randevuları yönetin, başkalarıyla çakışma olmadan kolayca plan yapın.',
    'feature_notifications': 'Bildirim Sistemi',
    'feature_notifications_desc': 'Randevu talepleriniz, takipçi bildirimleriniz ve daha fazlası anında cep telefonunuza gelir.',
    'feature_language': 'Dil Desteği',
    'feature_language_desc': 'Hem Türkçe hem de İngilizce dil seçenekleriyle, uygulama her iki dilde de sorunsuz çalışır.',
    'intro_title': 'Randeups ile tanışın!',
    'intro_text': 'Takip ettiğiniz kişilerle kolayca iletişime geçin, randevu talep edin ve kişisel takviminizde her zaman güncel kalın.',
    'intro_subtext': 'Modern ve kullanıcı dostu arayüzüyle sosyal randevu deneyiminizi bir üst seviyeye taşıyın.',
    'select_language': 'Dil Seçin',
    'select_theme': 'Tema Seçin',
    'dark_mode': 'Karanlık Mod',
    'light_mode': 'Aydınlık Mod',
    'turkish': 'Türkçe',
    'english': 'İngilizce',
    'continue': 'Devam Et',
    'required_field': 'Bu alan gerekli',
    'invalid_email': 'Geçerli bir e-posta girin',
    'password_too_short': 'Şifre en az 6 karakter olmalı',
    'passwords_dont_match': 'Şifreler eşleşmiyor',
    'name_too_short': 'Ad soyad en az 2 karakter olmalı',
    'or': 'veya',
    'continue_with_google': 'Google ile devam et',
    'email_verification_sent': 'E-posta doğrulama gönderildi',
    'email_verification_sent_desc': 'E-posta adresinize doğrulama bağlantısı gönderdik. Lütfen e-postanızı kontrol edin.',
    'email_not_verified': 'E-posta doğrulanmadı',
    'email_not_verified_desc': 'Hesabınızı kullanabilmek için e-posta adresinizi doğrulamanız gerekiyor.',
    'resend_verification': 'Doğrulama e-postasını tekrar gönder',
    'email_verified': 'E-posta doğrulandı',
    'email_verified_desc': 'E-posta adresiniz başarıyla doğrulandı.',
    'verification_sent': 'Doğrulama e-postası gönderildi',
    'check_email': 'E-postanızı kontrol edin',
    'verification_link_sent': 'Doğrulama bağlantısı e-posta adresinize gönderildi',
    'please_verify_email': 'Lütfen e-posta adresinizi doğrulayın',
    'verification_required': 'Doğrulama gerekli',
    'verification_required_desc': 'Hesabınızı aktifleştirmek için e-posta doğrulaması gereklidir.',
  };

  static const Map<String, String> englishTranslations = {
    'app_name': 'Randeups',
    'app_subtitle': 'Modern Appointment and Follow App',
    'welcome_title': 'Welcome',
    'welcome_subtitle': 'Sign in to your account',
    'register_title': 'Create Account',
    'register_subtitle': 'Join Randeups',
    'email': 'Email',
    'password': 'Password',
    'confirm_password': 'Confirm Password',
    'name': 'Full Name',
    'login': 'Sign In',
    'register': 'Sign Up',
    'forgot_password': 'Forgot Password?',
    'already_have_account': 'Already have an account?',
    'dont_have_account': 'Don\'t have an account?',
    'get_started': 'Get Started',
    'already_have_account_button': 'I Already Have an Account',
    'features_title': 'Main Features',
    'feature_profile': 'User Profile and Follow System',
    'feature_profile_desc': 'Follow and be followed! Personalize your profile and discover others.',
    'feature_appointments': 'Appointment Requests',
    'feature_appointments_desc': 'Easily request appointments, set dates when the other party accepts.',
    'feature_calendar': 'Calendar Management',
    'feature_calendar_desc': 'Manage appointments on your own calendar, plan easily without conflicts with others.',
    'feature_notifications': 'Notification System',
    'feature_notifications_desc': 'Your appointment requests, follower notifications and more come to your phone instantly.',
    'feature_language': 'Language Support',
    'feature_language_desc': 'With both Turkish and English language options, the app works smoothly in both languages.',
    'intro_title': 'Meet Randeups!',
    'intro_text': 'Easily communicate with people you follow, request appointments and stay up to date in your personal calendar.',
    'intro_subtext': 'Take your social appointment experience to the next level with its modern and user-friendly interface.',
    'select_language': 'Select Language',
    'select_theme': 'Select Theme',
    'dark_mode': 'Dark Mode',
    'light_mode': 'Light Mode',
    'turkish': 'Turkish',
    'english': 'English',
    'continue': 'Continue',
    'required_field': 'This field is required',
    'invalid_email': 'Please enter a valid email',
    'password_too_short': 'Password must be at least 6 characters',
    'passwords_dont_match': 'Passwords don\'t match',
    'name_too_short': 'Name must be at least 2 characters',
    'or': 'or',
    'continue_with_google': 'Continue with Google',
    'email_verification_sent': 'Email verification sent',
    'email_verification_sent_desc': 'We sent a verification link to your email address. Please check your email.',
    'email_not_verified': 'Email not verified',
    'email_not_verified_desc': 'You need to verify your email address to use your account.',
    'resend_verification': 'Resend verification email',
    'email_verified': 'Email verified',
    'email_verified_desc': 'Your email address has been successfully verified.',
    'verification_sent': 'Verification email sent',
    'check_email': 'Check your email',
    'verification_link_sent': 'Verification link sent to your email address',
    'please_verify_email': 'Please verify your email address',
    'verification_required': 'Verification required',
    'verification_required_desc': 'Email verification is required to activate your account.',
  };
}
