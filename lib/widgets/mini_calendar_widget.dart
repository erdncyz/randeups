import 'package:flutter/material.dart';
import '../models/appointment_model.dart';
import '../design_system/tokens/app_colors.dart';
import '../design_system/tokens/app_typography.dart';
import '../design_system/tokens/app_spacing.dart';

class MiniCalendarWidget extends StatelessWidget {
  final DateTime selectedMonth;
  final DateTime? selectedDay;
  final Map<int, List<AppointmentModel>> appointmentsByDay;
  final Set<String> blockedDates;
  final Function(int) onMonthChange;
  final Function(int) onDayTap;
  final bool showBlockedDates;
  final List<int>? availableDays; // 1=Pazartesi, 7=Pazar
  final Map<String, List<String>>? blockedTimeSlots; // Kapalı saatler

  const MiniCalendarWidget({
    super.key,
    required this.selectedMonth,
    this.selectedDay,
    required this.appointmentsByDay,
    required this.blockedDates,
    required this.onMonthChange,
    required this.onDayTap,
    this.showBlockedDates = true,
    this.availableDays,
    this.blockedTimeSlots,
  });

  String _getMonthName(int month) {
    const months = [
      'Ocak', 'Şubat', 'Mart', 'Nisan', 'Mayıs', 'Haziran',
      'Temmuz', 'Ağustos', 'Eylül', 'Ekim', 'Kasım', 'Aralık'
    ];
    return months[month - 1];
  }

