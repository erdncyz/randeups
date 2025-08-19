import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/theme_provider.dart';
import '../providers/language_provider.dart';

class FloatingSettingsButton extends StatefulWidget {
  const FloatingSettingsButton({super.key});

  @override
  State<FloatingSettingsButton> createState() => _FloatingSettingsButtonState();
}

class _FloatingSettingsButtonState extends State<FloatingSettingsButton>
    with TickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;
  bool _isExpanded = false;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 0.9,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _toggleExpanded() {
    setState(() {
      _isExpanded = !_isExpanded;
    });
    
    if (_isExpanded) {
      _animationController.forward();
    } else {
      _animationController.reverse();
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final languageProvider = Provider.of<LanguageProvider>(context);
    final isDark = themeProvider.isDarkMode;
    
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (_isExpanded) ...[
          // Language Toggle
          Container(
            margin: const EdgeInsets.only(bottom: 16),
            child: FloatingActionButton(
              heroTag: 'language',
              onPressed: () {
                languageProvider.setLanguage(
                  languageProvider.currentLanguage == 'tr' ? 'en' : 'tr',
                );
              },
              backgroundColor: const Color(0xFF667eea),
              child: Text(
                languageProvider.currentLanguage == 'tr' ? '🇹🇷' : '🇺🇸',
                style: const TextStyle(fontSize: 20),
              ),
            ),
          ),
          
          // Theme Toggle
          Container(
            margin: const EdgeInsets.only(bottom: 16),
            child: FloatingActionButton(
              heroTag: 'theme',
              onPressed: () {
                themeProvider.toggleTheme();
              },
              backgroundColor: isDark ? Colors.white : Colors.black,
              child: Icon(
                isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
                color: isDark ? Colors.black : Colors.white,
              ),
            ),
          ),
          
          // Settings Button
          Container(
            margin: const EdgeInsets.only(bottom: 16),
            child: FloatingActionButton(
              heroTag: 'settings_page',
              onPressed: () {
                Navigator.pushNamed(context, '/settings');
              },
              backgroundColor: Colors.orange,
              child: const Icon(
                Icons.settings_rounded,
                color: Colors.white,
              ),
            ),
          ),
        ],
        
        // Main Settings Button
        AnimatedBuilder(
          animation: _scaleAnimation,
          builder: (context, child) {
            return Transform.scale(
              scale: _scaleAnimation.value,
              child: FloatingActionButton(
                heroTag: 'settings',
                onPressed: _toggleExpanded,
                backgroundColor: const Color(0xFF667eea),
                child: Icon(
                  _isExpanded ? Icons.close_rounded : Icons.settings_rounded,
                  color: Colors.white,
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}
