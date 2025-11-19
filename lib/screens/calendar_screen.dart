import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../models/appointment_model.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';
import '../services/appointment_service.dart';
import '../providers/theme_provider.dart';
import '../design_system/patterns/screen_wrapper.dart';
import '../design_system/components/cards/appointment_card.dart';
import '../design_system/components/navigation/app_bar_widget.dart';
import '../design_system/components/feedback/empty_state.dart';
import '../design_system/tokens/app_spacing.dart';
import '../design_system/tokens/app_colors.dart';
import '../widgets/mini_calendar_widget.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  final AuthService _authService = AuthService();
  final AppointmentService _appointmentService = AppointmentService();

  List<AppointmentModel> _appointments = [];
  List<UserModel> _users = [];
  bool _isLoading = true;
  UserModel? _currentUser;
  Set<String> _blockedDates = {};
  Map<String, List<String>> _blockedTimeSlots = {};

  DateTime _selectedMonth = DateTime.now();
  DateTime? _selectedDay;
  Map<int, List<AppointmentModel>> _appointmentsByDay = {};

  @override
  void initState() {
    super.initState();
    _selectedDay = DateTime.now();
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      final appointments = await _appointmentService.getAllAppointments();
      final users = await _authService.getAllUsers();
      final currentUser = await _authService.getCurrentUserProfile();

      setState(() {
        _appointments = appointments;
        _users = users;
        _currentUser = currentUser;
        _blockedDates = Set<String>.from(currentUser.blockedDates);
        _blockedTimeSlots = currentUser.blockedTimeSlots;
        _isLoading = false;
      });

      _loadAppointmentsForMonth();
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _loadAppointmentsForMonth() {
    _appointmentsByDay.clear();

    for (final appointment in _appointments) {
      // Only show accepted and completed appointments on calendar
      if (appointment.status == AppointmentStatus.accepted ||
          appointment.status == AppointmentStatus.completed) {
        // Check if appointment is in selected month
        if (appointment.dateTime.year == _selectedMonth.year &&
            appointment.dateTime.month == _selectedMonth.month) {
          final day = appointment.dateTime.day;
          
          if (_appointmentsByDay[day] == null) {
            _appointmentsByDay[day] = [];
          }
          _appointmentsByDay[day]!.add(appointment);
        }
      }
    }
  }

  List<AppointmentModel> _getEventsForDay(int day) {
    return _appointmentsByDay[day] ?? [];
  }
  
  void _changeMonth(int delta) {
    setState(() {
      _selectedMonth = DateTime(_selectedMonth.year, _selectedMonth.month + delta, 1);
    });
    _loadAppointmentsForMonth();
  }

  UserModel? _getUserById(String userId) {
    try {
      return _users.firstWhere((user) => user.id == userId);
    } catch (e) {
      return null;
    }
  }

  Color _getStatusColor(AppointmentStatus status) {
    switch (status) {
      case AppointmentStatus.accepted:
        return Colors.green;
      case AppointmentStatus.completed:
        return Colors.blue;
      default:
        return Colors.grey;
    }
  }

  String _getStatusText(AppointmentStatus status) {
    switch (status) {
      case AppointmentStatus.accepted:
        return 'Kabul Edildi';
      case AppointmentStatus.completed:
        return 'Tamamlandı';
      default:
        return 'Bilinmiyor';
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;

    return Scaffold(
      appBar: AppBarWidget(
        title: 'Takvim',
        showBackButton: true,
        actions: [
          IconButton(
            onPressed: () {
              Navigator.pushNamed(context, '/create-appointment');
            },
            icon: Icon(
              Icons.add,
              color: theme.colorScheme.primary,
            ),
          ),
        ],
      ),
      body: ScreenWrapper(
        isLoading: _isLoading,
        loadingMessage: 'Takvim yükleniyor...',
        scrollable: false,
        applyPadding: false,
        child: Column(
          children: [
            // Legend
            Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: _buildCalendarLegend(),
            ),
            
            // Calendar
            Padding(
              padding: const EdgeInsets.all(AppSpacing.xxl),
              child: MiniCalendarWidget(
                key: ValueKey('${_currentUser?.id}_${_selectedMonth.year}_${_selectedMonth.month}'),
                selectedMonth: _selectedMonth,
                selectedDay: _selectedDay,
                appointmentsByDay: _appointmentsByDay,
                blockedDates: _blockedDates,
                onMonthChange: _changeMonth,
                onDayTap: (day) {
                  final selectedDate = DateTime(_selectedMonth.year, _selectedMonth.month, day);
                  setState(() {
                    _selectedDay = selectedDate;
                  });
                },
                showBlockedDates: true,
                availableDays: _currentUser?.availableDays,
                blockedTimeSlots: _blockedTimeSlots,
              ),
            ),

            // Selected Day Details
            if (_selectedDay != null) ...[
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xxl),
                child: _buildSelectedDayDetails(),
              ),
              const SizedBox(height: AppSpacing.lg),
            ],

            // Selected Day Events
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xxl),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Selected Day Header
                    if (_selectedDay != null) ...[
                      Row(
                        children: [
                          Icon(
                            Icons.event,
                            color: theme.colorScheme.primary,
                            size: 24,
                          ),
                          const SizedBox(width: AppSpacing.md),
                          Text(
                            '${_selectedDay!.day} ${_getMonthName(_selectedDay!.month)} ${_selectedDay!.year}',
                            style: textTheme.headlineSmall,
                          ),
                          const Spacer(),
                          Text(
                            '${_getEventsForDay(_selectedDay!.day).length} randevu',
                            style: textTheme.bodyMedium,
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.lg),
                    ],

                    const SizedBox(height: AppSpacing.md),

                    // Events List
                    Expanded(
                      child: _selectedDay != null && _getEventsForDay(_selectedDay!.day).isEmpty
                          ? const EmptyState(
                              icon: Icons.event_busy,
                              title: 'Bu tarihte randevu yok',
                              message:
                                  'Yeni randevu oluşturmak için + butonuna tıklayın',
                            )
                          : _selectedDay != null
                              ? ListView.builder(
                                  itemCount: _getEventsForDay(_selectedDay!.day).length,
                                  cacheExtent: 100,
                                  itemBuilder: (context, index) {
                                    final appointment = _getEventsForDay(_selectedDay!.day)[index];
                                    return Padding(
                                      padding: const EdgeInsets.only(bottom: AppSpacing.md),
                                      child: AppointmentCard(
                                        appointment: appointment,
                                        compact: true,
                                      ),
                                    );
                                  },
                                )
                              : const SizedBox.shrink(),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _getMonthName(int month) {
    switch (month) {
      case 1:
        return 'Ocak';
      case 2:
        return 'Şubat';
      case 3:
        return 'Mart';
      case 4:
        return 'Nisan';
      case 5:
        return 'Mayıs';
      case 6:
        return 'Haziran';
      case 7:
        return 'Temmuz';
      case 8:
        return 'Ağustos';
      case 9:
        return 'Eylül';
      case 10:
        return 'Ekim';
      case 11:
        return 'Kasım';
      case 12:
        return 'Aralık';
      default:
        return '';
    }
  }

  Widget _buildSelectedDayDetails() {
    if (_selectedDay == null) return const SizedBox.shrink();
    
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final colors = AppColors(isDark: isDark);
    final dateStr = _formatDate(_selectedDay!);
    final isBlocked = _blockedDates.contains(dateStr);
    final isPast = _selectedDay!.isBefore(DateTime.now().subtract(const Duration(days: 1)));
    final appointments = _getEventsForDay(_selectedDay!.day);

    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              Icon(Icons.calendar_today, color: colors.primary, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  DateFormat('d MMMM yyyy, EEEE', 'tr_TR').format(_selectedDay!),
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: colors.textPrimary,
                  ),
                ),
              ),
              if (isBlocked)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.red.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.red),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.block, size: 14, color: Colors.red),
                      const SizedBox(width: 4),
                      Text(
                        'Kapalı',
                        style: TextStyle(
                          color: Colors.red,
                          fontWeight: FontWeight.w600,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          
          if (appointments.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.md),
            Text(
              '${appointments.length} Randevu',
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.textSecondary,
              ),
            ),
          ],
          
          // Time Slots Management
          if (!isPast) ...[
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                Icon(Icons.block, color: colors.primary, size: 18),
                const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: Text(
                    'Randevu kabul edemeyeceğiniz gün veya saati seçin',
                    style: theme.textTheme.labelMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: colors.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            
            // Action buttons
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () async {
                      if (isBlocked) {
                        await _authService.unblockDate(_selectedDay!);
                        setState(() {
                          _blockedDates.remove(dateStr);
                        });
                      } else {
                        await _authService.blockDate(_selectedDay!);
                        setState(() {
                          _blockedDates.add(dateStr);
                        });
                      }
                      
                      await _loadData();
                      
                      if (mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(isBlocked ? 'Gün açıldı' : 'Gün kapatıldı'),
                            backgroundColor: colors.primary,
                            duration: const Duration(seconds: 2),
                          ),
                        );
                      }
                    },
                    icon: Icon(
                      isBlocked ? Icons.lock_open : Icons.block,
                      size: 18,
                    ),
                    label: Text(isBlocked ? 'Tüm Günü Aç' : 'Tüm Günü Kapat'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: isBlocked ? Colors.green : Colors.red,
                      side: BorderSide(
                        color: isBlocked ? Colors.green : Colors.red,
                        width: 1.5,
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _showTimeRangeDialog(_selectedDay!),
                    icon: Icon(Icons.schedule, size: 18, color: colors.primary),
                    label: const Text('Saat Aralığı'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: colors.primary,
                      side: BorderSide(color: colors.primary, width: 1.5),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
              ],
            ),
          ] else ...[
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                Icon(Icons.info_outline, size: 16, color: Colors.orange),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Geçmiş tarihler kapatılamaz',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: Colors.orange,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  void _showDayOptionsDialog(DateTime date) {
    // Bu metod artık kullanılmıyor, inline gösterim yapılıyor
    final dateStr = _formatDate(date);
    final isBlocked = _blockedDates.contains(dateStr);
    final isPast = date.isBefore(DateTime.now().subtract(const Duration(days: 1)));
    final appointments = _getEventsForDay(date.day);
    final theme = Theme.of(context);
    
    print('📅 Gün seçildi - Tarih: $dateStr');
    print('🚫 Kapalı mı: $isBlocked');
    print('📆 Randevu sayısı: ${appointments.length}');
    print('⏰ Geçmiş mi: $isPast');

    // Dialog artık kullanılmıyor, inline gösterim var
    /*showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      isDismissible: true,
      enableDrag: true,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.5,
        minChildSize: 0.3,
        maxChildSize: 0.9,
        builder: (context, scrollController) => Container(
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          ),
          padding: const EdgeInsets.all(20),
          child: SingleChildScrollView(
            controller: scrollController,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
            // Header
            Row(
              children: [
                Icon(Icons.calendar_today, color: theme.colorScheme.primary),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    DateFormat('d MMMM yyyy, EEEE', 'tr_TR').format(date),
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                if (isBlocked)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.red.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.red),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.block, size: 16, color: Colors.red),
                        const SizedBox(width: 4),
                        Text(
                          'Kapalı',
                          style: TextStyle(
                            color: Colors.red,
                            fontWeight: FontWeight.w600,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 20),

            // Appointments
            if (appointments.isNotEmpty) ...[
              Text(
                'Randevular (${appointments.length})',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 12),
              ...appointments.map((appointment) => Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: theme.colorScheme.outline.withValues(alpha: 0.2)),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 4,
                      height: 40,
                      decoration: BoxDecoration(
                        color: _getStatusColor(appointment.status),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            appointment.title,
                            style: theme.textTheme.bodyLarge?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${appointment.dateTime.hour}:${appointment.dateTime.minute.toString().padLeft(2, '0')} - ${appointment.location}',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              )),
              const SizedBox(height: 20),
            ],

            // Block/Unblock Button
            if (!isPast) ...[
              const Divider(),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: () async {
                    Navigator.pop(context);
                    await _toggleDayBlock(date, isBlocked);
                  },
                  style: FilledButton.styleFrom(
                    backgroundColor: isBlocked ? Colors.green : Colors.red,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  icon: Icon(isBlocked ? Icons.lock_open : Icons.block),
                  label: Text(
                    isBlocked ? 'Bu Günü Aç' : 'Bu Günü Kapat',
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                isBlocked
                    ? 'Bu günü açarsanız, randevu alınabilir hale gelir.'
                    : 'Bu günü kapatırsanız, kimse randevu alamaz.',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
            ] else ...[
              const Divider(),
              const SizedBox(height: 12),
              Row(
                children: [
                  Icon(Icons.info_outline, size: 20, color: Colors.orange),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Geçmiş tarihler için işlem yapılamaz.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: Colors.orange,
                      ),
                    ),
                  ),
                ],
              ),
            ],
            
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () => Navigator.pop(context),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: const Text('Kapat'),
              ),
            ),
            
            // Safe area padding
            SizedBox(height: MediaQuery.of(context).padding.bottom),
              ],
            ),
          ),
        ),
      ),
    );*/
  }

  Future<void> _toggleDayBlock(DateTime date, bool isCurrentlyBlocked) async {
    try {
      if (isCurrentlyBlocked) {
        await _authService.unblockDate(date);
        setState(() {
          _blockedDates.remove(_formatDate(date));
        });
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('${DateFormat('d MMMM yyyy', 'tr_TR').format(date)} açıldı'),
              backgroundColor: Colors.green,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      } else {
        await _authService.blockDate(date);
        setState(() {
          _blockedDates.add(_formatDate(date));
        });
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('${DateFormat('d MMMM yyyy', 'tr_TR').format(date)} kapatıldı'),
              backgroundColor: Colors.red,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Hata: ${e.toString()}'),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  String _formatDate(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  // Build calendar legend (compact)
  Widget _buildCalendarLegend() {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final colors = AppColors(isDark: isDark);
    
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      margin: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      decoration: BoxDecoration(
        color: colors.surfaceVariant,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.info_outline, size: 18, color: colors.primary),
              const SizedBox(width: AppSpacing.sm),
              Text(
                'Takvim Açıklaması',
                style: theme.textTheme.labelLarge?.copyWith(
                  color: colors.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.lg,
            runSpacing: AppSpacing.sm,
            children: [
              // Red border - Full day blocked
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 16,
                    height: 16,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.red, width: 2),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Text(
                    'Tüm gün kapalı',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: colors.textSecondary,
                    ),
                  ),
                ],
              ),
              
              // Orange dot - Partial hours blocked
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 6,
                    height: 6,
                    decoration: BoxDecoration(
                      color: Colors.orange,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Text(
                    'Bazı saatler kapalı',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: colors.textSecondary,
                    ),
                  ),
                ],
              ),
              
              // Strikethrough - Unavailable day
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 16,
                    height: 16,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: colors.textTertiary.withValues(alpha: 0.1),
                    ),
                    child: Center(
                      child: Text(
                        '—',
                        style: TextStyle(
                          color: colors.textTertiary,
                          fontSize: 10,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Text(
                    'Randevu kabul edilmeyen gün',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: colors.textSecondary,
                    ),
                  ),
                ],
              ),
              
              // Blue dots - Appointments
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 4,
                        height: 4,
                        decoration: BoxDecoration(
                          color: colors.primary,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 2),
                      Container(
                        width: 4,
                        height: 4,
                        decoration: BoxDecoration(
                          color: colors.primary,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Text(
                    'Randevular mevcut',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: colors.textSecondary,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Show time range selection dialog
  Future<void> _showTimeRangeDialog(DateTime selectedDate) async {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final colors = AppColors(isDark: isDark);
    
    // Get blocked time slots for this date
    final blockedTimeSlots = await _authService.getBlockedTimeSlotsForDate(selectedDate);
    
    TimeOfDay? startTime;
    TimeOfDay? endTime;
    
    await showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) {
          return AlertDialog(
            backgroundColor: colors.surface,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.schedule, color: colors.primary, size: 24),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Text(
                        'Saat Aralığı Seç',
                        style: theme.textTheme.headlineSmall?.copyWith(
                          color: colors.textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  DateFormat('d MMMM yyyy', 'tr_TR').format(selectedDate),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
              ],
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Kapatmak istediğiniz saat aralığını seçin',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                
                // Start time selector
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Başlangıç',
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: colors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          OutlinedButton.icon(
                            onPressed: () async {
                              final picked = await showTimePicker(
                                context: context,
                                initialTime: startTime ?? TimeOfDay.now(),
                              );
                              if (picked != null) {
                                setDialogState(() {
                                  startTime = picked;
                                });
                              }
                            },
                            icon: Icon(Icons.access_time, size: 18, color: colors.primary),
                            label: Text(
                              startTime != null
                                  ? '${startTime!.hour.toString().padLeft(2, '0')}:${startTime!.minute.toString().padLeft(2, '0')}'
                                  : 'Seç',
                            ),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: colors.textPrimary,
                              side: BorderSide(color: colors.border),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Bitiş',
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: colors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          OutlinedButton.icon(
                            onPressed: () async {
                              final picked = await showTimePicker(
                                context: context,
                                initialTime: endTime ?? TimeOfDay.now(),
                              );
                              if (picked != null) {
                                setDialogState(() {
                                  endTime = picked;
                                });
                              }
                            },
                            icon: Icon(Icons.access_time, size: 18, color: colors.primary),
                            label: Text(
                              endTime != null
                                  ? '${endTime!.hour.toString().padLeft(2, '0')}:${endTime!.minute.toString().padLeft(2, '0')}'
                                  : 'Seç',
                            ),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: colors.textPrimary,
                              side: BorderSide(color: colors.border),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                
                if (blockedTimeSlots.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.lg),
                  const Divider(),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    'Kapalı Saatler',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: colors.textPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.sm,
                    children: blockedTimeSlots.map((timeSlot) {
                      return Chip(
                        label: Text(timeSlot),
                        deleteIcon: Icon(Icons.close, size: 16, color: colors.error),
                        onDeleted: () async {
                          final parts = timeSlot.split(':');
                          final dateTime = DateTime(
                            selectedDate.year,
                            selectedDate.month,
                            selectedDate.day,
                            int.parse(parts[0]),
                            int.parse(parts[1]),
                          );
                          await _authService.unblockTimeSlot(dateTime);
                          setDialogState(() {
                            blockedTimeSlots.remove(timeSlot);
                          });
                          setState(() {});
                        },
                        backgroundColor: colors.error.withValues(alpha: 0.1),
                        labelStyle: TextStyle(color: colors.error),
                      );
                    }).toList(),
                  ),
                ],
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text('İptal', style: TextStyle(color: colors.textSecondary)),
              ),
              FilledButton(
                onPressed: startTime != null && endTime != null
                    ? () async {
                        // Block all time slots in the range
                        final start = startTime!;
                        final end = endTime!;
                        
                        // Convert to minutes for easier comparison
                        final startMinutes = start.hour * 60 + start.minute;
                        final endMinutes = end.hour * 60 + end.minute;
                        
                        if (startMinutes >= endMinutes) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: const Text('Bitiş saati başlangıç saatinden sonra olmalı'),
                              backgroundColor: colors.error,
                            ),
                          );
                          return;
                        }
                        
                        // Block every 30 minutes in the range
                        for (int minutes = startMinutes; minutes < endMinutes; minutes += 30) {
                          final hour = minutes ~/ 60;
                          final minute = minutes % 60;
                          final dateTime = DateTime(
                            selectedDate.year,
                            selectedDate.month,
                            selectedDate.day,
                            hour,
                            minute,
                          );
                          await _authService.blockTimeSlot(dateTime);
                        }
                        
                        await _loadData();
                        Navigator.pop(context);
                        
                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('${start.format(context)} - ${end.format(context)} arası kapatıldı'),
                              backgroundColor: colors.primary,
                            ),
                          );
                        }
                      }
                    : null,
                style: FilledButton.styleFrom(
                  backgroundColor: colors.primary,
                ),
                child: const Text('Kapat'),
              ),
            ],
          );
        },
      ),
    );
  }

  // Show day management dialog with time slots (deprecated - using inline now)
  Future<void> _showDayManagementDialog(DateTime selectedDate) async {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final colors = AppColors(isDark: isDark);
    final dateStr = _formatDate(selectedDate);
    final isBlocked = _blockedDates.contains(dateStr);
    
    // Get blocked time slots for this date
    final blockedTimeSlots = await _authService.getBlockedTimeSlotsForDate(selectedDate);
    
    // Generate time slots (every 30 minutes)
    final startHour = int.parse(_currentUser?.availableHours['start']?.split(':')[0] ?? '9');
    final endHour = int.parse(_currentUser?.availableHours['end']?.split(':')[0] ?? '18');
    final timeSlots = <String>[];
    
    for (int hour = startHour; hour < endHour; hour++) {
      timeSlots.add('${hour.toString().padLeft(2, '0')}:00');
      timeSlots.add('${hour.toString().padLeft(2, '0')}:30');
    }
    
    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) {
          return AlertDialog(
            backgroundColor: colors.surface,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  DateFormat('d MMMM yyyy', 'tr_TR').format(selectedDate),
                  style: theme.textTheme.headlineSmall?.copyWith(color: colors.textPrimary),
                ),
                const SizedBox(height: AppSpacing.sm),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () async {
                          if (isBlocked) {
                            await _authService.unblockDate(selectedDate);
                            setState(() {
                              _blockedDates.remove(dateStr);
                            });
                          } else {
                            await _authService.blockDate(selectedDate);
                            setState(() {
                              _blockedDates.add(dateStr);
                            });
                          }
                          Navigator.pop(context);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(isBlocked ? 'Gün açıldı' : 'Tüm gün kapatıldı'),
                              backgroundColor: colors.primary,
                            ),
                          );
                        },
                        icon: Icon(isBlocked ? Icons.lock_open : Icons.lock, size: 18),
                        label: Text(isBlocked ? 'Tüm Günü Aç' : 'Tüm Günü Kapat'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: isBlocked ? colors.success : colors.error,
                          side: BorderSide(color: isBlocked ? colors.success : colors.error),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            content: SizedBox(
              width: double.maxFinite,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Saatleri Yönet',
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: colors.textPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Flexible(
                    child: SingleChildScrollView(
                      child: Wrap(
                        spacing: AppSpacing.sm,
                        runSpacing: AppSpacing.sm,
                        children: timeSlots.map((timeSlot) {
                          final isTimeBlocked = blockedTimeSlots.contains(timeSlot);
                          return FilterChip(
                            label: Text(timeSlot),
                            selected: isTimeBlocked,
                            onSelected: (selected) async {
                              final dateTime = DateTime(
                                selectedDate.year,
                                selectedDate.month,
                                selectedDate.day,
                                int.parse(timeSlot.split(':')[0]),
                                int.parse(timeSlot.split(':')[1]),
                              );
                              
                              if (selected) {
                                await _authService.blockTimeSlot(dateTime);
                                blockedTimeSlots.add(timeSlot);
                              } else {
                                await _authService.unblockTimeSlot(dateTime);
                                blockedTimeSlots.remove(timeSlot);
                              }
                              
                              setDialogState(() {});
                              setState(() {});
                            },
                            selectedColor: colors.error.withValues(alpha: 0.2),
                            checkmarkColor: colors.error,
                            labelStyle: TextStyle(
                              color: isTimeBlocked ? colors.error : colors.textPrimary,
                              fontWeight: isTimeBlocked ? FontWeight.w600 : FontWeight.normal,
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text('Kapat', style: TextStyle(color: colors.primary)),
              ),
            ],
          );
        },
      ),
    );
  }

}
