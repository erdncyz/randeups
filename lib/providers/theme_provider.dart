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
    // Başlangıç değerlerini hemen set et (synchronous)
    _initializeTheme();
    // Sonra async olarak yükle ve güncelle
    _loadThemeMode();
  }

  void _initializeTheme() {
    // Başlangıçta sistem temasını kullan
    try {
      final brightness = SchedulerBinding.instance.platformDispatcher.platformBrightness;
      _isDarkMode = brightness == Brightness.dark;
    } catch (e) {
      // Hata durumunda varsayılan olarak light mode
      _isDarkMode = false;
    }
  }

  Future<void> _loadThemeMode() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      
      // Önce sistem teması kullanılıp kullanılmadığını kontrol et
      _useSystemTheme = prefs.getBool(_useSystemThemeKey) ?? true;
      
      if (_useSystemTheme) {
        // Cihazın sistem temasını al
        final brightness = SchedulerBinding.instance.platformDispatcher.platformBrightness;
        _isDarkMode = brightness == Brightness.dark;
      } else {
        // Kullanıcının kaydettiği temayı kullan
        _isDarkMode = prefs.getBool(_themeKey) ?? false;
      }
      
      notifyListeners();
    } catch (e) {
      // Hata durumunda mevcut değerleri koru
      print('Error loading theme: $e');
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
      final brightness = SchedulerBinding.instance.platformDispatcher.platformBrightness;
      _isDarkMode = brightness == Brightness.dark;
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
