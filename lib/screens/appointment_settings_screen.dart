import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../services/auth_service.dart';
import '../providers/theme_provider.dart';
import '../providers/language_provider.dart';
import '../widgets/custom_button.dart';

class AppointmentSettingsScreen extends StatefulWidget {
  const AppointmentSettingsScreen({super.key});

  @override
  State<AppointmentSettingsScreen> createState() => _AppointmentSettingsScreenState();
}

class _AppointmentSettingsScreenState extends State<AppointmentSettingsScreen> {
  final AuthService _authService = AuthService();
  bool _isLoading = false;
  
  // Settings
  bool _isPrivateProfile = false;
  bool _autoAcceptAppointments = true;
  List<int> _availableDays = [1, 2, 3, 4, 5, 6, 7];
  TimeOfDay _startTime = const TimeOfDay(hour: 9, minute: 0);
  TimeOfDay _endTime = const TimeOfDay(hour: 18, minute: 0);
  int _maxAppointmentsPerDay = 5;
  int _minNoticeHours = 2;

  final List<String> _dayNames = [
    'Pazartesi', 'Salı', 'Çarşamba', 'Perşembe', 
    'Cuma', 'Cumartesi', 'Pazar'
  ];

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    setState(() => _isLoading = true);
    
    try {
      final user = await _authService.getCurrentUserProfile();
      setState(() {
        _isPrivateProfile = user.isPrivateProfile;
        _autoAcceptAppointments = user.autoAcceptAppointments;
        _availableDays = user.availableDays;
        _maxAppointmentsPerDay = user.maxAppointmentsPerDay;
        _minNoticeHours = user.minNoticeHours;
        
        final hours = user.availableHours;
        _startTime = _parseTimeString(hours['start'] ?? '09:00');
        _endTime = _parseTimeString(hours['end'] ?? '18:00');
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Ayarlar yüklenemedi: $e')),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  TimeOfDay _parseTimeString(String timeString) {
    final parts = timeString.split(':');
    return TimeOfDay(hour: int.parse(parts[0]), minute: int.parse(parts[1]));
  }

  String _formatTimeOfDay(TimeOfDay time) {
    return '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
  }

  Future<void> _saveSettings() async {
    setState(() => _isLoading = true);
    
    try {
      await _authService.updateAppointmentSettings(
        isPrivateProfile: _isPrivateProfile,
        autoAcceptAppointments: _autoAcceptAppointments,
        availableDays: _availableDays,
        availableHours: {
          'start': _formatTimeOfDay(_startTime),
          'end': _formatTimeOfDay(_endTime),
        },
        maxAppointmentsPerDay: _maxAppointmentsPerDay,
        minNoticeHours: _minNoticeHours,
      );
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Ayarlar kaydedildi')),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Ayarlar kaydedilemedi: $e')),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final languageProvider = Provider.of<LanguageProvider>(context);
    final isDark = themeProvider.isDarkMode;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF121212) : Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: Icon(
            Icons.arrow_back_ios_rounded,
            color: isDark ? Colors.white : Colors.black,
          ),
        ),
        title: Text(
          'Randevu Ayarları',
          style: GoogleFonts.poppins(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: isDark ? Colors.white : Colors.black,
          ),
        ),
        actions: [
          if (!_isLoading)
            TextButton(
              onPressed: _saveSettings,
              child: Text(
                'Kaydet',
                style: GoogleFonts.poppins(
                  color: const Color(0xFF667eea),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
        ],
      ),
      body: _isLoading
          ? Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(
                  const Color(0xFF667eea),
                ),
              ),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Privacy Settings
                  _buildSection(
                    'Profil Gizliliği',
                    Icons.privacy_tip,
                    [
                      SwitchListTile(
                        title: Text(
                          'Gizli Profil',
                          style: GoogleFonts.poppins(
                            fontSize: 16,
                            color: isDark ? Colors.white : Colors.black,
                          ),
                        ),
                        subtitle: Text(
                          'Gizli profilde sadece takipçileriniz randevu talebinde bulunabilir',
                          style: GoogleFonts.poppins(
                            fontSize: 14,
                            color: isDark ? Colors.white70 : Colors.black54,
                          ),
                        ),
                        value: _isPrivateProfile,
                        onChanged: (value) => setState(() => _isPrivateProfile = value),
                        activeColor: const Color(0xFF667eea),
                      ),
                    ],
                    isDark,
                  ),

                  const SizedBox(height: 20),

                  // Appointment Acceptance
                  _buildSection(
                    'Randevu Kabulü',
                    Icons.check_circle,
                    [
                      SwitchListTile(
                        title: Text(
                          'Otomatik Kabul',
                          style: GoogleFonts.poppins(
                            fontSize: 16,
                            color: isDark ? Colors.white : Colors.black,
                          ),
                        ),
                        subtitle: Text(
                          'Randevu talepleri otomatik olarak kabul edilsin',
                          style: GoogleFonts.poppins(
                            fontSize: 14,
                            color: isDark ? Colors.white70 : Colors.black54,
                          ),
                        ),
                        value: _autoAcceptAppointments,
                        onChanged: (value) => setState(() => _autoAcceptAppointments = value),
                        activeColor: const Color(0xFF667eea),
                      ),
                    ],
                    isDark,
                  ),

                  const SizedBox(height: 20),

                  // Available Days
                  _buildSection(
                    'Müsait Günler',
                    Icons.calendar_today,
                    [
                      ...List.generate(7, (index) {
                        final dayNumber = index + 1;
                        final isSelected = _availableDays.contains(dayNumber);
                        
                        return CheckboxListTile(
                          title: Text(
                            _dayNames[index],
                            style: GoogleFonts.poppins(
                              fontSize: 16,
                              color: isDark ? Colors.white : Colors.black,
                            ),
                          ),
                          value: isSelected,
                          onChanged: (value) {
                            setState(() {
                              if (value == true) {
                                _availableDays.add(dayNumber);
                              } else {
                                _availableDays.remove(dayNumber);
                              }
                            });
                          },
                          activeColor: const Color(0xFF667eea),
                        );
                      }),
                    ],
                    isDark,
                  ),

                  const SizedBox(height: 20),

                  // Available Hours
                  _buildSection(
                    'Müsait Saatler',
                    Icons.access_time,
                    [
                      ListTile(
                        title: Text(
                          'Başlangıç Saati',
                          style: GoogleFonts.poppins(
                            fontSize: 16,
                            color: isDark ? Colors.white : Colors.black,
                          ),
                        ),
                        subtitle: Text(
                          _formatTimeOfDay(_startTime),
                          style: GoogleFonts.poppins(
                            fontSize: 14,
                            color: const Color(0xFF667eea),
                          ),
                        ),
                        trailing: Icon(
                          Icons.edit,
                          color: isDark ? Colors.white70 : Colors.black54,
                        ),
                        onTap: () async {
                          final time = await showTimePicker(
                            context: context,
                            initialTime: _startTime,
                          );
                          if (time != null) {
                            setState(() => _startTime = time);
                          }
                        },
                      ),
                      ListTile(
                        title: Text(
                          'Bitiş Saati',
                          style: GoogleFonts.poppins(
                            fontSize: 16,
                            color: isDark ? Colors.white : Colors.black,
                          ),
                        ),
                        subtitle: Text(
                          _formatTimeOfDay(_endTime),
                          style: GoogleFonts.poppins(
                            fontSize: 14,
                            color: const Color(0xFF667eea),
                          ),
                        ),
                        trailing: Icon(
                          Icons.edit,
                          color: isDark ? Colors.white70 : Colors.black54,
                        ),
                        onTap: () async {
                          final time = await showTimePicker(
                            context: context,
                            initialTime: _endTime,
                          );
                          if (time != null) {
                            setState(() => _endTime = time);
                          }
                        },
                      ),
                    ],
                    isDark,
                  ),

                  const SizedBox(height: 20),

                  // Limits
                  _buildSection(
                    'Sınırlar',
                    Icons.tune,
                    [
                      ListTile(
                        title: Text(
                          'Günlük Maksimum Randevu',
                          style: GoogleFonts.poppins(
                            fontSize: 16,
                            color: isDark ? Colors.white : Colors.black,
                          ),
                        ),
                        subtitle: Text(
                          '$_maxAppointmentsPerDay randevu',
                          style: GoogleFonts.poppins(
                            fontSize: 14,
                            color: const Color(0xFF667eea),
                          ),
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              onPressed: () {
                                if (_maxAppointmentsPerDay > 1) {
                                  setState(() => _maxAppointmentsPerDay--);
                                }
                              },
                              icon: Icon(
                                Icons.remove_circle_outline,
                                color: isDark ? Colors.white70 : Colors.black54,
                              ),
                            ),
                            IconButton(
                              onPressed: () {
                                setState(() => _maxAppointmentsPerDay++);
                              },
                              icon: Icon(
                                Icons.add_circle_outline,
                                color: isDark ? Colors.white70 : Colors.black54,
                              ),
                            ),
                          ],
                        ),
                      ),
                      ListTile(
                        title: Text(
                          'Minimum Önceden Bildirim',
                          style: GoogleFonts.poppins(
                            fontSize: 16,
                            color: isDark ? Colors.white : Colors.black,
                          ),
                        ),
                        subtitle: Text(
                          '$_minNoticeHours saat',
                          style: GoogleFonts.poppins(
                            fontSize: 14,
                            color: const Color(0xFF667eea),
                          ),
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              onPressed: () {
                                if (_minNoticeHours > 1) {
                                  setState(() => _minNoticeHours--);
                                }
                              },
                              icon: Icon(
                                Icons.remove_circle_outline,
                                color: isDark ? Colors.white70 : Colors.black54,
                              ),
                            ),
                            IconButton(
                              onPressed: () {
                                setState(() => _minNoticeHours++);
                              },
                              icon: Icon(
                                Icons.add_circle_outline,
                                color: isDark ? Colors.white70 : Colors.black54,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    isDark,
                  ),

                  const SizedBox(height: 40),

                  // Save Button
                  CustomButton(
                    text: 'Ayarları Kaydet',
                    onPressed: _saveSettings,
                    backgroundColor: const Color(0xFF667eea),
                    textColor: Colors.white,
                    height: 56,
                    borderRadius: 28,
                    icon: Icons.save,
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildSection(String title, IconData icon, List<Widget> children, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? Colors.white.withOpacity(0.05) : Colors.grey.withOpacity(0.05),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDark ? Colors.white.withOpacity(0.1) : Colors.grey.withOpacity(0.2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                icon,
                color: const Color(0xFF667eea),
                size: 24,
              ),
              const SizedBox(width: 12),
              Text(
                title,
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: isDark ? Colors.white : Colors.black,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ...children,
        ],
      ),
    );
  }
}
