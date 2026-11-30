import 'package:flutter/material.dart';
import '../database/database_service.dart';
import '../main.dart';

class NotificationsPage extends StatelessWidget {
  const NotificationsPage({super.key});

  IconData _getIcon(String iconName) {
    switch (iconName.toLowerCase()) {
      case 'check_circle':
        return Icons.check_circle;
      case 'stars':
        return Icons.stars;
      case 'local_shipping':
        return Icons.local_shipping;
      case 'cancel':
        return Icons.cancel;
      default:
        return Icons.notifications;
    }
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: DatabaseService.instance,
        builder: (context, _) {
          final notifs = DatabaseService.instance.notifications;

          return Scaffold(
            appBar: AppBar(
                title: const Text('Notifications',
                    style: TextStyle(fontWeight: FontWeight.w800, color: ink))),
            body: notifs.isEmpty
                ? const Center(
                    child: Text('No notifications yet.',
                        style: TextStyle(color: muted)),
                  )
                : ListView(
                    padding: const EdgeInsets.all(20),
                    children: notifs.map((n) {
                      return _NotificationTile(
                        n.title,
                        n.time,
                        _getIcon(n.iconName),
                      );
                    }).toList(),
                  ),
          );
        },
      );
}

class _NotificationTile extends StatelessWidget {
  final String title;
  final String time;
  final IconData icon;
  const _NotificationTile(this.title, this.time, this.icon);
  @override
  Widget build(BuildContext context) => Card(
        elevation: 0,
        margin: const EdgeInsets.only(bottom: 12),
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: Color(0xFFE0E6EE))),
        child: ListTile(
          contentPadding: const EdgeInsets.all(14),
          leading: CircleAvatar(
              backgroundColor: paleGreen,
              foregroundColor: green,
              child: Icon(icon)),
          title: Text(title,
              style: const TextStyle(fontWeight: FontWeight.w700, color: ink)),
          subtitle:
              Padding(padding: const EdgeInsets.only(top: 6), child: Text(time)),
        ),
      );
}
