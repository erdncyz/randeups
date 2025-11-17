import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../design_system/theme/app_theme.dart';

class ThemeProvider extends ChangeNotifier {
  static const String _themeKey = 'theme_mode';
  static const String _useSystemThemeKey = 'use_system_theme';
  
  bool _isDarkMode = false;
  bool _useSystemTheme = true;

  bool get isDarkMode => _isDarkMode;
  bool get useSystemTheme => _useSystemTheme;

  ThemeProvider() {
    // Varsayılan değerlerle başlat, async yükleme sonra yapılacak
    // Bu şekilde binding hazır olmadan erişim yapmıyoruz
    _loadThemeMode();
  }

  Future<void> _loadThemeMode() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      
      // Önce sistem teması kullanılıp kullanılmadığını kontrol et
      _useSystemTheme = prefs.getBool(_useSystemThemeKey) ?? true;
      
      if (_useSystemTheme) {
        // Cihazın sistem temasını al - binding hazır olduğunda
        try {
          final binding = SchedulerBinding.instance;
          if (binding != null) {
            final brightness = binding.platformDispatcher.platformBrightness;
            _isDarkMode = brightness == Brightness.dark;
          } else {
            // Binding hazır değilse varsayılan light mode
            _isDarkMode = false;
          }
        } catch (e) {
          // Hata durumunda varsayılan light mode
          _isDarkMode = false;
        }
      } else {
        // Kullanıcının kaydettiği temayı kullan
        _isDarkMode = prefs.getBool(_themeKey) ?? false;
      }
      
      notifyListeners();
    } catch (e) {
      // Hata durumunda varsayılan değerleri kullan
      _isDarkMode = false;
      _useSystemTheme = true;
      print('Error loading theme: $e');
      // Hata olsa bile notifyListeners çağır ki widget tree render edilebilsin
      notifyListeners();
    }
  }

  Future<void> toggleTheme() async {
    _isDarkMode = !_isDarkMode;
    _useSystemTheme = false; // Manuel değişiklik yapıldığında sistem temasını devre dışı bırak
    
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_themeKey, _isDarkMode);
    await prefs.setBool(_useSystemThemeKey, false);
    
    notifyListeners();
  }

  Future<void> setUseSystemTheme(bool value) async {
    _useSystemTheme = value;
    
    if (value) {
      // Sistem temasını kullan
      try {
        final binding = SchedulerBinding.instance;
        if (binding != null) {
          final brightness = binding.platformDispatcher.platformBrightness;
          _isDarkMode = brightness == Brightness.dark;
        }
      } catch (e) {
        // Hata durumunda mevcut değeri koru
        print('Error getting system theme: $e');
      }
    }
    
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_useSystemThemeKey, value);
    
    if (value) {
      // Sistem teması kullanılıyorsa, manuel tema tercihini temizle
      await prefs.remove(_themeKey);
    } else {
      // Manuel tema tercihini kaydet
      await prefs.setBool(_themeKey, _isDarkMode);
    }
    
    notifyListeners();
  }

  // Sistem teması değiştiğinde çağrılacak metod
  void updateSystemTheme(Brightness brightness) {
    if (_useSystemTheme) {
      _isDarkMode = brightness == Brightness.dark;
      notifyListeners();
    }
  }

  /// Get light theme using centralized design system
  ThemeData get lightTheme => AppTheme.lightTheme;

  /// Get dark theme using centralized design system
  ThemeData get darkTheme => AppTheme.darkTheme;
}
