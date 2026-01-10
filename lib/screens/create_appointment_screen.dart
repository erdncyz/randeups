import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'dart:convert';
import '../models/user_model.dart';
import '../models/appointment_model.dart';
import '../services/auth_service.dart';
import '../services/appointment_service.dart';
import '../providers/theme_provider.dart';
import '../design_system/patterns/screen_wrapper.dart';
import '../design_system/components/inputs/text_field_widget.dart';
import '../design_system/components/buttons/primary_button.dart';
import '../design_system/components/navigation/app_bar_widget.dart';
import '../design_system/tokens/app_spacing.dart';

class CreateAppointmentScreen extends StatefulWidget {
  final String? receiverId;
  const CreateAppointmentScreen({super.key, this.receiverId});

  @override
  State<CreateAppointmentScreen> createState() =>
      _CreateAppointmentScreenState();
}

class _CreateAppointmentScreenState extends State<CreateAppointmentScreen> {
  final AuthService _authService = AuthService();
  final AppointmentService _appointmentService = AppointmentService();
  final _formKey = GlobalKey<FormState>();

  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _locationController = TextEditingController();
  final _messageController = TextEditingController();

  List<UserModel> _users = [];
  UserModel? _selectedUser;
  DateTime _selectedDate = DateTime.now();
  TimeOfDay _selectedTime = TimeOfDay.now();
  TimeOfDay _selectedEndTime = TimeOfDay.now().replacing(hour: TimeOfDay.now().hour + 1);
  bool _isLoading = true;
  bool _isCreating = false;
  bool _isReminderSet = false;
  DateTime? _reminderTime;

  @override
  void initState() {
    super.initState();
    final now = TimeOfDay.now();
    _selectedTime = TimeOfDay(hour: now.hour + 1, minute: 0); // Default next hour start
    _selectedEndTime = TimeOfDay(hour: now.hour + 2, minute: 0); // Default 1 hour duration
    _loadUsers();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _locationController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _loadUsers() async {
    try {
      final users = await _authService.getFollowingUsers();
      setState(() {
        _users = users;
        _isLoading = false;
      });

      if (widget.receiverId != null && users.isNotEmpty) {
        try {
          _selectedUser = users.firstWhere(
            (user) => user.id == widget.receiverId,
          );
          _fetchBusySlots();
        } catch (e) {
          // If receiverId not found in following users, don't set selected user
          _selectedUser = null;
        }
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
      _fetchBusySlots();
    }
  }

  Future<void> _selectTime() async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
    );
    if (picked != null && picked != _selectedTime) {
      setState(() {
        _selectedTime = picked;
        // Auto-adjust end time to be 1 hour later if it becomes invalid
        if ((_selectedEndTime.hour * 60 + _selectedEndTime.minute) <= (picked.hour * 60 + picked.minute)) {
           _selectedEndTime = TimeOfDay(hour: picked.hour + 1, minute: picked.minute);
        }
      });
    }
  }

