import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../design_system/patterns/screen_wrapper.dart';
import '../design_system/components/buttons/primary_button.dart';
import '../design_system/components/navigation/app_bar_widget.dart';
import '../design_system/tokens/app_spacing.dart';

class AppointmentSettingsScreen extends StatefulWidget {
  const AppointmentSettingsScreen({super.key});

  @override
  State<AppointmentSettingsScreen> createState() =>
      _AppointmentSettingsScreenState();
}

class _AppointmentSettingsScreenState extends State<AppointmentSettingsScreen> {
  final AuthService _authService = AuthService();
  bool _isLoading = false;

  // Settings
  bool _isPrivateProfile = false;
  bool _autoAcceptAppointments = false;
  List<int> _availableDays = [1, 2, 3, 4, 5, 6, 7];
  TimeOfDay _startTime = const TimeOfDay(hour: 9, minute: 0);
  TimeOfDay _endTime = const TimeOfDay(hour: 18, minute: 0);
  int _maxAppointmentsPerDay = 5;
  int _minNoticeHours = 2;

  final List<String> _dayNames = ['Pt', 'Sa', 'Ça', 'Pe', 'Cu', 'Ct', 'Pz'];

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    setState(() => _isLoading = true);

    try {
      final user = await _authService.getCurrentUserProfile();
      print('📥 Ayarlar yükleniyor...');
      print('   autoAcceptAppointments: ${user.autoAcceptAppointments}');
      print('   appointmentSettings: ${user.appointmentSettings}');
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
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;

    return Scaffold(
      appBar: AppBarWidget(
        title: 'Randevu Ayarları',
        showBackButton: true,
        actions: [
          if (!_isLoading)
            TextButton(
              onPressed: _saveSettings,
              child: Text(
                'Kaydet',
                style: textTheme.labelLarge?.copyWith(
                  color: theme.colorScheme.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
        ],
      ),
      body: ScreenWrapper(
        isLoading: _isLoading,
        loadingMessage: 'Ayarlar yükleniyor...',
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
                    style: textTheme.bodyLarge,
                  ),
                  subtitle: Text(
                    'Gizli profilde sadece takipçileriniz randevu talebinde bulunabilir',
                    style: textTheme.bodyMedium,
                  ),
                  value: _isPrivateProfile,
                  onChanged: (value) =>
                      setState(() => _isPrivateProfile = value),
                  activeThumbColor: theme.colorScheme.primary,
                ),
              ],
            ),

            const SizedBox(height: AppSpacing.lg),

            // Appointment Acceptance
            _buildSection(
              'Randevu Kabulü',
              Icons.check_circle,
              [
                SwitchListTile(
                  title: Text(
                    'Otomatik Kabul',
                    style: textTheme.bodyLarge,
                  ),
                  subtitle: Text(
                    'Randevu talepleri otomatik olarak kabul edilsin',
                    style: textTheme.bodyMedium,
                  ),
                  value: _autoAcceptAppointments,
                  onChanged: (value) =>
                      setState(() => _autoAcceptAppointments = value),
                  activeThumbColor: theme.colorScheme.primary,
                ),
              ],
            ),

            const SizedBox(height: AppSpacing.lg),

            // Available Days
            _buildSection(
              'Müsait Günler',
              Icons.calendar_today,
              [
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: List.generate(7, (index) {
                      final dayNumber = index + 1;
                      final isSelected = _availableDays.contains(dayNumber);

                      return Expanded(
                        child: GestureDetector(
                          onTap: () {
                            setState(() {
                              if (isSelected) {
                                _availableDays.remove(dayNumber);
                              } else {
                                _availableDays.add(dayNumber);
                              }
                            });
                          },
                          child: Container(
                            margin: const EdgeInsets.only(right: 3),
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              gradient: isSelected
                                  ? LinearGradient(
                                      colors: [
                                        theme.colorScheme.primary
                                            .withValues(alpha: 0.15),
                                        theme.colorScheme.primary
                                            .withValues(alpha: 0.08),
                                      ],
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                    )
                                  : null,
                              color: isSelected
                                  ? null
                                  : theme.colorScheme.surfaceContainerHighest,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: isSelected
                                    ? theme.colorScheme.primary
                                        .withValues(alpha: 0.4)
                                    : theme.colorScheme.outline
                                        .withValues(alpha: 0.2),
                                width: isSelected ? 1.5 : 1,
                              ),
                              boxShadow: isSelected
                                  ? [
                                      BoxShadow(
                                        color: theme.colorScheme.primary
                                            .withValues(alpha: 0.1),
                                        blurRadius: 3,
                                        offset: const Offset(0, 1),
                                      ),
                                    ]
                                  : null,
                            ),
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                _dayNames[index],
                                style: textTheme.bodySmall?.copyWith(
                                  color: isSelected
                                      ? theme.colorScheme.primary
                                      : theme.colorScheme.onSurfaceVariant,
                                  fontWeight: isSelected
                                      ? FontWeight.bold
                                      : FontWeight.normal,
                                  fontSize: 10,
                                  letterSpacing: -0.5,
                                ),
                                textAlign: TextAlign.center,
                                maxLines: 1,
                              ),
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                ),
              ],
            ),

            const SizedBox(height: AppSpacing.lg),

            // Available Hours
            _buildSection(
              'Müsait Saatler',
              Icons.access_time,
              [
                ListTile(
                  title: Text(
                    'Başlangıç Saati',
                    style: textTheme.bodyLarge,
                  ),
                  subtitle: Text(
                    _formatTimeOfDay(_startTime),
                    style: textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.primary,
                    ),
                  ),
                  trailing: Icon(
                    Icons.edit,
                    color: theme.colorScheme.onSurfaceVariant,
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
                    style: textTheme.bodyLarge,
                  ),
                  subtitle: Text(
                    _formatTimeOfDay(_endTime),
                    style: textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.primary,
                    ),
                  ),
                  trailing: Icon(
                    Icons.edit,
                    color: theme.colorScheme.onSurfaceVariant,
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
            ),

            const SizedBox(height: AppSpacing.lg),

            // Limits
            _buildSection(
              'Sınırlar',
              Icons.tune,
              [
                ListTile(
                  title: Text(
                    'Günlük Maksimum Randevu',
                    style: textTheme.bodyLarge,
                  ),
                  subtitle: Text(
                    '$_maxAppointmentsPerDay randevu',
                    style: textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.primary,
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
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      IconButton(
                        onPressed: () {
                          setState(() => _maxAppointmentsPerDay++);
                        },
                        icon: Icon(
                          Icons.add_circle_outline,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                ListTile(
                  title: Text(
                    'Minimum Önceden Bildirim',
                    style: textTheme.bodyLarge,
                  ),
                  subtitle: Text(
                    '$_minNoticeHours saat',
                    style: textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.primary,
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
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      IconButton(
                        onPressed: () {
                          setState(() => _minNoticeHours++);
                        },
                        icon: Icon(
                          Icons.add_circle_outline,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: AppSpacing.huge),

            // Save Button
            PrimaryButton(
              text: 'Ayarları Kaydet',
              icon: Icons.save,
              onPressed: _saveSettings,
              width: double.infinity,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSection(String title, IconData icon, List<Widget> children) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: theme.colorScheme.outline.withValues(alpha: 0.2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                icon,
                color: theme.colorScheme.primary,
                size: 24,
              ),
              const SizedBox(width: AppSpacing.md),
              Text(
                title,
                style: textTheme.headlineSmall,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          ...children,
        ],
      ),
    );
  }
}
