import 'package:flutter/material.dart';
import 'blocked_users_screen.dart';
import 'package:provider/provider.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';
import '../providers/theme_provider.dart';
import '../design_system/patterns/screen_wrapper.dart';
import '../design_system/components/navigation/app_bar_widget.dart';
import '../design_system/components/cards/base_card.dart';
import '../design_system/tokens/app_spacing.dart';
import '../design_system/tokens/app_colors.dart';
import '../design_system/tokens/app_typography.dart';

class PrivacySettingsScreen extends StatefulWidget {
  const PrivacySettingsScreen({super.key});

  @override
  State<PrivacySettingsScreen> createState() => _PrivacySettingsScreenState();
}

class _PrivacySettingsScreenState extends State<PrivacySettingsScreen> {
  final AuthService _authService = AuthService();
  UserModel? _currentUser;
  bool _isLoading = true;
  bool _isSaving = false;

  // Privacy settings
  bool _isPrivateProfile = false;
  bool _autoAcceptAppointments = true;
  String _whoCanFollow = 'everyone'; // everyone, followers, nobody
  String _whoCanMessage = 'everyone'; // everyone, followers, nobody
  String _whoCanSendAppointment = 'everyone'; // everyone, followers, nobody
  String _whoCanSeeAvailability = 'everyone'; // everyone, followers, nobody
  bool _showOnlineStatus = true;
  bool _showLastSeen = true;

  // Appointment availability settings
  List<int> _availableDays = [1, 2, 3, 4, 5]; // Monday to Friday by default
  TimeOfDay _startTime = const TimeOfDay(hour: 9, minute: 0);
  TimeOfDay _endTime = const TimeOfDay(hour: 18, minute: 0);
  int _maxAppointmentsPerDay = 5;
  int _minNoticeHours = 24;

  @override
  void initState() {
    super.initState();
    _loadPrivacySettings();
  }

