import 'package:flutter/material.dart';
import '../database/database_service.dart';
import '../main.dart';

class RecyclingHistoryPage extends StatelessWidget {
  const RecyclingHistoryPage({super.key});

  IconData _getIcon(String iconName) {
    switch (iconName.toLowerCase()) {
      case 'laptop':
        return Icons.laptop;
      case 'phone_android':
      case 'mobile':
        return Icons.phone_android;
      case 'print':
        return Icons.print;
      case 'keyboard':
        return Icons.keyboard;
      default:
        return Icons.devices_other;
    }
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: DatabaseService.instance,
        builder: (context, _) {
          final history = DatabaseService.instance.history;

          return Scaffold(
            appBar: AppBar(
                title: const Text('Recycling History',
                    style: TextStyle(fontWeight: FontWeight.w800, color: ink))),
            body: history.isEmpty
                ? const Center(
                    child: Text('No recycling history yet.',
                        style: TextStyle(color: muted)),
                  )
                : ListView(
                    padding: const EdgeInsets.all(20),
                    children: history.map((item) {
                      return _HistoryTile(
                        item.title,
                        item.date,
                        item.points,
                        _getIcon(item.iconName),
                      );
                    }).toList(),
                  ),
          );
        },
      );
}

class _HistoryTile extends StatelessWidget {
  final String title;
  final String date;
  final String points;
  final IconData icon;
  const _HistoryTile(this.title, this.date, this.points, this.icon);
  @override
  Widget build(BuildContext context) => Card(
        elevation: 0,
        margin: const EdgeInsets.only(bottom: 12),
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: Color(0xFFE0E6EE))),
        child: ListTile(
          leading: CircleAvatar(
              backgroundColor: paleGreen,
              foregroundColor: green,
              child: Icon(icon)),
          title: Text(title,
              style: const TextStyle(fontWeight: FontWeight.w800, color: ink)),
          subtitle: Text('$date\nCompleted'),
          isThreeLine: true,
          trailing: Text(points,
              style: const TextStyle(
                  color: green, fontWeight: FontWeight.w800)),
        ),
      );
}
