import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:table_calendar/table_calendar.dart';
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

  CalendarFormat _calendarFormat = CalendarFormat.month;
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;
  Map<DateTime, List<AppointmentModel>> _events = {};

  @override
  void initState() {
    super.initState();
    _selectedDay = _focusedDay;
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      final appointments = await _appointmentService.getAllAppointments();
      final users = await _authService.getAllUsers();

      setState(() {
        _appointments = appointments;
        _users = users;
        _isLoading = false;
      });

      _processEvents();
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _processEvents() {
    _events.clear();

    for (final appointment in _appointments) {
      // Only show accepted and completed appointments on calendar
      if (appointment.status == AppointmentStatus.accepted ||
          appointment.status == AppointmentStatus.completed) {
        final date = DateTime(
          appointment.dateTime.year,
          appointment.dateTime.month,
          appointment.dateTime.day,
        );

        if (_events[date] == null) {
          _events[date] = [];
        }
        _events[date]!.add(appointment);
      }
    }
  }

  List<AppointmentModel> _getEventsForDay(DateTime day) {
    final normalizedDay = DateTime(day.year, day.month, day.day);
    return _events[normalizedDay] ?? [];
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
            // Calendar
            Container(
              margin: const EdgeInsets.all(AppSpacing.xxl),
              decoration: BoxDecoration(
                color: theme.colorScheme.surface,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: theme.colorScheme.outline.withValues(alpha: 0.2),
                ),
              ),
              child: TableCalendar<AppointmentModel>(
                locale: 'tr_TR',
                firstDay: DateTime.utc(2020, 1, 1),
                lastDay: DateTime.utc(2030, 12, 31),
                focusedDay: _focusedDay,
                calendarFormat: _calendarFormat,
                selectedDayPredicate: (day) {
                  return isSameDay(_selectedDay, day);
                },
                onDaySelected: (selectedDay, focusedDay) {
                  setState(() {
                    _selectedDay = selectedDay;
                    _focusedDay = focusedDay;
                  });
                },
                onFormatChanged: (format) {
                  setState(() {
                    _calendarFormat = format;
                  });
                },
                onPageChanged: (focusedDay) {
                  _focusedDay = focusedDay;
                },
                eventLoader: _getEventsForDay,
                calendarStyle: CalendarStyle(
                  outsideDaysVisible: false,
                  weekendTextStyle: textTheme.bodyMedium ?? const TextStyle(),
                  holidayTextStyle: textTheme.bodyMedium ?? const TextStyle(),
                  defaultTextStyle: textTheme.bodyMedium ?? const TextStyle(),
                  selectedTextStyle: (textTheme.bodyMedium ?? const TextStyle()).copyWith(
                    color: theme.colorScheme.onPrimary,
                    fontWeight: FontWeight.bold,
                  ),
                  todayTextStyle: (textTheme.bodyMedium ?? const TextStyle()).copyWith(
                    color: theme.colorScheme.onPrimary,
                    fontWeight: FontWeight.bold,
                  ),
                  selectedDecoration: BoxDecoration(
                    color: theme.colorScheme.primary,
                    shape: BoxShape.circle,
                  ),
                  todayDecoration: BoxDecoration(
                    color: theme.colorScheme.primary.withValues(alpha: 0.5),
                    shape: BoxShape.circle,
                  ),
                  markerDecoration: BoxDecoration(
                    color: theme.colorScheme.primary,
                    shape: BoxShape.circle,
                  ),
                  markersMaxCount: 3,
                  markerSize: 6,
                  markerMargin: const EdgeInsets.symmetric(horizontal: 1),
                ),
                headerStyle: HeaderStyle(
                  formatButtonVisible: true,
                  titleCentered: true,
                  formatButtonShowsNext: false,
                  formatButtonDecoration: BoxDecoration(
                    color: theme.colorScheme.primary,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  formatButtonTextStyle: TextStyle(
                    color: theme.colorScheme.onPrimary,
                    fontSize: 12,
                  ),
                  titleTextStyle: textTheme.headlineSmall ?? const TextStyle(),
                  leftChevronIcon: Icon(
                    Icons.chevron_left,
                    color: theme.colorScheme.onSurface,
                  ),
                  rightChevronIcon: Icon(
                    Icons.chevron_right,
                    color: theme.colorScheme.onSurface,
                  ),
                ),
                daysOfWeekStyle: DaysOfWeekStyle(
                  weekdayStyle: (textTheme.labelMedium ?? const TextStyle()).copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                  weekendStyle: (textTheme.labelMedium ?? const TextStyle()).copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),

            // Selected Day Events
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xxl),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Selected Day Header
                    Row(
                      children: [
                        Icon(
                          Icons.event,
                          color: theme.colorScheme.primary,
                          size: 24,
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Text(
                          _selectedDay != null
                              ? '${_selectedDay!.day} ${_getMonthName(_selectedDay!.month)} ${_selectedDay!.year}'
                              : 'Bugün',
                          style: textTheme.headlineSmall,
                        ),
                        const Spacer(),
                        Text(
                          '${_getEventsForDay(_selectedDay ?? DateTime.now()).length} randevu',
                          style: textTheme.bodyMedium,
                        ),
                      ],
                    ),

                    const SizedBox(height: AppSpacing.lg),

                    // Events List
                    Expanded(
                      child: _getEventsForDay(_selectedDay ?? DateTime.now())
                              .isEmpty
                          ? const EmptyState(
                              icon: Icons.event_busy,
                              title: 'Bu tarihte randevu yok',
                              message:
                                  'Yeni randevu oluşturmak için + butonuna tıklayın',
                            )
                          : ListView.builder(
                              itemCount: _getEventsForDay(
                                      _selectedDay ?? DateTime.now())
                                  .length,
                              // Add cache extent for better scrolling performance
                              cacheExtent: 100,
                              itemBuilder: (context, index) {
                                final appointment = _getEventsForDay(
                                    _selectedDay ?? DateTime.now())[index];
                                return Padding(
                                  padding: const EdgeInsets.only(
                                      bottom: AppSpacing.md),
                                  child: AppointmentCard(
                                    appointment: appointment,
                                    compact: true,
                                  ),
                                );
                              },
                            ),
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
}
