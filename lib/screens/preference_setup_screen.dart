import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../providers/theme_provider.dart';
import '../providers/language_provider.dart';
import '../widgets/custom_button.dart';

class PreferenceSetupScreen extends StatelessWidget {
  const PreferenceSetupScreen({super.key});

  Future<void> _complete(BuildContext context) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('prefSetupDone', true);
    if (context.mounted) {
      Navigator.pushReplacementNamed(context, '/onboarding');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer2<ThemeProvider, LanguageProvider>(
      builder: (context, themeProvider, languageProvider, child) {
        final isDark = themeProvider.isDarkMode;
        final isTurkish = languageProvider.currentLanguage == 'tr';
        
        return Scaffold(
          body: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  const Color(0xFF667eea),
                  const Color(0xFF764ba2),
                  const Color(0xFFf093fb),
                  const Color(0xFFf5576c),
                ],
                stops: const [0.0, 0.3, 0.7, 1.0],
              ),
            ),
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      isTurkish ? 'Tercihlerinizi Seçin' : 'Select Your Preferences',
                      style: GoogleFonts.poppins(
                        fontSize: 28,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                      textAlign: TextAlign.left,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      isTurkish 
                          ? 'Devam etmeden önce dil ve tema seçeneklerini belirleyin.'
                          : 'Before proceeding, determine your language and theme options.',
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        color: Colors.white70,
                      ),
                    ),

                    const SizedBox(height: 32),

                    _SettingCard(
                      title: isTurkish ? 'Tema' : 'Theme',
                      subtitle: isDark 
                          ? (isTurkish ? 'Koyu Tema aktif' : 'Dark Theme active')
                          : (isTurkish ? 'Açık Tema aktif' : 'Light Theme active'),
                      leading: Icon(
                        isDark ? Icons.dark_mode : Icons.light_mode,
                        color: Colors.white,
                      ),
                      trailing: Switch(
                        value: isDark,
                        onChanged: (_) => themeProvider.toggleTheme(),
                      ),
                    ),

                    const SizedBox(height: 16),

                    _SettingCard(
                      title: isTurkish ? 'Dil' : 'Language',
                      subtitle: isTurkish ? 'Türkçe' : 'English',
                      leading: const Icon(Icons.language, color: Colors.white),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          ChoiceChip(
                            label: const Text('TR'),
                            selected: languageProvider.currentLanguage == 'tr',
                            onSelected: (_) => languageProvider.setLanguage('tr'),
                          ),
                          const SizedBox(width: 8),
                          ChoiceChip(
                            label: const Text('EN'),
                            selected: languageProvider.currentLanguage == 'en',
                            onSelected: (_) => languageProvider.setLanguage('en'),
                          ),
                        ],
                      ),
                    ),

                    const Spacer(),

                    CustomButton(
                      text: isTurkish ? 'Devam Et' : 'Continue',
                      onPressed: () => _complete(context),
                      backgroundColor: isDark ? Colors.white.withOpacity(0.05) : Colors.white,
                      textColor: isDark ? Colors.white : const Color(0xFF667eea),
                      borderColor: isDark ? Colors.white.withOpacity(0.4) : null,
                      icon: Icons.arrow_forward_rounded,
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _SettingCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final Widget leading;
  final Widget trailing;

  const _SettingCard({
    required this.title,
    required this.subtitle,
    required this.leading,
    required this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Colors.white.withOpacity(0.2),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.15),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.white.withOpacity(0.3)),
            ),
            child: Center(child: leading),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
                Text(
                  subtitle,
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    color: Colors.white70,
                  ),
                ),
              ],
            ),
          ),
          trailing,
        ],
      ),
    );
  }
}


