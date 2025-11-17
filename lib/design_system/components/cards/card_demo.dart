import 'package:flutter/material.dart';
import '../../../models/user_model.dart';
import '../../../models/appointment_model.dart';
import '../../../models/notification_model.dart';
import '../../tokens/app_spacing.dart';
import 'cards.dart';

/// Demo screen showcasing all card components
class CardDemo extends StatelessWidget {
  const CardDemo({super.key});

  @override
  Widget build(BuildContext context) {
    // Sample data
    final sampleUser = UserModel(
      id: '1',
      email: 'john.doe@example.com',
      displayName: 'John Doe',
      photoURL: null,
      bio: 'Flutter developer passionate about creating beautiful UIs',
      interests: ['Flutter', 'Design', 'Coffee'],
      followers: List.generate(150, (i) => 'follower_$i'),
      following: List.generate(75, (i) => 'following_$i'),
      createdAt: DateTime.now().subtract(const Duration(days: 365)),
      lastSeen: DateTime.now(),
    );

    final sampleAppointment = AppointmentModel(
      id: '1',
      senderId: 'user1',
      receiverId: 'user2',
      title: 'Coffee Meeting',
      description: 'Let\'s discuss the new project over coffee',
      dateTime: DateTime.now().add(const Duration(days: 2, hours: 3)),
      location: 'Starbucks Downtown',
      status: AppointmentStatus.accepted,
      createdAt: DateTime.now().subtract(const Duration(hours: 5)),
      isReminderSet: true,
    );

    final sampleNotification = NotificationModel(
      id: '1',
      userId: 'user1',
      title: 'New Appointment Request',
      message: 'Sarah Johnson wants to meet you tomorrow at 3 PM',
      type: NotificationType.appointmentRequest,
      timestamp: DateTime.now().subtract(const Duration(minutes: 15)),
      isRead: false,
      senderId: 'user2',
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Card Components Demo'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          // Base Card
          const Text(
            'Base Card',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: AppSpacing.md),
          BaseCard(
            onTap: () {},
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Base Card Example',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                ),
                SizedBox(height: AppSpacing.sm),
                Text(
                  'This is a base card with hover effect and consistent styling.',
                ),
              ],
            ),
          ),
          
          const SizedBox(height: AppSpacing.xxl),
          
          // User Card
          const Text(
            'User Card',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: AppSpacing.md),
          UserCard(
            user: sampleUser,
            onTap: () {},
            trailing: ElevatedButton(
              onPressed: () {},
              child: const Text('Follow'),
            ),
          ),
          
          const SizedBox(height: AppSpacing.xxl),
          
          // Appointment Card
          const Text(
            'Appointment Card',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: AppSpacing.md),
          AppointmentCard(
            appointment: sampleAppointment,
            onTap: () {},
            actions: Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {},
                    child: const Text('Cancel'),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {},
                    child: const Text('Details'),
                  ),
                ),
              ],
            ),
          ),
          
          const SizedBox(height: AppSpacing.xxl),
          
          // Notification Card
          const Text(
            'Notification Card',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: AppSpacing.md),
          NotificationCard(
            notification: sampleNotification,
            onTap: () {},
            onDismiss: () {},
          ),
          
          const SizedBox(height: AppSpacing.xxl),
          
          // Stats Cards
          const Text(
            'Stats Cards',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Expanded(
                child: StatsCard(
                  title: 'Appointments',
                  value: '24',
                  icon: Icons.event,
                  subtitle: 'This month',
                  trend: '+12%',
                  isPositiveTrend: true,
                  onTap: () {},
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: StatsCard(
                  title: 'Followers',
                  value: '150',
                  icon: Icons.people,
                  iconColor: Colors.purple,
                  subtitle: 'Total',
                  trend: '+5',
                  isPositiveTrend: true,
                  onTap: () {},
                ),
              ),
            ],
          ),
          
          const SizedBox(height: AppSpacing.md),
          
          Row(
            children: [
              Expanded(
                child: StatsCard(
                  title: 'Pending',
                  value: '3',
                  icon: Icons.schedule,
                  iconColor: Colors.orange,
                  subtitle: 'Requests',
                  onTap: () {},
                  compact: true,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: StatsCard(
                  title: 'Completed',
                  value: '18',
                  icon: Icons.check_circle,
                  iconColor: Colors.green,
                  subtitle: 'This month',
                  onTap: () {},
                  compact: true,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
