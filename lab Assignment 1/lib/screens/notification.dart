import 'package:flutter/material.dart';
import '../utils/app_theme.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final notifications = [
      {
        'title': 'New Appointment Request',
        'body': 'John Doe requested an appointment for tomorrow at 10:00 AM',
        'time': '2 min ago',
        'icon': Icons.calendar_today,
        'color': AppColors.primary,
      },
      {
        'title': 'Appointment Reminder',
        'body': 'Sarah Smith appointment in 1 hour at 3:00 PM',
        'time': '1 hour ago',
        'icon': Icons.alarm,
        'color': AppColors.warning,
      },
      {
        'title': 'New Patient Registered',
        'body': 'A new patient has been added to your list',
        'time': '3 hours ago',
        'icon': Icons.person_add,
        'color': AppColors.success,
      },
      {
        'title': 'Appointment Cancelled',
        'body': 'Mike Johnson cancelled his appointment for today',
        'time': 'Yesterday',
        'icon': Icons.cancel,
        'color': AppColors.pending,
      },
      {
        'title': 'Weekly Report Ready',
        'body': 'Your weekly patient report is now available',
        'time': '2 days ago',
        'icon': Icons.assessment,
        'color': AppColors.primary,
      },
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'Clear All',
              style: TextStyle(color: Colors.white70, fontSize: 12),
            ),
          ),
        ],
      ),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: notifications.length,
        separatorBuilder: (_, __) => const SizedBox(height: 8),
        itemBuilder: (_, i) {
          final n = notifications[i];
          final color = n['color'] as Color;
          return Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              boxShadow: [
                BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 6),
              ],
              border: i < 3 ? Border.all(color: color.withOpacity(0.2)) : null,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(n['icon'] as IconData, color: color, size: 22),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              n['title'] as String,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                            ),
                          ),
                          if (i < 3)
                            Container(
                              width: 8,
                              height: 8,
                              decoration: BoxDecoration(
                                color: color,
                                shape: BoxShape.circle,
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        n['body'] as String,
                        style: const TextStyle(
                          color: AppColors.textGrey,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        n['time'] as String,
                        style: const TextStyle(
                          color: AppColors.textGrey,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
