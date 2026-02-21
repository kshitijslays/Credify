import 'package:flutter/material.dart';
import '../../theme/colors.dart';
import '../../widgets/notifications/notification_tile.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final dummyNotifications = [
      {
        "username": "Ananya",
        "message": "voted Real on your post about health benefits",
        "time": "2 min ago",
        "icon": Icons.check_circle,
        "iconColor": AppColors.credibleGreen,
        "isRead": false,
      },
      {
        "username": "Vikram",
        "message": "voted Fake on your reel about 5G towers",
        "time": "15 min ago",
        "icon": Icons.cancel,
        "iconColor": AppColors.falseRed,
        "isRead": false,
      },
      {
        "username": "AI Credibility Bot",
        "message": "analyzed your post — scored 82% Credible",
        "time": "30 min ago",
        "icon": Icons.verified,
        "iconColor": AppColors.credibleGreen,
        "isRead": false,
      },
      {
        "username": "Rahul",
        "message": "commented on your post: \"This needs more sources\"",
        "time": "1h ago",
        "icon": Icons.comment,
        "iconColor": AppColors.primaryRed,
        "isRead": true,
      },
      {
        "username": "Priya",
        "message": "started following you",
        "time": "2h ago",
        "icon": Icons.person_add,
        "iconColor": Colors.blueAccent,
        "isRead": true,
      },
      {
        "username": "AI Credibility Bot",
        "message": "flagged your reel — scored 18% Likely False",
        "time": "3h ago",
        "icon": Icons.warning_amber,
        "iconColor": AppColors.falseRed,
        "isRead": true,
      },
      {
        "username": "Neha",
        "message": "voted Not Sure on your post about economy",
        "time": "5h ago",
        "icon": Icons.help,
        "iconColor": AppColors.neutralYellow,
        "isRead": true,
      },
      {
        "username": "Arjun",
        "message": "mentioned you in a comment",
        "time": "8h ago",
        "icon": Icons.alternate_email,
        "iconColor": AppColors.primaryRed,
        "isRead": true,
      },
      {
        "username": "Credify",
        "message": "Your reputation score increased to 450! 🎉",
        "time": "1d ago",
        "icon": Icons.emoji_events,
        "iconColor": AppColors.neutralYellow,
        "isRead": true,
      },
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text("Notifications"),
        actions: [
          TextButton(
            onPressed: () {
              // TODO: Mark all as read
            },
            child: const Text(
              "Mark all read",
              style: TextStyle(color: AppColors.primaryRed, fontSize: 13),
            ),
          ),
        ],
      ),
      body: ListView.builder(
        padding: const EdgeInsets.symmetric(vertical: 8),
        itemCount: dummyNotifications.length,
        itemBuilder: (context, index) {
          final n = dummyNotifications[index];
          return NotificationTile(
            username: n["username"] as String,
            message: n["message"] as String,
            time: n["time"] as String,
            icon: n["icon"] as IconData,
            iconColor: n["iconColor"] as Color,
            isRead: n["isRead"] as bool,
          );
        },
      ),
    );
  }
}
