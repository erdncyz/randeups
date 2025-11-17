import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/appointment_model.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';
import '../services/appointment_service.dart';
import '../providers/theme_provider.dart';
import '../design_system/patterns/screen_wrapper.dart';
import '../design_system/components/cards/appointment_card.dart';
import '../design_system/components/buttons/primary_button.dart';
import '../design_system/components/buttons/secondary_button.dart';
import '../design_system/components/navigation/app_bar_widget.dart';
import '../design_system/components/feedback/empty_state.dart';
import '../design_system/tokens/app_spacing.dart';

class AppointmentsScreen extends StatefulWidget {
  AppointmentsScreen({super.key});

  @override
  State<AppointmentsScreen> createState() => _AppointmentsScreenState();
}

class _AppointmentsScreenState extends State<AppointmentsScreen> {
  final AuthService _authService = AuthService();
  final AppointmentService _appointmentService = AppointmentService();

  List<AppointmentModel> _appointments = [];
  List<UserModel> _users = [];
  bool _isLoading = true;
  int _selectedTabIndex = 0; // 0: Tümü, 1: Gönderilen, 2: Alınan

  @override
  void initState() {
    super.initState();
    _loadAppointments();
  }

  Future<void> _loadAppointments() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final currentUser = _authService.currentUser;
      if (currentUser != null) {
        final appointments = await _appointmentService.getAllAppointments();
        setState(() {
          _appointments = appointments;
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ScreenWrapper(
        isLoading: _isLoading,
        loadingMessage: 'Loading appointments...',
        child: Column(
          children: [
            AppBarWidget(
              title: 'Appointments',
              showBackButton: true,
            ),
            Expanded(
              child: _appointments.isEmpty
                  ? EmptyState(
                      icon: Icons.calendar_today,
                      title: 'No Appointments',
                      message: 'You don\'t have any appointments yet.',
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      itemCount: _appointments.length,
                      itemBuilder: (context, index) {
                        return AppointmentCard(
                          appointment: _appointments[index],
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
