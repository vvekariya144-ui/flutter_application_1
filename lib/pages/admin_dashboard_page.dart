import 'package:flutter/material.dart';
import '../main.dart';
import 'admin_approve_request_page.dart';
import 'admin_requests_page.dart';
import 'admin_scaffold.dart';
import 'admin_store.dart';

class AdminDashboardPage extends StatelessWidget {
  const AdminDashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    final store = AdminStore.instance;
    return AdminScaffold(
      title: 'Dashboard',
      leading: IconButton(
        icon: const Icon(Icons.menu, color: ink),
        onPressed: () {},
      ),
      bodyBuilder: (context) => ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // Sub-greeting
          Text(
            'Hello, ${store.adminName.contains(" ") ? store.adminName.split(" ").first : store.adminName}',
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w800,
              color: ink,
            ),
          ),
          const SizedBox(height: 20),

          // Grid Metric Cards (matching Figma Page 22)
          Row(
            children: [
              Expanded(
                child: _FigmaMetricCard(
                  label: 'Total Users',
                  value: store.users.length.toString(),
                  icon: Icons.person_outline,
                  iconBgColor: paleGreen,
                  iconColor: green,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _FigmaMetricCard(
                  label: 'Pickup Requests',
                  value: store.requests.length.toString(),
                  icon: Icons.delete_outline,
                  iconBgColor: paleGreen,
                  iconColor: green,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _FigmaMetricCard(
                  label: 'Total E-Waste',
                  value:
                      '${(store.requests.length * 2.5).toStringAsFixed(0)} kg',
                  icon: Icons.check_box_outline_blank,
                  iconBgColor: const Color(0xFFE8EAF6),
                  iconColor: const Color(0xFF3F51B5),
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(child: SizedBox()),
            ],
          ),
          const SizedBox(height: 28),

          // Section Header: Pickup Requests (Recent) + View All
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              RichText(
                text: const TextSpan(
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: ink,
                  ),
                  children: [
                    TextSpan(text: 'Pickup Requests '),
                    TextSpan(
                      text: '(Recent)',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: muted,
                      ),
                    ),
                  ],
                ),
              ),
              TextButton(
                onPressed: () {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const AdminRequestsPage(),
                    ),
                  );
                },
                child: const Text(
                  'View All',
                  style: TextStyle(
                    color: green,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),

          // Container wrapping recent requests list
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFEEEEEE)),
            ),
            child: Column(
              children: store.requests.take(4).map((request) {
                return Column(
                  children: [
                    ListTile(
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ApproveRequestPage(request: request),
                        ),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      title: Text(
                        request.user,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 15,
                          color: ink,
                        ),
                      ),
                      subtitle: Text(
                        request.category,
                        style: const TextStyle(color: muted, fontSize: 13),
                      ),
                      trailing: AdminStatusPill(request.status),
                    ),
                    if (request != store.requests.take(4).last)
                      const Divider(height: 1, color: Color(0xFFF0F0F0)),
                  ],
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}

class _FigmaMetricCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color iconBgColor;
  final Color iconColor;

  const _FigmaMetricCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.iconBgColor,
    required this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFEEEEEE)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: iconBgColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: iconColor, size: 24),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  label,
                  style: const TextStyle(
                    color: muted,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: const TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.w800,
              color: ink,
            ),
          ),
        ],
      ),
    );
  }
}
