import 'package:flutter/material.dart';
import '../database/database_service.dart';
import '../main.dart';
import 'rates_page.dart';
import 'recycling_history_page.dart';
import 'requests_page.dart';

class HomePage extends StatelessWidget {
  final String userName;
  const HomePage({this.userName = 'User', super.key});

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: DatabaseService.instance,
        builder: (context, _) {
          final earnings = DatabaseService.instance.userTotalEarnings.toInt();
          final user = DatabaseService.instance.currentUser;
          final display = user != null && user.name.isNotEmpty ? user.name : userName;

          return Scaffold(
            appBar: AppBar(
                title: const Text('Home',
                    style: TextStyle(fontWeight: FontWeight.w800, color: ink))),
            body: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Text('Hello, $display!',
                    style: const TextStyle(
                        fontSize: 28, fontWeight: FontWeight.w800, color: ink)),
                const Text("Let's recycle e-waste",
                    style: TextStyle(color: muted, fontSize: 17)),
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                      color: deepGreen, borderRadius: BorderRadius.circular(24)),
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Total Price',
                            style:
                                TextStyle(color: Color(0xFFB5D7B9), fontSize: 18)),
                        const SizedBox(height: 8),
                        Text('$earnings',
                            style: const TextStyle(
                                color: Colors.white,
                                fontSize: 50,
                                fontWeight: FontWeight.w800)),
                      ]),
                ),
                const SizedBox(height: 24),
                const Text('Quick Actions',
                    style: TextStyle(
                        fontSize: 21, fontWeight: FontWeight.w800, color: ink)),
                const SizedBox(height: 12),
                Row(children: [
                  _HomeAction(
                      'Add E-Waste',
                      Icons.insert_drive_file,
                      () => Navigator.push(context,
                          MaterialPageRoute(builder: (_) => const RatesPage()))),
                  _HomeAction(
                      'My Requests',
                      Icons.list_alt,
                      () => Navigator.push(context,
                          MaterialPageRoute(builder: (_) => const RequestsPage()))),
                  _HomeAction(
                      'Recycling\nHistory',
                      Icons.history,
                      () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => const RecyclingHistoryPage()))),
                ]),
              ],
            ),
          );
        },
      );
}

class _HomeAction extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback onTap;
  const _HomeAction(this.label, this.icon, this.onTap);
  @override
  Widget build(BuildContext context) => Expanded(
        child: Padding(
          padding: const EdgeInsets.only(right: 8),
          child: InkWell(
            onTap: onTap,
            child: Container(
              height: 125,
              decoration: BoxDecoration(
                border: Border.all(color: const Color(0xFFE7EBF0)),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircleAvatar(
                    backgroundColor: paleGreen,
                    foregroundColor: green,
                    child: Icon(icon),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    label,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      color: ink,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
}