  Future<void> _loadPrivacySettings() async {
    try {
      final user = _authService.currentUser;
      if (user != null) {
        final userData = await _authService.getUserData(user.uid);
        if (userData != null && mounted) {
          setState(() {
            _currentUser = userData;
            _isPrivateProfile = userData.isPrivateProfile;
            _autoAcceptAppointments = userData.autoAcceptAppointments;
            _whoCanFollow =
                userData.privacySettings['whoCanFollow'] ?? 'everyone';
            _whoCanMessage =
                userData.privacySettings['whoCanMessage'] ?? 'everyone';
            _whoCanSendAppointment =
                userData.privacySettings['whoCanSendAppointment'] ?? 'everyone';
            _whoCanSeeAvailability =
                userData.privacySettings['whoCanSeeAvailability'] ?? 'everyone';
            _showOnlineStatus =
                userData.privacySettings['showOnlineStatus'] ?? true;
            _showLastSeen = userData.privacySettings['showLastSeen'] ?? true;

            // Load appointment availability settings
            _availableDays = List<int>.from(userData.availableDays);
            final startTimeStr = userData.availableHours['start'] ?? '09:00';
            final endTimeStr = userData.availableHours['end'] ?? '18:00';
            _startTime = _parseTimeOfDay(startTimeStr);
            _endTime = _parseTimeOfDay(endTimeStr);
            _maxAppointmentsPerDay = userData.maxAppointmentsPerDay;
            _minNoticeHours = userData.minNoticeHours;

            _isLoading = false;
          });
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Ayarlar yüklenemedi: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _savePrivacySettings() async {
    if (_currentUser == null) return;

    setState(() => _isSaving = true);

    try {
      // Update appointment settings
      final updatedAppointmentSettings =
          Map<String, dynamic>.from(_currentUser!.appointmentSettings);
      updatedAppointmentSettings['isPrivateProfile'] = _isPrivateProfile;
      updatedAppointmentSettings['autoAcceptAppointments'] =
          _autoAcceptAppointments;
      updatedAppointmentSettings['availableDays'] = _availableDays;
      updatedAppointmentSettings['availableHours'] = {
        'start': _formatTimeOfDay(_startTime),
        'end': _formatTimeOfDay(_endTime),
      };
      updatedAppointmentSettings['maxAppointmentsPerDay'] =
          _maxAppointmentsPerDay;
      updatedAppointmentSettings['minNoticeHours'] = _minNoticeHours;

      // Update privacy settings
      final updatedPrivacySettings = {
        'whoCanFollow': _whoCanFollow,
        'whoCanMessage': _whoCanMessage,
        'whoCanSendAppointment': _whoCanSendAppointment,
        'whoCanSeeAvailability': _whoCanSeeAvailability,
        'showOnlineStatus': _showOnlineStatus,
        'showLastSeen': _showLastSeen,
      };

      await _authService.updateUserPrivacySettings(
        _currentUser!.id,
        updatedPrivacySettings,
        updatedAppointmentSettings,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Gizlilik ayarları kaydedildi'),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
          ),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Ayarlar kaydedilemedi: $e'),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDark = themeProvider.isDarkMode;
    final colors = AppColors(isDark: isDark);

    return Scaffold(
      appBar: AppBarWidget(
        title: 'Gizlilik Ayarları',
        showBackButton: true,
        actions: [
          if (!_isLoading)
            TextButton(
              onPressed: _isSaving ? null : _savePrivacySettings,
              child: _isSaving
                  ? SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor:
                            AlwaysStoppedAnimation<Color>(colors.primary),
                      ),
                    )
                  : Text(
                      'Kaydet',
                      style: TextStyle(
                        color: colors.primary,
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
            // Profile Privacy Section
            BaseCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.lock_outline, color: colors.primary, size: 24),
                      const SizedBox(width: AppSpacing.md),
                      Text(
                        'Profil Gizliliği',
                        style: AppTypography.headingMedium.copyWith(
                          color: colors.textPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  _buildSwitchTile(
                    title: 'Gizli Profil',
                    subtitle: 'Profilinizi sadece takipçileriniz görebilir',
                    value: _isPrivateProfile,
                    onChanged: (value) =>
                        setState(() => _isPrivateProfile = value),
                    colors: colors,
                  ),
                ],
              ),
            ),

            const SizedBox(height: AppSpacing.lg),

            // Blocked Users Section
            BaseCard(
              child: InkWell(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const BlockedUsersScreen(),
                    ),
                  );
                },
                borderRadius: BorderRadius.circular(16),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8.0),
                  child: Row(
                    children: [
                      Icon(Icons.block, color: colors.error, size: 24),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Text(
                          'Engellenen Kullanıcılar',
                          style: AppTypography.headingMedium.copyWith(
                            color: colors.textPrimary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      Icon(
                        Icons.arrow_forward_ios_rounded,
                        size: 16,
                        color: colors.textTertiary,
                      ),
                    ],
                  ),
                ),
              ),
            ),

            const SizedBox(height: AppSpacing.lg),

            // Appointment Settings Section
            BaseCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.event_available,
                          color: colors.primary, size: 24),
                      const SizedBox(width: AppSpacing.md),
                      Text(
                        'Randevu Ayarları',
                        style: AppTypography.headingMedium.copyWith(
                          color: colors.textPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  _buildSwitchTile(
                    title: 'Otomatik Randevu Kabul',
                    subtitle: 'Randevu talepleri otomatik olarak kabul edilsin',
                    value: _autoAcceptAppointments,
                    onChanged: (value) =>
                        setState(() => _autoAcceptAppointments = value),
                    colors: colors,
                  ),
                ],
              ),
            ),

            const SizedBox(height: AppSpacing.lg),

            // Appointment Availability Section
            BaseCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.calendar_today,
                          color: colors.primary, size: 24),
                      const SizedBox(width: AppSpacing.md),
                      Text(
                        'Randevu Müsaitlik Ayarları',
                        style: AppTypography.headingMedium.copyWith(
                          color: colors.textPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.lg),

                  // Available Days
                  Text(
                    'Randevu Kabul Edilen Günler',
                    style: AppTypography.bodyMedium.copyWith(
                      color: colors.textSecondary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  _buildDaySelector(colors),

                  const SizedBox(height: AppSpacing.lg),

                  // Available Hours
                  Text(
                    'Randevu Saatleri',
                    style: AppTypography.bodyMedium.copyWith(
                      color: colors.textSecondary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Row(
                    children: [
                      Expanded(
                        child: _buildTimeSelector(
                          label: 'Başlangıç',
                          time: _startTime,
                          onTap: () => _selectTime(context, true),
                          colors: colors,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: _buildTimeSelector(
                          label: 'Bitiş',
                          time: _endTime,
                          onTap: () => _selectTime(context, false),
                          colors: colors,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: AppSpacing.lg),

                  // Max Appointments Per Day
                  Text(
                    'Günlük Maksimum Randevu Sayısı',
                    style: AppTypography.bodyMedium.copyWith(
                      color: colors.textSecondary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    decoration: BoxDecoration(
                      color: colors.surfaceVariant,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: colors.border),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            '$_maxAppointmentsPerDay randevu',
                            style: AppTypography.bodyLarge.copyWith(
                              color: colors.textPrimary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        Row(
                          children: [
                            IconButton(
                              icon: Icon(Icons.remove_circle_outline,
                                  color: colors.primary),
                              onPressed: _maxAppointmentsPerDay > 1
                                  ? () =>
                                      setState(() => _maxAppointmentsPerDay--)
                                  : null,
                            ),
                            IconButton(
                              icon: Icon(Icons.add_circle_outline,
                                  color: colors.primary),
                              onPressed: _maxAppointmentsPerDay < 20
                                  ? () =>
                                      setState(() => _maxAppointmentsPerDay++)
                                  : null,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: AppSpacing.lg),

                  // Minimum Notice Hours
                  Text(
                    'Minimum Bildirim Süresi (Saat)',
                    style: AppTypography.bodyMedium.copyWith(
                      color: colors.textSecondary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    decoration: BoxDecoration(
                      color: colors.surfaceVariant,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: colors.border),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '$_minNoticeHours saat önceden',
                                style: AppTypography.bodyLarge.copyWith(
                                  color: colors.textPrimary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: AppSpacing.xs),
                              Text(
                                'Randevular en az bu kadar önceden alınmalı',
                                style: AppTypography.bodySmall.copyWith(
                                  color: colors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Row(
                          children: [
                            IconButton(
                              icon: Icon(Icons.remove_circle_outline,
                                  color: colors.primary),
                              onPressed: _minNoticeHours > 1
                                  ? () => setState(() => _minNoticeHours--)
                                  : null,
                            ),
                            IconButton(
                              icon: Icon(Icons.add_circle_outline,
                                  color: colors.primary),
                              onPressed: _minNoticeHours < 168
                                  ? () => setState(() => _minNoticeHours++)
                                  : null,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: AppSpacing.lg),

            // Follow Settings Section
            BaseCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.person_add_outlined,
                          color: colors.primary, size: 24),
                      const SizedBox(width: AppSpacing.md),
                      Text(
                        'Takip İzinleri',
                        style: AppTypography.headingMedium.copyWith(
                          color: colors.textPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Text(
                    'Kimler takip isteği gönderebilir?',
                    style: AppTypography.bodyMedium.copyWith(
                      color: colors.textSecondary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  _buildRadioTile(
                    title: 'Herkes',
                    value: 'everyone',
                    groupValue: _whoCanFollow,
                    onChanged: (value) =>
                        setState(() => _whoCanFollow = value!),
                    colors: colors,
                  ),
                  _buildRadioTile(
                    title: 'Sadece Takipçilerim',
                    value: 'followers',
                    groupValue: _whoCanFollow,
                    onChanged: (value) =>
                        setState(() => _whoCanFollow = value!),
                    colors: colors,
                  ),
                  _buildRadioTile(
                    title: 'Kimse',
                    value: 'nobody',
                    groupValue: _whoCanFollow,
                    onChanged: (value) =>
                        setState(() => _whoCanFollow = value!),
                    colors: colors,
                  ),
                ],
              ),
            ),

            const SizedBox(height: AppSpacing.lg),

            // Appointment Request Settings Section
            BaseCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.event_note, color: colors.primary, size: 24),
                      const SizedBox(width: AppSpacing.md),
                      Text(
                        'Randevu İsteği İzinleri',
                        style: AppTypography.headingMedium.copyWith(
                          color: colors.textPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Text(
                    'Kimler size randevu isteği gönderebilir?',
                    style: AppTypography.bodyMedium.copyWith(
                      color: colors.textSecondary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  _buildRadioTile(
                    title: 'Herkes',
                    value: 'everyone',
                    groupValue: _whoCanSendAppointment,
                    onChanged: (value) =>
                        setState(() => _whoCanSendAppointment = value!),
                    colors: colors,
                  ),
                  _buildRadioTile(
                    title: 'Sadece Takipçilerim',
                    value: 'followers',
                    groupValue: _whoCanSendAppointment,
                    onChanged: (value) =>
                        setState(() => _whoCanSendAppointment = value!),
                    colors: colors,
                  ),
                  _buildRadioTile(
                    title: 'Kimse',
                    value: 'nobody',
                    groupValue: _whoCanSendAppointment,
                    onChanged: (value) =>
                        setState(() => _whoCanSendAppointment = value!),
                    colors: colors,
                  ),
                ],
              ),
            ),

            const SizedBox(height: AppSpacing.lg),

            // Availability Visibility Settings Section
            BaseCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.event_available_outlined,
                          color: colors.primary, size: 24),
                      const SizedBox(width: AppSpacing.md),
                      Text(
                        'Müsaitlik Bilgisi Görünürlüğü',
                        style: AppTypography.headingMedium.copyWith(
                          color: colors.textPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Text(
                    'Müsait günlerinizi ve saatlerinizi kimler görebilir?',
                    style: AppTypography.bodyMedium.copyWith(
                      color: colors.textSecondary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  _buildRadioTile(
                    title: 'Herkes',
                    value: 'everyone',
                    groupValue: _whoCanSeeAvailability,
                    onChanged: (value) =>
                        setState(() => _whoCanSeeAvailability = value!),
                    colors: colors,
                  ),
                  _buildRadioTile(
                    title: 'Sadece Takipçilerim',
                    value: 'followers',
                    groupValue: _whoCanSeeAvailability,
                    onChanged: (value) =>
                        setState(() => _whoCanSeeAvailability = value!),
                    colors: colors,
                  ),
                  _buildRadioTile(
                    title: 'Kimse',
                    value: 'nobody',
                    groupValue: _whoCanSeeAvailability,
                    onChanged: (value) =>
                        setState(() => _whoCanSeeAvailability = value!),
                    colors: colors,
                  ),
                ],
              ),
            ),

            const SizedBox(height: AppSpacing.lg),

            // Message Settings Section
            BaseCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.message_outlined,
                          color: colors.primary, size: 24),
                      const SizedBox(width: AppSpacing.md),
                      Text(
                        'Mesaj İzinleri',
                        style: AppTypography.headingMedium.copyWith(
                          color: colors.textPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Text(
                    'Kimler size mesaj gönderebilir?',
                    style: AppTypography.bodyMedium.copyWith(
                      color: colors.textSecondary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  _buildRadioTile(
                    title: 'Herkes',
                    value: 'everyone',
                    groupValue: _whoCanMessage,
                    onChanged: (value) =>
                        setState(() => _whoCanMessage = value!),
                    colors: colors,
                  ),
                  _buildRadioTile(
                    title: 'Sadece Takipçilerim',
                    value: 'followers',
                    groupValue: _whoCanMessage,
                    onChanged: (value) =>
                        setState(() => _whoCanMessage = value!),
                    colors: colors,
                  ),
                  _buildRadioTile(
                    title: 'Kimse',
                    value: 'nobody',
                    groupValue: _whoCanMessage,
                    onChanged: (value) =>
                        setState(() => _whoCanMessage = value!),
                    colors: colors,
                  ),
                ],
              ),
            ),

            const SizedBox(height: AppSpacing.lg),

            // Activity Status Section
            BaseCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.visibility_outlined,
                          color: colors.primary, size: 24),
                      const SizedBox(width: AppSpacing.md),
                      Text(
                        'Aktivite Durumu',
                        style: AppTypography.headingMedium.copyWith(
                          color: colors.textPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  _buildSwitchTile(
                    title: 'Çevrimiçi Durumunu Göster',
                    subtitle:
                        'Diğer kullanıcılar çevrimiçi olduğunuzu görebilir',
                    value: _showOnlineStatus,
                    onChanged: (value) =>
                        setState(() => _showOnlineStatus = value),
                    colors: colors,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  _buildSwitchTile(
                    title: 'Son Görülme Zamanını Göster',
                    subtitle:
                        'Diğer kullanıcılar en son ne zaman aktif olduğunuzu görebilir',
                    value: _showLastSeen,
                    onChanged: (value) => setState(() => _showLastSeen = value),
                    colors: colors,
                  ),
                ],
              ),
            ),

            const SizedBox(height: AppSpacing.xxl),
          ],
        ),
      ),
    );
  }

  Widget _buildSwitchTile({
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
    required AppColors colors,
  }) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: colors.surfaceVariant,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colors.border),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTypography.bodyLarge.copyWith(
                    fontWeight: FontWeight.w600,
                    color: colors.textPrimary,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  subtitle,
                  style: AppTypography.bodySmall.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(
            height: 32,
            child: FittedBox(
              fit: BoxFit.contain,
              child: Switch(
                value: value,
                onChanged: onChanged,
                activeColor: Colors.white,
                activeTrackColor: colors.primary,
                inactiveThumbColor: Colors.white,
                inactiveTrackColor: colors.textTertiary.withValues(alpha: 0.3),
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                trackOutlineColor: WidgetStateProperty.resolveWith((states) {
                  if (states.contains(WidgetState.selected)) {
                    return Colors.transparent;
                  }
                  return colors.border;
                }),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRadioTile({
    required String title,
    required String value,
    required String groupValue,
    required ValueChanged<String?> onChanged,
    required AppColors colors,
  }) {
    final isSelected = value == groupValue;
    return GestureDetector(
      onTap: () => onChanged(value),
      child: Container(
        margin: const EdgeInsets.only(bottom: AppSpacing.sm),
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: isSelected
              ? colors.primary.withValues(alpha: 0.1)
              : colors.surfaceVariant,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? colors.primary : colors.border,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Radio<String>(
              value: value,
              groupValue: groupValue,
              onChanged: onChanged,
              activeColor: colors.primary,
            ),
            const SizedBox(width: AppSpacing.sm),
            Text(
              title,
              style: AppTypography.bodyMedium.copyWith(
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                color: colors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDaySelector(AppColors colors) {
    final days = [
      {'value': 1, 'label': 'Pzt'},
      {'value': 2, 'label': 'Sal'},
      {'value': 3, 'label': 'Çar'},
      {'value': 4, 'label': 'Per'},
      {'value': 5, 'label': 'Cum'},
      {'value': 6, 'label': 'Cmt'},
      {'value': 7, 'label': 'Paz'},
    ];

    return Row(
      children: days.map((day) {
        final isSelected = _availableDays.contains(day['value']);
        return Expanded(
          child: GestureDetector(
            onTap: () {
              setState(() {
                if (isSelected) {
                  _availableDays.remove(day['value']);
                } else {
                  _availableDays.add(day['value'] as int);
                }
                _availableDays.sort();
              });
            },
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 2),
              height: 45,
              decoration: BoxDecoration(
                color: isSelected ? colors.primary : colors.surfaceVariant,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isSelected ? colors.primary : colors.border,
                  width: isSelected ? 2 : 1,
                ),
              ),
              child: Center(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Text(
                      day['label'] as String,
                      style: AppTypography.bodyMedium.copyWith(
                        color: isSelected ? Colors.white : colors.textPrimary,
                        fontWeight:
                            isSelected ? FontWeight.w600 : FontWeight.normal,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildTimeSelector({
    required String label,
    required TimeOfDay time,
    required VoidCallback onTap,
    required AppColors colors,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: colors.surfaceVariant,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: colors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: AppTypography.bodySmall.copyWith(
                color: colors.textSecondary,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  _formatTimeOfDay(time),
                  style: AppTypography.bodyLarge.copyWith(
                    color: colors.textPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Icon(Icons.access_time, color: colors.primary, size: 20),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _selectTime(BuildContext context, bool isStartTime) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: isStartTime ? _startTime : _endTime,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            timePickerTheme: TimePickerThemeData(
              backgroundColor: AppColors(
                      isDark: Theme.of(context).brightness == Brightness.dark)
                  .surface,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        if (isStartTime) {
          _startTime = picked;
        } else {
          _endTime = picked;
        }
      });
    }
  }

  String _formatTimeOfDay(TimeOfDay time) {
    return '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
  }

  TimeOfDay _parseTimeOfDay(String timeStr) {
    final parts = timeStr.split(':');
    return TimeOfDay(
      hour: int.parse(parts[0]),
      minute: int.parse(parts[1]),
    );
  }
}