  Future<void> _selectEndTime() async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: _selectedEndTime,
    );
    if (picked != null && picked != _selectedEndTime) {
      if ((picked.hour * 60 + picked.minute) <= (_selectedTime.hour * 60 + _selectedTime.minute)) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Bitiş saati başlangıç saatinden sonra olmalıdır.'),
              behavior: SnackBarBehavior.floating,
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
          );
          return;
      }
      setState(() {
        _selectedEndTime = picked;
      });
    }
  }


  Future<void> _selectReminderTime() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate:
          _reminderTime ?? _selectedDate.subtract(const Duration(hours: 1)),
      firstDate: DateTime.now(),
      lastDate: _selectedDate,
    );
    if (picked != null) {
      final TimeOfDay? timePicked = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.fromDateTime(
            _reminderTime ?? _selectedDate.subtract(const Duration(hours: 1))),
      );
      if (timePicked != null) {
        setState(() {
          _reminderTime = DateTime(
            picked.year,
            picked.month,
            picked.day,
            timePicked.hour,
            timePicked.minute,
          );
        });
      }
    }
  }

  Future<void> _createAppointment() async {
    print('Creating appointment, validating form...'); // Debug
    final isValid = _formKey.currentState!.validate();
    print('Form valid: $isValid'); // Debug
    if (!isValid) {
      // Force rebuild to show errors
      setState(() {});
      return;
    }
    if (_selectedUser == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Lütfen bir kullanıcı seçin'),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
      return;
    }

    // Validate time range
    final startTotalMinutes = _selectedTime.hour * 60 + _selectedTime.minute;
    final endTotalMinutes = _selectedEndTime.hour * 60 + _selectedEndTime.minute;
    
    if (endTotalMinutes <= startTotalMinutes) {
       ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Bitiş saati başlangıç saatinden sonra olmalıdır'),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
      return;
    }

    setState(() {
      _isCreating = true;
    });

    try {
      final dateTime = DateTime(
        _selectedDate.year,
        _selectedDate.month,
        _selectedDate.day,
        _selectedTime.hour,
        _selectedTime.minute,
      );
      
      final durationInMinutes = endTotalMinutes - startTotalMinutes;

      // Check if appointment is in the past
      if (dateTime.isBefore(DateTime.now())) {
        if (mounted) {
          setState(() {
            _isCreating = false;
          });
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Geçmiş bir tarihe randevu oluşturamazsınız'),
              backgroundColor: Theme.of(context).colorScheme.error,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          );
        }
        return;
      }

      // Check if selected day is in receiver's available days
      final selectedWeekday = dateTime.weekday; // 1=Monday, 7=Sunday
      if (!_selectedUser!.availableDays.contains(selectedWeekday)) {
        if (mounted) {
          setState(() {
            _isCreating = false;
          });
          final dayNames = [
            'Pazartesi',
            'Salı',
            'Çarşamba',
            'Perşembe',
            'Cuma',
            'Cumartesi',
            'Pazar'
          ];
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                  '${_selectedUser!.displayName} ${dayNames[selectedWeekday - 1]} günü müsait değil'),
              backgroundColor: Theme.of(context).colorScheme.error,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          );
        }
        return;
      }

      // Check if selected time is within receiver's available hours
      // Convert everything to minutes for comparison
      final availableStart = _selectedUser!.availableHours['start'] as String;
      final availableEnd = _selectedUser!.availableHours['end'] as String;

      final startParts = availableStart.split(':');
      final availableStartMinutes =
          int.parse(startParts[0]) * 60 + int.parse(startParts[1]);

      final endParts = availableEnd.split(':');
      final availableEndMinutes = int.parse(endParts[0]) * 60 + int.parse(endParts[1]);

      // Check if the appointment interval is within available hours
      // startTotalMinutes must be >= availableStartMinutes
      // endTotalMinutes must be <= availableEndMinutes
      if (startTotalMinutes < availableStartMinutes ||
          endTotalMinutes > availableEndMinutes) {
        if (mounted) {
          setState(() {
            _isCreating = false;
          });
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                  '${_selectedUser!.displayName} sadece $availableStart - $availableEnd saatleri arasında müsait'),
              backgroundColor: Theme.of(context).colorScheme.error,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          );
        }
        return;
      }

      // Check for conflicts
      try {
        final allAppointments = await _appointmentService.getAllAppointments();
        final userAppointments = allAppointments.where((appointment) {
          final isUserInvolved = appointment.senderId == _selectedUser!.id ||
              appointment.receiverId == _selectedUser!.id;
          final isActiveStatus =
              appointment.status == AppointmentStatus.pending ||
                  appointment.status == AppointmentStatus.accepted;
          return isUserInvolved && isActiveStatus;
        }).toList();

        final newStart = dateTime;
        final newEnd = newStart.add(Duration(minutes: durationInMinutes));

        for (var appointment in userAppointments) {
          // Assume 60 minutes if duration is missing (legacy)
          final duration = appointment.durationMinutes ?? 60;
          final apptStart = appointment.dateTime;
          final apptEnd = apptStart.add(Duration(minutes: duration));
          
          // Check for overlap
          if (newStart.isBefore(apptEnd) && newEnd.isAfter(apptStart)) {
             if (mounted) {
              setState(() {
                _isCreating = false;
              });
              _showConflictDialog(appointment);
            }
            return;
          }
        }
      } catch (e) {
        // Continue if conflict check fails
      }

      await _appointmentService.createAppointment(
        receiverId: _selectedUser!.id,
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
        dateTime: dateTime,
        location: _locationController.text.trim(),
        message: _messageController.text.trim().isEmpty
            ? null
            : _messageController.text.trim(),
        isReminderSet: _isReminderSet,
        reminderTime: _reminderTime,
        durationMinutes: durationInMinutes,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Randevu başarıyla oluşturuldu!'),
            backgroundColor: Theme.of(context).colorScheme.tertiary,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
        );
        Navigator.pop(context, true);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Hata: ${e.toString()}'),
            backgroundColor: Theme.of(context).colorScheme.error,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isCreating = false;
        });
      }
    }
  }

  void _showConflictDialog(AppointmentModel conflictingAppointment) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: theme.colorScheme.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: theme.colorScheme.secondary.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                Icons.event_busy,
                color: theme.colorScheme.secondary,
                size: 24,
              ),
            ),
            const SizedBox(width: AppSpacing.lg),
            Expanded(
              child: Text(
                'Zaman Çakışması',
                style: textTheme.headlineMedium,
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Bu kullanıcının seçtiğiniz saatte zaten bir randevusu var.',
              style: textTheme.bodyLarge,
            ),
            const SizedBox(height: AppSpacing.lg),
            Container(
              padding: const EdgeInsets.all(AppSpacing.lg),
              decoration: BoxDecoration(
                color: theme.colorScheme.secondary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: theme.colorScheme.secondary.withValues(alpha: 0.3),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.event,
                        color: theme.colorScheme.secondary,
                        size: 20,
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Text(
                          conflictingAppointment.title,
                          style: textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Row(
                    children: [
                      Icon(
                        Icons.access_time,
                        color: theme.colorScheme.secondary,
                        size: 18,
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Text(
                        '${conflictingAppointment.dateTime.hour}:${conflictingAppointment.dateTime.minute.toString().padLeft(2, '0')}',
                        style: textTheme.bodySmall,
                      ),
                      const SizedBox(width: AppSpacing.lg),
                      Icon(
                        Icons.calendar_today,
                        color: theme.colorScheme.secondary,
                        size: 18,
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Text(
                        '${conflictingAppointment.dateTime.day}/${conflictingAppointment.dateTime.month}/${conflictingAppointment.dateTime.year}',
                        style: textTheme.bodySmall,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              'Lütfen farklı bir tarih veya saat seçin.',
              style: textTheme.bodySmall?.copyWith(
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
        ),
        actions: [
          PrimaryButton(
            text: 'Anladım',
            onPressed: () => Navigator.pop(context),
            width: double.infinity,
          ),
        ],
      ),
    );
  }

  List<DateTime> _busySlots = [];
  bool _isLoadingSlots = false;

  Future<void> _fetchBusySlots() async {
    if (_selectedUser == null) return;

    setState(() {
      _isLoadingSlots = true;
      _busySlots = [];
    });

    try {
      final allAppointments = await _appointmentService.getAllAppointments();
      final userAppointments = allAppointments.where((appointment) {
        final isUserInvolved = appointment.senderId == _selectedUser!.id ||
            appointment.receiverId == _selectedUser!.id;
        final isActiveStatus =
            appointment.status == AppointmentStatus.pending ||
                appointment.status == AppointmentStatus.accepted;
        
        // Check if same day
        final isSameDay = 
            appointment.dateTime.year == _selectedDate.year &&
            appointment.dateTime.month == _selectedDate.month &&
            appointment.dateTime.day == _selectedDate.day;

        return isUserInvolved && isActiveStatus && isSameDay;
      }).toList();

      setState(() {
        _busySlots = userAppointments.map((e) => e.dateTime).toList();
        _busySlots.sort(); // Sort by time
        _isLoadingSlots = false;
      });
    } catch (e) {
      print('Error fetching slots: $e');
      setState(() {
        _isLoadingSlots = false;
      });
    }
  }

  Widget _buildAvailabilityInfo(TextTheme textTheme) {
    if (_selectedUser == null) return const SizedBox.shrink();

    final availableDays = _selectedUser!.availableDays;
    final availableHours = _selectedUser!.availableHours;
    final start = availableHours['start'] ?? '09:00';
    final end = availableHours['end'] ?? '18:00';
    
    final dayNames = [
      '', 'Pazartesi', 'Salı', 'Çarşamba', 'Perşembe', 'Cuma', 'Cumartesi', 'Pazar'
    ];
    final selectedDayName = dayNames[_selectedDate.weekday];
    final isDayAvailable = availableDays.contains(_selectedDate.weekday);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // General Availability
        Text(
          '📅 Çalışma Günleri: ${availableDays.map((d) => dayNames[d].substring(0, 3)).join(', ')}',
          style: textTheme.bodySmall,
        ),
        Text(
          '⏰ Saatler: $start - $end',
          style: textTheme.bodySmall,
        ),
        const SizedBox(height: 8),
        Divider(height: 16, color: Theme.of(context).dividerColor.withValues(alpha: 0.1)),
        
        // Specific Day Status
        Row(
          children: [
            Text(
              '$selectedDayName Günü:',
              style: textTheme.bodySmall?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: isDayAvailable 
                    ? Colors.green.withValues(alpha: 0.1) 
                    : Colors.red.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                isDayAvailable ? 'Müsait' : 'Çalışmıyor',
                style: textTheme.bodySmall?.copyWith(
                  color: isDayAvailable ? Colors.green : Colors.red,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        
        if (isDayAvailable) ...[
          const SizedBox(height: 8),
          Text(
            'Dolu Saatler:',
            style: textTheme.bodySmall?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          _isLoadingSlots 
              ? const SizedBox(
                  height: 20, 
                  width: 20, 
                  child: CircularProgressIndicator(strokeWidth: 2)
                )
              : _busySlots.isEmpty 
                  ? Text(
                      'Bu gün henüz randevusu yok.',
                      style: textTheme.bodySmall?.copyWith(color: Colors.grey),
                    )
                  : Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      children: _busySlots.map((date) {
                        return Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.red.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: Colors.red.withValues(alpha: 0.2)),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.access_time, size: 12, color: Colors.red),
                              const SizedBox(width: 4),
                              Text(
                                '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}',
                                style: textTheme.bodySmall?.copyWith(
                                  color: Colors.red,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
        ]
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;

    return Scaffold(
      appBar: AppBarWidget(
        title: 'Randevu Oluştur',
        showBackButton: true,
        actions: [
          IconButton(
            onPressed: _isCreating ? null : _createAppointment,
            icon: _isCreating
                ? SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        theme.colorScheme.primary,
                      ),
                    ),
                  )
                : Icon(
                    Icons.check_rounded,
                    color: theme.colorScheme.primary,
                  ),
          ),
        ],
      ),
      body: ScreenWrapper(
        isLoading: _isLoading,
        loadingMessage: 'Yükleniyor...',
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // User Selection
              if (widget.receiverId == null) ...[
                Text(
                  'Kullanıcı Seç',
                  style: textTheme.headlineSmall,
                ),
                const SizedBox(height: AppSpacing.md),
                SizedBox(
                  height: 110,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: _users.length,
                    itemBuilder: (context, index) {
                      final user = _users[index];
                      final isSelected = _selectedUser?.id == user.id;

                      return GestureDetector(
                        onTap: () {
                          setState(() {
                            _selectedUser = user;
                          });
                          _fetchBusySlots();
                        },
                        child: Container(
                          width: 90,
                          margin: const EdgeInsets.only(right: AppSpacing.md),
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.sm,
                            vertical: AppSpacing.md,
                          ),
                          decoration: BoxDecoration(
                            gradient: isSelected
                                ? LinearGradient(
                                    colors: [
                                      theme.colorScheme.primary
                                          .withValues(alpha: 0.2),
                                      theme.colorScheme.primary
                                          .withValues(alpha: 0.1),
                                    ],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  )
                                : null,
                            color: isSelected
                                ? null
                                : theme.colorScheme.surfaceContainerHighest,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: isSelected
                                  ? theme.colorScheme.primary
                                  : theme.colorScheme.outline
                                      .withValues(alpha: 0.2),
                              width: isSelected ? 2 : 1,
                            ),
                            boxShadow: isSelected
                                ? [
                                    BoxShadow(
                                      color: theme.colorScheme.primary
                                          .withValues(alpha: 0.3),
                                      blurRadius: 8,
                                      offset: const Offset(0, 2),
                                    ),
                                  ]
                                : null,
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                width: 48,
                                height: 48,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  gradient: LinearGradient(
                                    colors: [
                                      theme.colorScheme.primary,
                                      theme.colorScheme.primary
                                          .withValues(alpha: 0.8),
                                    ],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: theme.colorScheme.primary
                                          .withValues(alpha: 0.3),
                                      blurRadius: 8,
                                      offset: const Offset(0, 2),
                                    ),
                                  ],
                                ),
                                child: ClipOval(
                                  child: user.photoURL != null &&
                                          user.photoURL!.isNotEmpty
                                      ? (user.photoURL!
                                              .startsWith('data:image')
                                          ? Image.memory(
                                              base64Decode(user.photoURL!
                                                  .split(',')
                                                  .last),
                                              fit: BoxFit.cover,
                                              errorBuilder: (context, error,
                                                      stackTrace) =>
                                                  Icon(
                                                Icons.person,
                                                size: 24,
                                                color:
                                                    theme.colorScheme.onPrimary,
                                              ),
                                            )
                                          : CachedNetworkImage(
                                              imageUrl: user.photoURL!,
                                              fit: BoxFit.cover,
                                              placeholder: (context, url) =>
                                                  Icon(
                                                Icons.person,
                                                size: 24,
                                                color:
                                                    theme.colorScheme.onPrimary,
                                              ),
                                              errorWidget:
                                                  (context, url, error) => Icon(
                                                Icons.person,
                                                size: 24,
                                                color:
                                                    theme.colorScheme.onPrimary,
                                              ),
                                            ))
                                      : Icon(
                                          Icons.person,
                                          size: 24,
                                          color: theme.colorScheme.onPrimary,
                                        ),
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                user.displayName,
                                style: textTheme.bodySmall?.copyWith(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 12,
                                ),
                                textAlign: TextAlign.center,
                                overflow: TextOverflow.ellipsis,
                                maxLines: 1,
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: AppSpacing.xxl),
              ],

              // Title Field
              TextFieldWidget(
                label: 'Başlık *',
                hint: 'Randevu başlığı',
                controller: _titleController,
                prefixIcon: Icon(
                  Icons.title,
                  color: theme.colorScheme.primary,
                  size: 20,
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Başlık zorunludur';
                  }
                  if (value.trim().length < 3) {
                    return 'Başlık en az 3 karakter olmalıdır';
                  }
                  return null;
                },
              ),

              const SizedBox(height: AppSpacing.lg),

              // Description Field
              TextFieldWidget(
                label: 'Açıklama *',
                hint: 'Randevu açıklaması',
                controller: _descriptionController,
                maxLines: 3,
                prefixIcon: Icon(
                  Icons.description,
                  color: theme.colorScheme.primary,
                  size: 20,
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Açıklama zorunludur';
                  }
                  if (value.trim().length < 10) {
                    return 'Açıklama en az 10 karakter olmalıdır';
                  }
                  return null;
                },
              ),

              const SizedBox(height: AppSpacing.lg),

              // Date and Time Selection
              // Date Selection
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Tarih',
                    style: textTheme.labelLarge,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  GestureDetector(
                    onTap: _selectDate,
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.md,
                        vertical: AppSpacing.lg,
                      ),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.surface,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: theme.colorScheme.outline
                              .withValues(alpha: 0.2),
                          width: 1.5,
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.calendar_today,
                            color: theme.colorScheme.primary,
                            size: 20,
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Text(
                            '${_selectedDate.day}/${_selectedDate.month}/${_selectedDate.year}',
                            style: textTheme.bodyLarge,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: AppSpacing.md),

              // Time Selection (Start & End)
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Başlangıç',
                          style: textTheme.labelLarge,
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        GestureDetector(
                          onTap: _selectTime,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.md,
                              vertical: AppSpacing.lg,
                            ),
                            decoration: BoxDecoration(
                              color: theme.colorScheme.surface,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: theme.colorScheme.outline
                                    .withValues(alpha: 0.2),
                                width: 1.5,
                              ),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.access_time,
                                  color: theme.colorScheme.primary,
                                  size: 20,
                                ),
                                const SizedBox(width: AppSpacing.sm),
                                Text(
                                  _selectedTime.format(context),
                                  style: textTheme.bodyLarge,
                                ),
                              ],
                            ),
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
                          style: textTheme.labelLarge,
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        GestureDetector(
                          onTap: _selectEndTime,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.md,
                              vertical: AppSpacing.lg,
                            ),
                            decoration: BoxDecoration(
                              color: theme.colorScheme.surface,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: theme.colorScheme.outline
                                    .withValues(alpha: 0.2),
                                width: 1.5,
                              ),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.update,
                                  color: theme.colorScheme.primary,
                                  size: 20,
                                ),
                                const SizedBox(width: AppSpacing.sm),
                                Text(
                                  _selectedEndTime.format(context),
                                  style: textTheme.bodyLarge,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              if (_selectedUser != null) ...[
                const SizedBox(height: AppSpacing.md),
                Container(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surfaceContainerHighest.withOpacity(0.5),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: theme.colorScheme.outline.withOpacity(0.1),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.info_outline,
                            size: 16,
                            color: theme.colorScheme.primary,
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Text(
                            '${_selectedUser!.displayName} Müsaitlik Durumu',
                            style: textTheme.labelLarge?.copyWith(
                              color: theme.colorScheme.primary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      _buildAvailabilityInfo(textTheme),
                    ],
                  ),
                ),
              ],

              const SizedBox(height: AppSpacing.lg),

              // Location Field
              TextFieldWidget(
                label: 'Konum *',
                hint: 'Randevu konumu',
                controller: _locationController,
                prefixIcon: Icon(
                  Icons.location_on,
                  color: theme.colorScheme.primary,
                  size: 20,
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Konum zorunludur';
                  }
                  if (value.trim().length < 3) {
                    return 'Konum en az 3 karakter olmalıdır';
                  }
                  return null;
                },
              ),

              const SizedBox(height: AppSpacing.lg),

              // Message Field
              TextFieldWidget(
                label: 'Mesaj (Opsiyonel)',
                hint: 'Randevu öncesi mesajınız...',
                controller: _messageController,
                maxLines: 3,
                prefixIcon: Icon(
                  Icons.message,
                  color: theme.colorScheme.primary,
                  size: 20,
                ),
              ),

              const SizedBox(height: AppSpacing.lg),

              // Reminder Toggle
              Container(
                padding: const EdgeInsets.all(AppSpacing.lg),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: theme.colorScheme.outline.withValues(alpha: 0.2),
                  ),
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.notifications,
                          color: theme.colorScheme.primary,
                          size: 20,
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Text(
                            'Hatırlatıcı Ayarla',
                            style: textTheme.bodyLarge?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        Switch(
                          value: _isReminderSet,
                          onChanged: (value) {
                            setState(() {
                              _isReminderSet = value;
                              if (!value) {
                                _reminderTime = null;
                              }
                            });
                          },
                          activeColor: theme.colorScheme.primary,
                          activeTrackColor:
                              theme.colorScheme.primary.withValues(alpha: 0.3),
                          inactiveThumbColor: theme.colorScheme.outline,
                          inactiveTrackColor: theme.colorScheme.surfaceVariant,
                          trackOutlineColor:
                              WidgetStateProperty.resolveWith((states) {
                            if (states.contains(WidgetState.selected)) {
                              return theme.colorScheme.primary
                                  .withValues(alpha: 0.5);
                            }
                            return theme.colorScheme.outline
                                .withValues(alpha: 0.5);
                          }),
                        ),
                      ],
                    ),
                    if (_isReminderSet) ...[
                      const SizedBox(height: AppSpacing.md),
                      GestureDetector(
                        onTap: _selectReminderTime,
                        child: Container(
                          padding: const EdgeInsets.all(AppSpacing.md),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.surface,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: theme.colorScheme.outline
                                  .withValues(alpha: 0.2),
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.schedule,
                                color: theme.colorScheme.primary,
                                size: 18,
                              ),
                              const SizedBox(width: AppSpacing.sm),
                              Text(
                                _reminderTime != null
                                    ? 'Hatırlatıcı: ${_reminderTime!.day}/${_reminderTime!.month}/${_reminderTime!.year} ${_reminderTime!.hour}:${_reminderTime!.minute.toString().padLeft(2, '0')}'
                                    : 'Hatırlatıcı zamanı seçin',
                                style: textTheme.bodyMedium,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),

              const SizedBox(height: AppSpacing.huge),
            ],
          ),
        ),
      ),
    );
  }
}
