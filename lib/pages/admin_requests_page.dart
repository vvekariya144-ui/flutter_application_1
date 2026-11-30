import 'package:flutter/material.dart';
import '../main.dart';
import 'admin_approve_request_page.dart';
import 'admin_scaffold.dart';
import 'admin_store.dart';

class AdminRequestsPage extends StatefulWidget {
  const AdminRequestsPage({super.key});

  @override
  State<AdminRequestsPage> createState() => _AdminRequestsPageState();
}

class _AdminRequestsPageState extends State<AdminRequestsPage> {
  String filter = 'All';

  @override
  Widget build(BuildContext context) {
    return AdminScaffold(
      title: 'Pickup Requests',
      selectedIndex: 2,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back, color: ink),
        onPressed: () => Navigator.pop(context),
      ),
      bodyBuilder: (context) {
        final requests = AdminStore.instance.requests
            .where((request) => filter == 'All' || request.status == filter)
            .toList();

        return ListView(
          padding: const EdgeInsets.all(20),
          children: [
            // Filter Chips Row (matching Figma Page 25)
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => setState(() => filter = 'All'),
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color:
                            filter == 'All' ? green : const Color(0xFFF5F6F8),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        Icons.format_list_bulleted,
                        color: filter == 'All' ? Colors.white : ink,
                        size: 20,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  _FilterChipButton(
                    label: 'Pending',
                    selected: filter == 'Pending',
                    activeBgColor: const Color(0xFFFFF3E0),
                    activeFgColor: const Color(0xFFE65100),
                    onTap: () => setState(() => filter = 'Pending'),
                  ),
                  const SizedBox(width: 8),
                  _FilterChipButton(
                    label: 'Accepted',
                    selected: filter == 'Accepted',
                    activeBgColor: const Color(0xFFE8F5E9),
                    activeFgColor: const Color(0xFF2E7D32),
                    onTap: () => setState(() => filter = 'Accepted'),
                  ),
                  const SizedBox(width: 8),
                  _FilterChipButton(
                    label: 'Completed',
                    selected: filter == 'Completed',
                    activeBgColor: const Color(0xFFE0F2F1),
                    activeFgColor: const Color(0xFF00695C),
                    onTap: () => setState(() => filter = 'Completed'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Request Cards List (matching Figma Page 25)
            ...requests.map((request) => Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFEEEEEE)),
                  ),
                  child: InkWell(
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ApproveRequestPage(request: request),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              request.id,
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                color: ink,
                                fontSize: 14,
                              ),
                            ),
                            AdminStatusPill(request.status),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          request.user,
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 16,
                            color: ink,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          request.category,
                          style: const TextStyle(color: muted, fontSize: 14),
                        ),
                      ],
                    ),
                  ),
                )),
            if (requests.isEmpty)
              const Padding(
                padding: EdgeInsets.all(32),
                child: Center(
                  child: Text(
                    'No requests found.',
                    style: TextStyle(color: muted),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _FilterChipButton extends StatelessWidget {
  final String label;
  final bool selected;
  final Color activeBgColor;
  final Color activeFgColor;
  final VoidCallback onTap;

  const _FilterChipButton({
    required this.label,
    required this.selected,
    required this.activeBgColor,
    required this.activeFgColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? activeBgColor : const Color(0xFFF5F6F8),
          borderRadius: BorderRadius.circular(12),
          border: selected
              ? Border.all(color: activeFgColor.withValues(alpha: 0.4))
              : null,
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? activeFgColor : ink,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
            fontSize: 14,
          ),
        ),
      ),
    );
  }
}
