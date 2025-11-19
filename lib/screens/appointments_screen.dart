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
      print('🔍 Appointments Screen - Current User: ${currentUser?.uid}');
      
      if (currentUser != null) {
        final appointments = await _appointmentService.getAllAppointments();
        print('📅 Appointments loaded: ${appointments.length} appointments');
        
        for (var apt in appointments) {
          print('  - ${apt.title} (${apt.status}) - ${apt.dateTime}');
        }
        
        setState(() {
          _appointments = appointments;
          _isLoading = false;
        });
      } else {
        print('❌ No current user found');
        setState(() {
          _isLoading = false;
        });
      }
    } catch (e) {
      print('❌ Error loading appointments: $e');
      setState(() {
        _isLoading = false;
      });
    }
  }

  List<AppointmentModel> get _filteredAppointments {
    final currentUser = _authService.currentUser;
    if (currentUser == null) return [];

    switch (_selectedTabIndex) {
      case 1: // Gönderilen
        return _appointments.where((apt) => apt.senderId == currentUser.uid).toList();
      case 2: // Alınan
        return _appointments.where((apt) => apt.receiverId == currentUser.uid).toList();
      default: // Tümü
        return _appointments;
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDark = themeProvider.isDarkMode;

    return Scaffold(
      appBar: AppBarWidget(
        title: 'Randevularım',
        showBackButton: true,
      ),
      body: ScreenWrapper(
        isLoading: _isLoading,
        loadingMessage: 'Randevular yükleniyor...',
        useSafeArea: false,
        child: Column(
          children: [
            
            // Tab Bar
            Container(
              margin: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: isDark ? Colors.grey[850] : Colors.grey[200],
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  _buildTab('Tümü', 0),
                  _buildTab('Gönderilen', 1),
                  _buildTab('Alınan', 2),
                ],
              ),
            ),
            
            // Content
            Expanded(
              child: _filteredAppointments.isEmpty
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.xl),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              width: 120,
                              height: 120,
                              decoration: BoxDecoration(
                                color: isDark ? Colors.grey[800] : Colors.grey[100],
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                _selectedTabIndex == 0
                                    ? Icons.calendar_today_outlined
                                    : _selectedTabIndex == 1
                                        ? Icons.send_outlined
                                        : Icons.inbox_outlined,
                                size: 60,
                                color: isDark ? Colors.grey[600] : Colors.grey[400],
                              ),
                            ),
                            const SizedBox(height: AppSpacing.xl),
                            Text(
                              _selectedTabIndex == 0
                                  ? 'Henüz Randevu Yok'
                                  : _selectedTabIndex == 1
                                      ? 'Gönderilen Randevu Yok'
                                      : 'Alınan Randevu Yok',
                              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: AppSpacing.md),
                            Text(
                              _selectedTabIndex == 0
                                  ? 'Henüz hiç randevunuz yok.\nYeni bir randevu oluşturmak için aşağıdaki butona tıklayın.'
                                  : _selectedTabIndex == 1
                                      ? 'Henüz kimseye randevu talebi göndermediniz.\nTakip ettiğiniz kişilerle randevu oluşturabilirsiniz.'
                                      : 'Henüz size randevu talebi gelmedi.\nDiğer kullanıcılar size randevu talebi gönderebilir.',
                              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                    color: isDark ? Colors.grey[400] : Colors.grey[600],
                                  ),
                              textAlign: TextAlign.center,
                            ),
                            if (_selectedTabIndex != 2) ...[
                              const SizedBox(height: AppSpacing.xxl),
                              PrimaryButton(
                                text: 'Yeni Randevu Oluştur',
                                onPressed: () async {
                                  await Navigator.pushNamed(context, '/create-appointment');
                                  _loadAppointments();
                                },
                                icon: Icons.add,
                              ),
                            ],
                          ],
                        ),
                      ),
                    )
                  : RefreshIndicator(
                      onRefresh: _loadAppointments,
                      child: ListView.builder(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        itemCount: _filteredAppointments.length,
                        itemBuilder: (context, index) {
                          return Padding(
                            padding: const EdgeInsets.only(bottom: AppSpacing.md),
                            child: AppointmentCard(
                              appointment: _filteredAppointments[index],
                            ),
                          );
                        },
                      ),
                    ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          await Navigator.pushNamed(context, '/create-appointment');
          _loadAppointments();
        },
        icon: const Icon(Icons.add),
        label: const Text('Yeni Randevu'),
      ),
    );
  }

  Widget _buildTab(String title, int index) {
    final isSelected = _selectedTabIndex == index;
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDark = themeProvider.isDarkMode;

    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            _selectedTabIndex = index;
          });
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
          decoration: BoxDecoration(
            color: isSelected
                ? (isDark ? Colors.grey[800] : Colors.white)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
              color: isSelected
                  ? (isDark ? Colors.white : Colors.black)
                  : (isDark ? Colors.grey[400] : Colors.grey[600]),
            ),
          ),
        ),
      ),
    );
  }
}
