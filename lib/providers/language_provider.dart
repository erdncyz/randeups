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
    // Varsayılan değerlerle başlat, async yükleme sonra yapılacak
    _loadLanguage();
  }

  Future<void> _loadLanguage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      
      // Önce sistem dili kullanılıp kullanılmadığını kontrol et
      _useSystemLanguage = prefs.getBool(_useSystemLanguageKey) ?? true;
      
      if (_useSystemLanguage) {
        // Cihazın sistem dilini al
        try {
          final systemLocale = ui.PlatformDispatcher.instance.locale;
          _currentLanguage = _getLanguageFromLocale(systemLocale);
        } catch (e) {
          // Hata durumunda varsayılan Türkçe
          _currentLanguage = 'tr';
        }
      } else {
        // Kullanıcının kaydettiği dili kullan
        _currentLanguage = prefs.getString(_languageKey) ?? 'tr';
      }
      
      notifyListeners();
    } catch (e) {
      // Hata durumunda varsayılan değerleri kullan
      _currentLanguage = 'tr';
      _useSystemLanguage = true;
      print('Error loading language: $e');
      // Hata olsa bile notifyListeners çağır ki widget tree render edilebilsin
      notifyListeners();
    }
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
    'welcome_title_with_emoji': 'Hoş Geldiniz! 👋',
    'register_title_with_emoji': 'Hesap Oluşturun! 🚀',
    'login_loading': 'Giriş Yapılıyor...',
    'google_login': 'Google ile Giriş Yap',
    'google_register': 'Google ile Kayıt Ol',
    'register_loading': 'Kayıt Olunuyor...',
    'sign_up_link': 'Kayıt Olun',
    'sign_in_link': 'Giriş Yapın',
    'email_address': 'E-posta Adresi',
    'password_repeat': 'Şifre Tekrar',
    'register_subtitle_create': 'Yeni hesabınızı oluşturun ve başlayın',
    'cancel': 'İptal',
    'ok': 'Tamam',
    'resend': 'Tekrar Gönder',
    'account_disabled': 'Hesap Devre Dışı',
    'account_disabled_desc': 'E-posta adresinizi doğrulamadığınız için hesabınız devre dışı bırakılmıştır.',
    'resend_verification_info': 'E-posta doğrulama bağlantısını tekrar göndermek için "Tekrar Gönder" butonuna tıklayın.',
    'registration_success': 'Kayıt Başarılı!',
    'registration_success_desc': 'Hesabınız başarıyla oluşturuldu! E-posta adresinizi doğrulamak için e-posta kutunuzu kontrol edin.',
    'auto_login_info': 'Otomatik giriş yapmak için "Giriş Yap" butonuna tıklayın.',
    'email_verification_required': 'E-posta Doğrulama Gerekli',
    'email_verification_required_desc': 'Giriş yapabilmek için e-posta adresinizi doğrulamanız gerekmektedir.',
    'check_email_box': 'E-posta kutunuzu kontrol edin ve doğrulama bağlantısına tıklayın.',
    'verification_email_sent': 'Doğrulama e-postası gönderildi!',
    'verification_email_resent': 'Doğrulama e-postası tekrar gönderildi!',
    'auto_login_failed': 'Otomatik giriş başarısız',
    'onboarding_social_connections': 'Sosyal Bağlantılar',
    'onboarding_social_connections_desc': 'Kullanıcıları keşfedin, takip edin ve takip istekleri gönderin. Instagram benzeri özel/genel profil sistemi ile güvenli sosyal ağ deneyimi.',
    'onboarding_smart_appointment': 'Akıllı Randevu Sistemi',
    'onboarding_smart_appointment_desc': 'Gelişmiş randevu yönetimi ile müsaitlik durumunuzu ayarlayın, otomatik kabul sistemi kullanın ve takvim entegrasyonu ile randevularınızı organize edin.',
    'onboarding_messaging': 'Mesajlaşma Platformu',
    'onboarding_messaging_desc': 'Gerçek zamanlı mesajlaşma sistemi ile randevu öncesi iletişim kurun, dosya paylaşın ve anlık bildirimler alın.',
    'onboarding_notifications': 'Bildirim Merkezi',
    'onboarding_notifications_desc': 'Takip istekleri, randevu talepleri, mesajlar ve önemli güncellemeler için kapsamlı bildirim sistemi.',
    'onboarding_security': 'Güvenli Kimlik Doğrulama',
    'onboarding_security_desc': 'Google ile giriş, e-posta doğrulama ve 5 günlük doğrulama süresi ile güvenli hesap yönetimi.',
    'continue_button': 'Devam Et',
    'skip': 'Atla',
    'delete_account': 'Hesabımı Sil',
    'delete_account_title': 'Hesabı Sil',
    'delete_account_confirm': 'Hesabınızı silmek istediğinizden emin misiniz? Bu işlem geri alınamaz ve tüm verileriniz kalıcı olarak silinecektir.',
    'account_deleted': 'Hesabınız başarıyla silindi.',
    'delete': 'Sil',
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
    'welcome_title_with_emoji': 'Welcome! 👋',
    'register_title_with_emoji': 'Create Account! 🚀',
    'login_loading': 'Signing In...',
    'google_login': 'Sign In with Google',
    'google_register': 'Sign Up with Google',
    'register_loading': 'Signing Up...',
    'sign_up_link': 'Sign Up',
    'sign_in_link': 'Sign In',
    'email_address': 'Email Address',
    'password_repeat': 'Password Repeat',
    'register_subtitle_create': 'Create your new account and get started',
    'cancel': 'Cancel',
    'ok': 'OK',
    'resend': 'Resend',
    'account_disabled': 'Account Disabled',
    'account_disabled_desc': 'Your account has been disabled because you have not verified your email address.',
    'resend_verification_info': 'Click the "Resend" button to resend the email verification link.',
    'registration_success': 'Registration Successful!',
    'registration_success_desc': 'Your account has been successfully created! Check your email inbox to verify your email address.',
    'auto_login_info': 'Click the "Sign In" button to automatically sign in.',
    'email_verification_required': 'Email Verification Required',
    'email_verification_required_desc': 'You need to verify your email address to sign in.',
    'check_email_box': 'Check your email inbox and click the verification link.',
    'verification_email_sent': 'Verification email sent!',
    'verification_email_resent': 'Verification email resent!',
    'auto_login_failed': 'Auto login failed',
    'onboarding_social_connections': 'Social Connections',
    'onboarding_social_connections_desc': 'Discover users, follow them and send follow requests. A secure social network experience with an Instagram-like private/public profile system.',
    'onboarding_smart_appointment': 'Smart Appointment System',
    'onboarding_smart_appointment_desc': 'Set your availability with advanced appointment management, use automatic acceptance system and organize your appointments with calendar integration.',
    'onboarding_messaging': 'Messaging Platform',
    'onboarding_messaging_desc': 'Communicate before appointments with real-time messaging system, share files and receive instant notifications.',
    'onboarding_notifications': 'Notification Center',
    'onboarding_notifications_desc': 'Comprehensive notification system for follow requests, appointment requests, messages and important updates.',
    'onboarding_security': 'Secure Authentication',
    'onboarding_security_desc': 'Secure account management with Google sign-in, email verification and 5-day verification period.',
    'continue_button': 'Continue',
    'skip': 'Skip',
    'delete_account': 'Delete Account',
    'delete_account_title': 'Delete Account',
    'delete_account_confirm': 'Are you sure you want to delete your account? This action cannot be undone and all your data will be permanently deleted.',
    'account_deleted': 'Your account has been successfully deleted.',
    'delete': 'Delete',
  };
}
