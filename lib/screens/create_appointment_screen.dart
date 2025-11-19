import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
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
import '../design_system/tokens/app_colors.dart';
import '../design_system/tokens/app_typography.dart';
import '../widgets/mini_calendar_widget.dart';
import '../design_system/tokens/app_colors.dart';
import '../design_system/tokens/app_typography.dart';
import '../widgets/mini_calendar_widget.dart';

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
  final _searchController = TextEditingController();

  List<UserModel> _users = [];
  List<UserModel> _filteredUsers = [];
  UserModel? _selectedUser;
  String _searchQuery = '';
  DateTime _selectedDate = DateTime.now();
  DateTime _selectedMonth = DateTime.now();
  TimeOfDay _selectedTime = TimeOfDay.now();
  bool _isLoading = true;
  bool _isCreating = false;
  bool _isReminderSet = false;
  DateTime? _reminderTime;
  Map<int, List<AppointmentModel>> _selectedUserAppointmentsByDay = {};

  @override
  void initState() {
    super.initState();
    _loadUsers();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _locationController.dispose();
    _messageController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadUsers() async {
    try {
      final currentUser = await _authService.getCurrentUserProfile();
      final allUsers = await _authService.getAllUsers();
      
      // Sadece takip edilen kullanıcıları filtrele
      final followingUsers = allUsers.where((user) => 
        currentUser.following.contains(user.id)
      ).toList();
      
      setState(() {
        _users = followingUsers;
        _filteredUsers = followingUsers;
        _isLoading = false;
      });

      if (widget.receiverId != null && followingUsers.isNotEmpty) {
        try {
          _selectedUser = followingUsers.firstWhere(
            (user) => user.id == widget.receiverId,
          );
          _loadSelectedUserAppointments();
        } catch (e) {
          _selectedUser = followingUsers.first;
          _loadSelectedUserAppointments();
        }
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _loadSelectedUserAppointments() async {
    if (_selectedUser == null) return;
    
    try {
      final allAppointments = await _appointmentService.getAllAppointments();
      
      // Seçili kullanıcının randevularını filtrele (detay göstermeden sadece sayı için)
      final userAppointments = allAppointments.where((appointment) {
        final isUserInvolved = appointment.senderId == _selectedUser!.id ||
            appointment.receiverId == _selectedUser!.id;
        final isActiveStatus = appointment.status == AppointmentStatus.pending ||
            appointment.status == AppointmentStatus.accepted;
        final isSameMonth = appointment.dateTime.year == _selectedMonth.year &&
            appointment.dateTime.month == _selectedMonth.month;
        return isUserInvolved && isActiveStatus && isSameMonth;
      }).toList();

      // Günlere göre grupla
      final Map<int, List<AppointmentModel>> appointmentsByDay = {};
      for (var appointment in userAppointments) {
        final day = appointment.dateTime.day;
        if (!appointmentsByDay.containsKey(day)) {
          appointmentsByDay[day] = [];
        }
        appointmentsByDay[day]!.add(appointment);
      }

      setState(() {
        _selectedUserAppointmentsByDay = appointmentsByDay;
      });
    } catch (e) {
      print('Error loading user appointments: $e');
    }
  }

  void _changeMonth(int delta) {
    setState(() {
      _selectedMonth = DateTime(_selectedMonth.year, _selectedMonth.month + delta);
    });
    _loadSelectedUserAppointments();
  }

  void _onDayTap(int day) {
    // Tarihi seç ve takvimi güncelle
    setState(() {
      _selectedDate = DateTime(_selectedMonth.year, _selectedMonth.month, day);
    });
  }

  String _cleanPhotoUrl(String photoUrl) {
    try {
      final uri = Uri.parse(photoUrl);
      if (uri.host.contains('googleusercontent.com')) {
        String cleanUrl = photoUrl;
        if (cleanUrl.contains('=')) {
          cleanUrl = cleanUrl.substring(0, cleanUrl.indexOf('='));
        }
        return '$cleanUrl=s400-c';
      }
      return photoUrl;
    } catch (e) {
      return photoUrl;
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
    }
  }

  void _filterUsers(String query) {
    setState(() {
      _searchQuery = query;
      if (query.isEmpty) {
        _filteredUsers = _users;
      } else {
        _filteredUsers = _users.where((user) {
          return user.displayName.toLowerCase().contains(query.toLowerCase()) ||
              user.email.toLowerCase().contains(query.toLowerCase());
        }).toList();
      }
    });
  }

  Future<void> _selectTime() async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
    );
    if (picked != null && picked != _selectedTime) {
      setState(() {
        _selectedTime = picked;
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
    if (!_formKey.currentState!.validate()) return;
    if (_selectedUser == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Lütfen bir kullanıcı seçin'),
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

      // Check if date is in the past
      if (dateTime.isBefore(DateTime.now())) {
        if (mounted) {
          setState(() {
            _isCreating = false;
          });
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text('Geçmiş tarihe randevu oluşturamazsınız'),
              backgroundColor: Theme.of(context).colorScheme.error,
              behavior: SnackBarBehavior.floating,
              duration: const Duration(seconds: 3),
            ),
          );
        }
        return;
      }

      // Check if user can create appointment
      final canCreateResult = await _appointmentService.canCreateAppointment(
        receiverId: _selectedUser!.id,
        dateTime: dateTime,
      );

      if (!canCreateResult['canCreate']) {
        if (mounted) {
          setState(() {
            _isCreating = false;
          });
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(canCreateResult['reason'] ?? 'Randevu oluşturulamıyor'),
              backgroundColor: Theme.of(context).colorScheme.error,
              behavior: SnackBarBehavior.floating,
              duration: const Duration(seconds: 4),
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

        for (var appointment in userAppointments) {
          final diff =
              appointment.dateTime.difference(dateTime).inMinutes.abs();
          if (diff < 30) {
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
                // Search Field
                TextFieldWidget(
                  controller: _searchController,
                  hint: 'Kullanıcı ara...',
                  prefixIcon: Icon(Icons.search, color: theme.colorScheme.primary),
                  suffixIcon: _searchQuery.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear),
                          onPressed: () {
                            _searchController.clear();
                            _filterUsers('');
                          },
                        )
                      : null,
                  onChanged: _filterUsers,
                ),
                const SizedBox(height: AppSpacing.md),
                SizedBox(
                  height: 140,
                  child: _filteredUsers.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.person_search,
                                size: 48,
                                color: theme.colorScheme.onSurface.withValues(alpha: 0.3),
                              ),
                              const SizedBox(height: AppSpacing.sm),
                              Text(
                                'Kullanıcı bulunamadı',
                                style: textTheme.bodyMedium?.copyWith(
                                  color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                                ),
                              ),
                            ],
                          ),
                        )
                      : ListView.builder(
                          scrollDirection: Axis.horizontal,
                          padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
                          itemCount: _filteredUsers.length,
                          itemBuilder: (context, index) {
                            final user = _filteredUsers[index];
                            final isSelected = _selectedUser?.id == user.id;

                            return GestureDetector(
                              onTap: () {
                                setState(() {
                                  _selectedUser = user;
                                  _selectedMonth = DateTime.now();
                                });
                                _loadSelectedUserAppointments();
                              },
                              child: Container(
                                width: 110,
                                margin: const EdgeInsets.only(right: AppSpacing.md),
                                padding: const EdgeInsets.all(AppSpacing.md),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? theme.colorScheme.primary.withValues(alpha: 0.15)
                                      : theme.colorScheme.surfaceVariant,
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                    color: isSelected
                                        ? theme.colorScheme.primary
                                        : theme.colorScheme.outline.withValues(alpha: 0.2),
                                    width: isSelected ? 2.5 : 1.5,
                                  ),
                                  boxShadow: isSelected
                                      ? [
                                          BoxShadow(
                                            color: theme.colorScheme.primary.withValues(alpha: 0.3),
                                            blurRadius: 12,
                                            offset: const Offset(0, 4),
                                          ),
                                        ]
                                      : null,
                                ),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Stack(
                                      children: [
                                        Container(
                                          width: 60,
                                          height: 60,
                                          decoration: BoxDecoration(
                                            shape: BoxShape.circle,
                                            gradient: LinearGradient(
                                              colors: isSelected
                                                  ? [
                                                      theme.colorScheme.primary,
                                                      theme.colorScheme.secondary,
                                                    ]
                                                  : [
                                                      theme.colorScheme.primary.withValues(alpha: 0.7),
                                                      theme.colorScheme.primary.withValues(alpha: 0.5),
                                                    ],
                                              begin: Alignment.topLeft,
                                              end: Alignment.bottomRight,
                                            ),
                                            boxShadow: [
                                              BoxShadow(
                                                color: theme.colorScheme.primary.withValues(alpha: 0.3),
                                                blurRadius: 8,
                                                offset: const Offset(0, 2),
                                              ),
                                            ],
                                          ),
                                          child: Container(
                                            margin: const EdgeInsets.all(2.5),
                                            decoration: BoxDecoration(
                                              shape: BoxShape.circle,
                                              color: theme.colorScheme.surface,
                                            ),
                                            child: ClipOval(
                                              child: user.photoURL != null &&
                                                      user.photoURL!.isNotEmpty
                                                  ? CachedNetworkImage(
                                                      imageUrl: _cleanPhotoUrl(user.photoURL!),
                                                      fit: BoxFit.cover,
                                                      placeholder: (context, url) => Container(
                                                        color: theme.colorScheme.surfaceVariant,
                                                        child: Icon(
                                                          Icons.person,
                                                          size: 28,
                                                          color: theme.colorScheme.onSurfaceVariant,
                                                        ),
                                                      ),
                                                      errorWidget: (context, url, error) =>
                                                          Container(
                                                        color: theme.colorScheme.surfaceVariant,
                                                        child: Icon(
                                                          Icons.person,
                                                          size: 28,
                                                          color: theme.colorScheme.onSurfaceVariant,
                                                        ),
                                                      ),
                                                    )
                                                  : Container(
                                                      color: theme.colorScheme.surfaceVariant,
                                                      child: Icon(
                                                        Icons.person,
                                                        size: 28,
                                                        color: theme.colorScheme.onSurfaceVariant,
                                                      ),
                                                    ),
                                            ),
                                          ),
                                        ),
                                        if (isSelected)
                                          Positioned(
                                            right: 0,
                                            bottom: 0,
                                            child: Container(
                                              padding: const EdgeInsets.all(4),
                                              decoration: BoxDecoration(
                                                color: theme.colorScheme.primary,
                                                shape: BoxShape.circle,
                                                border: Border.all(
                                                  color: theme.colorScheme.surface,
                                                  width: 2,
                                                ),
                                              ),
                                              child: Icon(
                                                Icons.check,
                                                size: 14,
                                                color: theme.colorScheme.onPrimary,
                                              ),
                                            ),
                                          ),
                                      ],
                                    ),
                                    const SizedBox(height: AppSpacing.md),
                                    Text(
                                      user.displayName,
                                      style: textTheme.bodySmall?.copyWith(
                                        fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                                        color: isSelected
                                            ? theme.colorScheme.primary
                                            : theme.colorScheme.onSurface,
                                      ),
                                      textAlign: TextAlign.center,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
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

              // Calendar - Seçili kullanıcının müsaitliği
              if (_selectedUser != null) ...[
                Text(
                  'Müsait Günler',
                  style: textTheme.headlineSmall,
                ),
                const SizedBox(height: AppSpacing.md),
                MiniCalendarWidget(
                  key: ValueKey('${_selectedUser!.id}_${_selectedMonth.year}_${_selectedMonth.month}'),
                  selectedMonth: _selectedMonth,
                  selectedDay: _selectedDate,
                  appointmentsByDay: _selectedUserAppointmentsByDay,
                  blockedDates: _selectedUser!.blockedDates.toSet(),
                  onMonthChange: _changeMonth,
                  onDayTap: _onDayTap,
                  showBlockedDates: true,
                  availableDays: _selectedUser!.availableDays,
                  blockedTimeSlots: _selectedUser!.blockedTimeSlots,
                ),
                const SizedBox(height: AppSpacing.xxl),
              ],

              // Title Field
              TextFieldWidget(
                label: 'Başlık',
                hint: 'Randevu başlığı',
                controller: _titleController,
                prefixIcon: Icon(
                  Icons.title,
                  color: theme.colorScheme.primary,
                  size: 20,
                ),
              ),

              const SizedBox(height: AppSpacing.lg),

              // Description Field
              TextFieldWidget(
                label: 'Açıklama',
                hint: 'Randevu açıklaması',
                controller: _descriptionController,
                maxLines: 3,
                prefixIcon: Icon(
                  Icons.description,
                  color: theme.colorScheme.primary,
                  size: 20,
                ),
              ),

              const SizedBox(height: AppSpacing.lg),

              // Date and Time Selection
              Row(
                children: [
                  Expanded(
                    child: Column(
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
                            padding: const EdgeInsets.all(AppSpacing.lg),
                            decoration: BoxDecoration(
                              color: theme.colorScheme.surface,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: theme.colorScheme.outline.withValues(alpha: 0.2),
                                width: 1.5,
                              ),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.calendar_today,
                                  color: theme.colorScheme.primary,
                                  size: 20,
                                ),
                                const SizedBox(width: AppSpacing.md),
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
                  ),
                  const SizedBox(width: AppSpacing.lg),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Saat',
                          style: textTheme.labelLarge,
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        GestureDetector(
                          onTap: _selectTime,
                          child: Container(
                            padding: const EdgeInsets.all(AppSpacing.lg),
                            decoration: BoxDecoration(
                              color: theme.colorScheme.surface,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: theme.colorScheme.outline.withValues(alpha: 0.2),
                                width: 1.5,
                              ),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.access_time,
                                  color: theme.colorScheme.primary,
                                  size: 20,
                                ),
                                const SizedBox(width: AppSpacing.md),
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
                ],
              ),

              const SizedBox(height: AppSpacing.lg),

              // Location Field
              TextFieldWidget(
                label: 'Konum',
                hint: 'Randevu konumu',
                controller: _locationController,
                prefixIcon: Icon(
                  Icons.location_on,
                  color: theme.colorScheme.primary,
                  size: 20,
                ),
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
                  color: theme.colorScheme.surfaceVariant,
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
                              color: theme.colorScheme.outline.withValues(alpha: 0.2),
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
