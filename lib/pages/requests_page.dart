import 'package:flutter/material.dart';
import '../database/database_service.dart';
import '../main.dart';
import 'request_details_page.dart';

class RequestsPage extends StatefulWidget {
  const RequestsPage({super.key});

  @override
  State<RequestsPage> createState() => _RequestsPageState();
}

class _RequestsPageState extends State<RequestsPage> {
  String selectedFilter = 'All';

  IconData _getIcon(String category) {
    final lower = category.toLowerCase();
    if (lower.contains('laptop')) return Icons.laptop;
    if (lower.contains('phone') || lower.contains('mobile')) {
      return Icons.phone_android;
    }
    if (lower.contains('print')) return Icons.print;
    if (lower.contains('keyboard') || lower.contains('desktop')) {
      return Icons.keyboard;
    }
    return Icons.devices_other;
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: DatabaseService.instance,
        builder: (context, _) {
          final all = DatabaseService.instance.requests;
          final requests = selectedFilter == 'All'
              ? all
              : all.where((r) => r.status.toLowerCase() == selectedFilter.toLowerCase()).toList();

          return Scaffold(
            appBar: AppBar(
                title: const Text('My Requests',
                    style: TextStyle(fontWeight: FontWeight.w800, color: ink))),
            body: ListView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
              children: [
                Wrap(
                  spacing: 8,
                  children: ['All', 'Pending', 'Accepted', 'Completed'].map((filter) {
                    final isSelected = selectedFilter == filter;
                    return ChoiceChip(
                      label: Text(filter),
                      selected: isSelected,
                      selectedColor: green,
                      labelStyle: TextStyle(
                        color: isSelected ? Colors.white : ink,
                        fontWeight: FontWeight.w700,
                      ),
                      onSelected: (_) => setState(() => selectedFilter = filter),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 12),
                if (requests.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(40),
                    child: Center(
                      child: Text('No requests found.',
                          style: TextStyle(color: muted)),
                    ),
                  ),
                ...requests.map((request) {
                  final icon = _getIcon(request.category);
                  return Card(
                    elevation: 0,
                    margin: const EdgeInsets.only(bottom: 10),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                      side: const BorderSide(color: Color(0xFFE0E6EE)),
                    ),
                    child: ListTile(
                      onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => RequestDetailsPage(
                              requestId: request.id,
                              itemName: request.item,
                              dateTime: request.dateTime,
                              status: request.status,
                              icon: icon,
                              address: request.address,
                              category: request.category,
                            ),
                          )),
                      leading: CircleAvatar(
                          backgroundColor: paleGreen,
                          foregroundColor: green,
                          child: Icon(icon)),
                      title: Text(request.item,
                          style: const TextStyle(
                              fontWeight: FontWeight.w800, color: ink)),
                      subtitle: Text('Request ID: ${request.id}\n${request.dateTime}'),
                      isThreeLine: true,
                      trailing: StatusPill(request.status),
                    ),
                  );
                }),
              ],
            ),
          );
        },
      );
}