  String _formatDate(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final colors = AppColors(isDark: isDark);
    
    final now = DateTime.now();
    final firstDayOfMonth = DateTime(selectedMonth.year, selectedMonth.month, 1);
    final lastDayOfMonth = DateTime(selectedMonth.year, selectedMonth.month + 1, 0);
    final daysInMonth = lastDayOfMonth.day;
    final firstWeekday = firstDayOfMonth.weekday;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colors.border),
      ),
      child: Column(
        children: [
          // Month/Year Header with navigation
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                icon: Icon(Icons.chevron_left, color: colors.textPrimary),
                onPressed: () => onMonthChange(-1),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
              ),
              Text(
                '${_getMonthName(selectedMonth.month)} ${selectedMonth.year}',
                style: AppTypography.bodyLarge.copyWith(
                  color: colors.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              IconButton(
                icon: Icon(Icons.chevron_right, color: colors.textPrimary),
                onPressed: () => onMonthChange(1),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          
          // Weekday Headers
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: List.generate(7, (index) {
              final days = ['Pzt', 'Sal', 'Çar', 'Per', 'Cum', 'Cmt', 'Paz'];
              final isWeekend = index >= 5;
              return SizedBox(
                width: 36,
                child: Center(
                  child: Text(
                    days[index],
                    style: AppTypography.labelSmall.copyWith(
                      color: isWeekend ? colors.error : colors.textSecondary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: AppSpacing.sm),
          
          // Calendar Grid
          ...List.generate((daysInMonth + firstWeekday - 1) ~/ 7 + 1, (weekIndex) {
            return Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.xs),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: List.generate(7, (dayIndex) {
                  final dayNumber = weekIndex * 7 + dayIndex - firstWeekday + 2;
                  final isValidDay = dayNumber > 0 && dayNumber <= daysInMonth;
                  final date = DateTime(selectedMonth.year, selectedMonth.month, dayNumber);
                  final dateStr = _formatDate(date);
                  final isToday = isValidDay && 
                      dayNumber == now.day && 
                      selectedMonth.month == now.month && 
                      selectedMonth.year == now.year;
                  final isSelected = selectedDay != null &&
                      isValidDay &&
                      dayNumber == selectedDay!.day &&
                      selectedMonth.month == selectedDay!.month &&
                      selectedMonth.year == selectedDay!.year;
                  final hasAppointments = isValidDay && appointmentsByDay.containsKey(dayNumber);
                  final isBlocked = showBlockedDates && isValidDay && blockedDates.contains(dateStr);
                  final isWeekend = dayIndex >= 5;
                  final appointmentCount = hasAppointments ? appointmentsByDay[dayNumber]!.length : 0;
                  
                  // Check if day is available (1=Monday, 7=Sunday)
                  final dayOfWeek = date.weekday; // 1=Monday, 7=Sunday
                  final isAvailableDay = availableDays == null || availableDays!.contains(dayOfWeek);
                  final isUnavailable = !isAvailableDay && isValidDay;
                  
                  // Check if date is in the past
                  final isPastDate = isValidDay && date.isBefore(DateTime(now.year, now.month, now.day));

                  return SizedBox(
                    width: 36,
                    height: 36,
                    child: isValidDay
                        ? GestureDetector(
                            onTap: isPastDate ? null : () => onDayTap(dayNumber),
                            child: Stack(
                              children: [
                                Container(
                                  decoration: BoxDecoration(
                                    color: isPastDate
                                        ? colors.textTertiary.withValues(alpha: 0.05)
                                        : isBlocked
                                            ? Colors.red.withValues(alpha: 0.2)
                                            : isUnavailable
                                                ? colors.textTertiary.withValues(alpha: 0.1)
                                                : isSelected
                                                    ? colors.primary.withValues(alpha: 0.3)
                                                    : isToday 
                                                        ? colors.primary 
                                                        : hasAppointments
                                                            ? colors.primary.withValues(alpha: 0.15)
                                                            : isWeekend
                                                            ? colors.error.withValues(alpha: 0.05)
                                                            : Colors.transparent,
                                    shape: BoxShape.circle,
                                    border: isPastDate
                                        ? null
                                        : isBlocked
                                            ? Border.all(color: Colors.red, width: 2)
                                            : isUnavailable
                                                ? Border.all(
                                                    color: colors.textTertiary.withValues(alpha: 0.3),
                                                    width: 1,
                                                    style: BorderStyle.solid,
                                                  )
                                                : isSelected
                                                    ? Border.all(color: colors.primary, width: 2)
                                                    : hasAppointments && !isToday
                                                        ? Border.all(
                                                            color: colors.primary.withValues(alpha: 0.5), 
                                                        width: 2,
                                                      )
                                                    : isWeekend && !hasAppointments
                                                        ? Border.all(
                                                            color: colors.error.withValues(alpha: 0.2),
                                                            width: 1,
                                                          )
                                                        : null,
                                  ),
                                  child: Center(
                                    child: Stack(
                                      children: [
                                        Center(
                                          child: Text(
                                            '$dayNumber',
                                            style: AppTypography.bodySmall.copyWith(
                                              color: isPastDate
                                                  ? colors.textTertiary.withValues(alpha: 0.3)
                                                  : isBlocked
                                                      ? Colors.red.shade700
                                                      : isUnavailable
                                                          ? colors.textTertiary.withValues(alpha: 0.5)
                                                          : isToday 
                                                              ? Colors.white 
                                                              : isWeekend
                                                                  ? colors.error
                                                                  : colors.textPrimary,
                                              fontWeight: isToday || hasAppointments || isBlocked 
                                                  ? FontWeight.w600 
                                                  : FontWeight.normal,
                                              decoration: (isUnavailable || isPastDate) ? TextDecoration.lineThrough : null,
                                            ),
                                          ),
                                        ),
                                        if (isBlocked)
                                          Center(
                                            child: Icon(
                                              Icons.block,
                                              color: Colors.red.withValues(alpha: 0.3),
                                              size: 24,
                                            ),
                                          ),
                                        // Kapalı saatler göstergesi
                                        if (!isBlocked && blockedTimeSlots != null && blockedTimeSlots!.containsKey(dateStr) && blockedTimeSlots![dateStr]!.isNotEmpty)
                                          Positioned(
                                            top: 2,
                                            right: 2,
                                            child: Container(
                                              width: 6,
                                              height: 6,
                                              decoration: BoxDecoration(
                                                color: Colors.orange,
                                                shape: BoxShape.circle,
                                              ),
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
                                ),
                                if (hasAppointments && appointmentCount > 0)
                                  Positioned(
                                    bottom: 2,
                                    left: 0,
                                    right: 0,
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: List.generate(
                                        appointmentCount > 3 ? 3 : appointmentCount,
                                        (index) => Container(
                                          width: 4,
                                          height: 4,
                                          margin: const EdgeInsets.symmetric(horizontal: 1),
                                          decoration: BoxDecoration(
                                            color: isToday ? Colors.white : colors.primary,
                                            shape: BoxShape.circle,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          )
                        : const SizedBox(),
                  );
                }),
              ),
            );
          }),
        ],
      ),
    );
  }
}
