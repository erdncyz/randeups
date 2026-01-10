import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../models/appointment_model.dart';
import '../services/auth_service.dart';
import '../services/appointment_service.dart';
import '../providers/theme_provider.dart';
import '../design_system/tokens/app_colors.dart';

class AppointmentsScreen extends StatefulWidget {
  const AppointmentsScreen({super.key});

  @override
  State<AppointmentsScreen> createState() => _AppointmentsScreenState();
}

class _AppointmentsScreenState extends State<AppointmentsScreen>
    with SingleTickerProviderStateMixin {
  final AuthService _authService = AuthService();
  final AppointmentService _appointmentService = AppointmentService();

  late TabController _tabController;
  List<AppointmentModel> _appointments = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _loadAppointments();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadAppointments() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final currentUser = _authService.currentUser;
      if (currentUser != null) {
        print('📅 Randevular yükleniyor...');
        final appointments = await _appointmentService.getAllAppointments(includeDeleted: true);
        print('✅ ${appointments.length} randevu yüklendi');

        setState(() {
          _appointments = appointments;
          _isLoading = false;
        });
      } else {
        setState(() {
          _error = 'Kullanıcı girişi yapılmamış';
          _isLoading = false;
        });
      }
    } catch (e) {
      print('❌ Randevu yükleme hatası: $e');
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  String _formatTime(DateTime date) {
    return '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  }

  List<AppointmentModel> get _visibleAppointments {
    final currentUserId = _authService.currentUser?.uid;
    return _appointments.where((apt) => !apt.deletedBy.contains(currentUserId)).toList();
  }

  List<AppointmentModel> get _allAppointments => _visibleAppointments;

  List<AppointmentModel> get _sentAppointments {
    final currentUserId = _authService.currentUser?.uid;
    return _visibleAppointments.where((apt) => apt.senderId == currentUserId).toList();
  }

  List<AppointmentModel> get _receivedAppointments {
    final currentUserId = _authService.currentUser?.uid;
    return _visibleAppointments
        .where((apt) => apt.receiverId == currentUserId)
        .toList();
  }
  
  List<AppointmentModel> get _historyAppointments => _appointments;

  List<AppointmentModel> get _currentAppointments {
    switch (_tabController.index) {
      case 0:
        return _allAppointments;
      case 1:
        return _sentAppointments;
      case 2:
        return _receivedAppointments;
      case 3:
        return _historyAppointments;
      default:
        return _allAppointments;
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDark = themeProvider.isDarkMode;

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: isDark
                ? [
                    DarkColors.background,
                    DarkColors.background,
                    DarkColors.surface.withValues(alpha: 0.3),
                  ]
                : [
                    LightColors.background,
                    LightColors.background,
                    LightColors.primary.withValues(alpha: 0.02),
                  ],
          ),
        ),
        child: Scaffold(
          backgroundColor: Colors.transparent,
          appBar: AppBar(
            backgroundColor: isDark ? const Color(0xFF1E1E1E) : Colors.white,
            elevation: 0,
            leading: IconButton(
              icon: Icon(
                Icons.arrow_back_ios_rounded,
                color: isDark ? Colors.white : Colors.black,
              ),
              onPressed: () => Navigator.pop(context),
            ),
            title: Text(
              'Randevularım',
              style: GoogleFonts.poppins(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: isDark ? Colors.white : Colors.black,
              ),
            ),
            bottom: TabBar(
              controller: _tabController,
              onTap: (_) => setState(() {}),
              labelColor: const Color(0xFF667eea),
              unselectedLabelColor: isDark ? Colors.white60 : Colors.black45,
              indicatorColor: const Color(0xFF667eea),
              isScrollable: true,
              labelStyle: GoogleFonts.poppins(
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
              unselectedLabelStyle: GoogleFonts.poppins(
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
              tabs: const [
                Tab(text: 'Tümü'),
                Tab(text: 'Gönderilen'),
                Tab(text: 'Alınan'),
                Tab(text: 'Geçmiş'),
              ],
            ),
          ),
          body: _isLoading
              ? Center(
                  child: CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(
                      const Color(0xFF667eea),
                    ),
                  ),
                )
              : _error != null
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.error_outline,
                            size: 64,
                            color: Colors.red,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Hata',
                            style: GoogleFonts.poppins(
                              fontSize: 20,
                              fontWeight: FontWeight.w600,
                              color: isDark ? Colors.white : Colors.black,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 32),
                            child: Text(
                              _error!,
                              textAlign: TextAlign.center,
                              style: GoogleFonts.poppins(
                                fontSize: 14,
                                color: isDark ? Colors.white70 : Colors.black54,
                              ),
                            ),
                          ),
                          const SizedBox(height: 24),
                          ElevatedButton(
                            onPressed: _loadAppointments,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF667eea),
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 32,
                                vertical: 12,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: Text(
                              'Tekrar Dene',
                              style: GoogleFonts.poppins(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    )
                  : _currentAppointments.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.calendar_today_outlined,
                                size: 64,
                                color: isDark ? Colors.white30 : Colors.black26,
                              ),
                              const SizedBox(height: 16),
                              Text(
                                _tabController.index == 0
                                    ? 'Henüz randevunuz yok'
                                    : _tabController.index == 1
                                        ? 'Gönderilen randevu yok'
                                        : _tabController.index == 2
                                            ? 'Alınan randevu yok'
                                            : 'Geçmiş kayıt bulunamadı',
                                style: GoogleFonts.poppins(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w600,
                                  color:
                                      isDark ? Colors.white70 : Colors.black54,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Yeni randevu oluşturmak için\ntakvim ekranını kullanın',
                                textAlign: TextAlign.center,
                                style: GoogleFonts.poppins(
                                  fontSize: 14,
                                  color:
                                      isDark ? Colors.white60 : Colors.black45,
                                ),
                              ),
                            ],
                          ),
                        )
                      : RefreshIndicator(
                          onRefresh: _loadAppointments,
                          child: ListView.builder(
                            padding: const EdgeInsets.all(16),
                            itemCount: _currentAppointments.length,
                            itemBuilder: (context, index) {
                              final appointment = _currentAppointments[index];
                              final currentUserId =
                                  _authService.currentUser?.uid;
                              final isSent =
                                  appointment.senderId == currentUserId;
                              final isPending = appointment.status ==
                                  AppointmentStatus.pending;
                              final isAccepted = appointment.status ==
                                  AppointmentStatus.accepted;
                              final isRejected = appointment.status ==
                                  AppointmentStatus.rejected;
                              final isCancelled = appointment.status ==
                                  AppointmentStatus.cancelled;
                              final isCompleted = appointment.status ==
                                  AppointmentStatus.completed;
                              final isDeleted = appointment.deletedBy.contains(currentUserId);

                              // Sadece pending olmayan ve zaten silinmemiş randevular silinebilir
                              final canDelete = !isPending && !isDeleted;

                              return Dismissible(
                                key: Key(appointment.id),
                                direction: canDelete
                                    ? DismissDirection.endToStart
                                    : DismissDirection.none,
                                background: Container(
                                  margin: const EdgeInsets.only(bottom: 12),
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 20),
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: [
                                        Colors.red.shade400,
                                        Colors.red.shade700
                                      ],
                                      begin: Alignment.centerLeft,
                                      end: Alignment.centerRight,
                                    ),
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  alignment: Alignment.centerRight,
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.end,
                                    children: [
                                      Icon(Icons.delete_rounded,
                                          color: Colors.white, size: 28),
                                      const SizedBox(width: 8),
                                      Text(
                                        'Sil',
                                        style: GoogleFonts.poppins(
                                          color: Colors.white,
                                          fontSize: 16,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                confirmDismiss: (direction) async {
                                  return await showDialog(
                                    context: context,
                                    builder: (BuildContext context) {
                                      return AlertDialog(
                                        backgroundColor: isDark
                                            ? const Color(0xFF1E1E1E)
                                            : Colors.white,
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(20),
                                        ),
                                        title: Row(
                                          children: [
                                            Container(
                                              padding: const EdgeInsets.all(12),
                                              decoration: BoxDecoration(
                                                color: Colors.red
                                                    .withOpacity(0.15),
                                                borderRadius:
                                                    BorderRadius.circular(12),
                                              ),
                                              child: Icon(
                                                Icons.delete_rounded,
                                                color: Colors.red,
                                                size: 24,
                                              ),
                                            ),
                                            const SizedBox(width: 16),
                                            Expanded(
                                              child: Text(
                                                'Randevuyu Sil',
                                                style: GoogleFonts.poppins(
                                                  fontSize: 18,
                                                  fontWeight: FontWeight.w600,
                                                  color: isDark
                                                      ? Colors.white
                                                      : Colors.black,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                        content: Text(
                                          'Bu randevuyu silmek istediğinizden emin misiniz? Bu işlem geri alınamaz.',
                                          style: GoogleFonts.poppins(
                                            fontSize: 14,
                                            color: isDark
                                                ? Colors.white70
                                                : Colors.black87,
                                          ),
                                        ),
                                        actions: [
                                          TextButton(
                                            onPressed: () =>
                                                Navigator.of(context)
                                                    .pop(false),
                                            child: Text(
                                              'İptal',
                                              style: GoogleFonts.poppins(
                                                fontWeight: FontWeight.w600,
                                                color: isDark
                                                    ? Colors.white70
                                                    : Colors.black54,
                                              ),
                                            ),
                                          ),
                                          ElevatedButton(
                                            onPressed: () =>
                                                Navigator.of(context).pop(true),
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor: Colors.red,
                                              foregroundColor: Colors.white,
                                              shape: RoundedRectangleBorder(
                                                borderRadius:
                                                    BorderRadius.circular(12),
                                              ),
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                horizontal: 24,
                                                vertical: 12,
                                              ),
                                            ),
                                            child: Text(
                                              'Sil',
                                              style: GoogleFonts.poppins(
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          ),
                                        ],
                                      );
                                    },
                                  );
                                },
                                onDismissed: (direction) async {
                                  try {
                                    await _appointmentService
                                        .deleteAppointment(appointment.id);
                                    if (mounted) {
                                      // Clear previous SnackBars
                                      ScaffoldMessenger.of(context)
                                          .clearSnackBars();
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        SnackBar(
                                          content: Text('Randevu silindi'),
                                          backgroundColor: Colors.red,
                                          behavior: SnackBarBehavior.floating,
                                          duration: Duration(
                                              seconds: 2), // Shorter duration
                                          shape: RoundedRectangleBorder(
                                            borderRadius:
                                                BorderRadius.circular(12),
                                          ),
                                        ),
                                      );
                                      await _loadAppointments();
                                    }
                                  } catch (e) {
                                    if (mounted) {
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        SnackBar(
                                          content:
                                              Text('Hata: ${e.toString()}'),
                                          backgroundColor: Colors.red,
                                        ),
                                      );
                                      await _loadAppointments();
                                    }
                                  }
                                },
                                child: Container(
                                  margin: const EdgeInsets.only(bottom: 12),
                                  padding: const EdgeInsets.all(16),
                                  decoration: BoxDecoration(
                                    color: isDark
                                        ? Colors.white.withOpacity(0.05)
                                        : Colors.white,
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(
                                      color: isDark
                                          ? Colors.white.withOpacity(0.1)
                                          : Colors.grey.withOpacity(0.2),
                                    ),
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      // Gönderen/Alıcı ve Durum
                                      Row(
                                        children: [
                                          Icon(
                                            isSent ? Icons.send : Icons.inbox,
                                            size: 16,
                                            color: isSent
                                                ? const Color(0xFF667eea)
                                                : const Color(0xFF764ba2),
                                          ),
                                          const SizedBox(width: 8),
                                          Text(
                                            isSent ? 'Gönderilen' : 'Alınan',
                                            style: GoogleFonts.poppins(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w600,
                                              color: isSent
                                                  ? const Color(0xFF667eea)
                                                  : const Color(0xFF764ba2),
                                            ),
                                          ),
                                          const Spacer(),
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 12,
                                              vertical: 6,
                                            ),
                                            decoration: BoxDecoration(
                                              color: isDeleted 
                                                  ? Colors.grey.withOpacity(0.4) 
                                                  : isPending
                                                    ? Colors.orange.withOpacity(0.2)
                                                    : isAccepted
                                                        ? Colors.green.withOpacity(0.2)
                                                        : isCompleted
                                                            ? Colors.blue.withOpacity(0.2)
                                                            : isCancelled
                                                                ? Colors.grey.withOpacity(0.2)
                                                                : Colors.red.withOpacity(0.2),
                                              borderRadius:
                                                  BorderRadius.circular(8),
                                            ),
                                            child: Text(
                                              isDeleted
                                                ? 'Silindi'
                                                : isPending
                                                  ? 'Bekliyor'
                                                  : isAccepted
                                                      ? 'Kabul Edildi'
                                                      : isCompleted
                                                          ? 'Tamamlandı'
                                                          : isCancelled
                                                              ? 'İptal Edildi'
                                                              : 'Reddedildi',
                                              style: GoogleFonts.poppins(
                                                fontSize: 12,
                                                fontWeight: FontWeight.w600,
                                                color: isDeleted
                                                  ? Colors.grey
                                                  : isPending
                                                    ? Colors.orange
                                                    : isAccepted
                                                        ? Colors.green
                                                        : isCompleted
                                                            ? Colors.blue
                                                            : isCancelled
                                                                ? Colors.grey
                                                                : Colors.red,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 12),
                                      // Tarih ve Saat
                                      Row(
                                        children: [
                                          Icon(
                                            Icons.calendar_today,
                                            size: 20,
                                            color: const Color(0xFF667eea),
                                          ),
                                          const SizedBox(width: 8),
                                          Text(
                                            _formatDate(appointment.dateTime),
                                            style: GoogleFonts.poppins(
                                              fontSize: 16,
                                              fontWeight: FontWeight.w600,
                                              color: isDark
                                                  ? Colors.white
                                                  : Colors.black,
                                            ),
                                          ),
                                          const SizedBox(width: 16),
                                          Icon(
                                            Icons.access_time,
                                            size: 20,
                                            color: const Color(0xFF667eea),
                                          ),
                                          const SizedBox(width: 8),
                                          Text(
                                            _formatTime(appointment.dateTime),
                                            style: GoogleFonts.poppins(
                                              fontSize: 16,
                                              fontWeight: FontWeight.w600,
                                              color: isDark
                                                  ? Colors.white
                                                  : Colors.black,
                                            ),
                                          ),
                                        ],
                                      ),
                                      if (appointment.title.isNotEmpty) ...[
                                        const SizedBox(height: 12),
                                        Text(
                                          appointment.title,
                                          style: GoogleFonts.poppins(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w600,
                                            color: isDark
                                                ? Colors.white
                                                : Colors.black,
                                          ),
                                        ),
                                      ],
                                      if (appointment
                                          .description.isNotEmpty) ...[
                                        const SizedBox(height: 8),
                                        Text(
                                          appointment.description,
                                          style: GoogleFonts.poppins(
                                            fontSize: 14,
                                            color: isDark
                                                ? Colors.white70
                                                : Colors.black54,
                                          ),
                                        ),
                                      ],

                                      // Action Buttons
                                      if (isPending) ...[
                                        const SizedBox(height: 16),
                                        if (!isSent)
                                          // Alıcı için: Kabul Et / Reddet
                                          Row(
                                            children: [
                                              Expanded(
                                                child: ElevatedButton.icon(
                                                  onPressed: () async {
                                                    try {
                                                      await _appointmentService
                                                          .acceptAppointment(
                                                              appointment.id);
                                                      await _loadAppointments();
                                                      if (mounted) {
                                                        ScaffoldMessenger.of(
                                                                context)
                                                            .showSnackBar(
                                                          SnackBar(
                                                            content: Text(
                                                                'Randevu kabul edildi'),
                                                            backgroundColor:
                                                                Colors.green,
                                                            behavior:
                                                                SnackBarBehavior
                                                                    .floating,
                                                            shape:
                                                                RoundedRectangleBorder(
                                                              borderRadius:
                                                                  BorderRadius
                                                                      .circular(
                                                                          12),
                                                            ),
                                                          ),
                                                        );
                                                      }
                                                    } catch (e) {
                                                      if (mounted) {
                                                        ScaffoldMessenger.of(
                                                                context)
                                                            .showSnackBar(
                                                          SnackBar(
                                                            content: Text(
                                                                'Hata: ${e.toString()}'),
                                                            backgroundColor:
                                                                Colors.red,
                                                          ),
                                                        );
                                                      }
                                                    }
                                                  },
                                                  icon: Icon(Icons.check_circle,
                                                      size: 18),
                                                  label: Text(
                                                    'Kabul Et',
                                                    style: GoogleFonts.poppins(
                                                      fontWeight:
                                                          FontWeight.w600,
                                                      fontSize: 13,
                                                    ),
                                                  ),
                                                  style:
                                                      ElevatedButton.styleFrom(
                                                    backgroundColor:
                                                        Colors.green,
                                                    foregroundColor:
                                                        Colors.white,
                                                    padding:
                                                        EdgeInsets.symmetric(
                                                            vertical: 12),
                                                    shape:
                                                        RoundedRectangleBorder(
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              12),
                                                    ),
                                                  ),
                                                ),
                                              ),
                                              const SizedBox(width: 12),
                                              Expanded(
                                                child: ElevatedButton.icon(
                                                  onPressed: () async {
                                                    try {
                                                      await _appointmentService
                                                          .rejectAppointment(
                                                              appointment.id);
                                                      await _loadAppointments();
                                                      if (mounted) {
                                                        ScaffoldMessenger.of(
                                                                context)
                                                            .showSnackBar(
                                                          SnackBar(
                                                            content: Text(
                                                                'Randevu reddedildi'),
                                                            backgroundColor:
                                                                Colors.orange,
                                                            behavior:
                                                                SnackBarBehavior
                                                                    .floating,
                                                            shape:
                                                                RoundedRectangleBorder(
                                                              borderRadius:
                                                                  BorderRadius
                                                                      .circular(
                                                                          12),
                                                            ),
                                                          ),
                                                        );
                                                      }
                                                    } catch (e) {
                                                      if (mounted) {
                                                        ScaffoldMessenger.of(
                                                                context)
                                                            .showSnackBar(
                                                          SnackBar(
                                                            content: Text(
                                                                'Hata: ${e.toString()}'),
                                                            backgroundColor:
                                                                Colors.red,
                                                          ),
                                                        );
                                                      }
                                                    }
                                                  },
                                                  icon: Icon(Icons.cancel,
                                                      size: 18),
                                                  label: Text(
                                                    'Reddet',
                                                    style: GoogleFonts.poppins(
                                                      fontWeight:
                                                          FontWeight.w600,
                                                      fontSize: 13,
                                                    ),
                                                  ),
                                                  style:
                                                      ElevatedButton.styleFrom(
                                                    backgroundColor: Colors.red,
                                                    foregroundColor:
                                                        Colors.white,
                                                    padding:
                                                        EdgeInsets.symmetric(
                                                            vertical: 12),
                                                    shape:
                                                        RoundedRectangleBorder(
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              12),
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ],
                                          )
                                        else
                                          // Gönderen için: İptal Et
                                          SizedBox(
                                            width: double.infinity,
                                            child: ElevatedButton.icon(
                                              onPressed: () async {
                                                try {
                                                  await _appointmentService
                                                      .cancelAppointment(
                                                          appointment.id);
                                                  await _loadAppointments();
                                                  if (mounted) {
                                                    ScaffoldMessenger.of(
                                                            context)
                                                        .showSnackBar(
                                                      SnackBar(
                                                        content: Text(
                                                            'Randevu iptal edildi'),
                                                        backgroundColor:
                                                            Colors.orange,
                                                        behavior:
                                                            SnackBarBehavior
                                                                .floating,
                                                        shape:
                                                            RoundedRectangleBorder(
                                                          borderRadius:
                                                              BorderRadius
                                                                  .circular(12),
                                                        ),
                                                      ),
                                                    );
                                                  }
                                                } catch (e) {
                                                  if (mounted) {
                                                    ScaffoldMessenger.of(
                                                            context)
                                                        .showSnackBar(
                                                      SnackBar(
                                                        content: Text(
                                                            'Hata: ${e.toString()}'),
                                                        backgroundColor:
                                                            Colors.red,
                                                      ),
                                                    );
                                                  }
                                                }
                                              },
                                              icon: Icon(Icons.close, size: 18),
                                              label: Text(
                                                'İptal Et',
                                                style: GoogleFonts.poppins(
                                                  fontWeight: FontWeight.w600,
                                                  fontSize: 13,
                                                ),
                                              ),
                                              style: ElevatedButton.styleFrom(
                                                backgroundColor: Colors.orange,
                                                foregroundColor: Colors.white,
                                                padding: EdgeInsets.symmetric(
                                                    vertical: 12),
                                                shape: RoundedRectangleBorder(
                                                  borderRadius:
                                                      BorderRadius.circular(12),
                                                ),
                                              ),
                                            ),
                                          ),
                                      ],
                                      if (isAccepted) ...[
                                        const SizedBox(height: 16),
                                        SizedBox(
                                          width: double.infinity,
                                          child: ElevatedButton.icon(
                                            onPressed: () async {
                                              // Onaylama dialogu
                                              final confirm = await showDialog<bool>(
                                                context: context,
                                                builder: (context) => AlertDialog(
                                                  title: Text('Randevuyu İptal Et'),
                                                  content: Text(
                                                      'Onaylanmış bu randevuyu iptal etmek istediğinizden emin misiniz?'),
                                                  actions: [
                                                    TextButton(
                                                      onPressed: () => Navigator.pop(context, false),
                                                      child: Text('Vazgeç'),
                                                    ),
                                                    ElevatedButton(
                                                      onPressed: () => Navigator.pop(context, true),
                                                      style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                                                      child: Text('İptal Et', style: TextStyle(color: Colors.white)),
                                                    ),
                                                  ],
                                                ),
                                              );

                                              if (confirm != true) return;

                                              try {
                                                await _appointmentService.cancelAppointment(appointment.id);
                                                await _loadAppointments();
                                                if (mounted) {
                                                  ScaffoldMessenger.of(context).showSnackBar(
                                                    SnackBar(
                                                      content: Text('Randevu iptal edildi'),
                                                      backgroundColor: Colors.orange,
                                                      behavior: SnackBarBehavior.floating,
                                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                                    ),
                                                  );
                                                }
                                              } catch (e) {
                                                if (mounted) {
                                                  ScaffoldMessenger.of(context).showSnackBar(
                                                    SnackBar(content: Text('Hata: ${e.toString()}'), backgroundColor: Colors.red),
                                                  );
                                                }
                                              }
                                            },
                                            icon: Icon(Icons.cancel_presentation, size: 18),
                                            label: Text(
                                              'Randevuyu İptal Et',
                                              style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 13),
                                            ),
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor: Colors.red.shade400,
                                              foregroundColor: Colors.white,
                                              padding: EdgeInsets.symmetric(vertical: 12),
                                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
        ),
      ),
    );
  }
}
