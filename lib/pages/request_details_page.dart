import 'package:flutter/material.dart';
import '../database/database_service.dart';
import '../main.dart';

class RequestDetailsPage extends StatelessWidget {
  final String requestId;
  final String itemName;
  final String dateTime;
  final String status;
  final IconData icon;
  final String address;
  final String category;

  const RequestDetailsPage({
    this.requestId = '#1002',
    this.itemName = 'Mobile Phone',
    this.dateTime = '05 May 2024, 11:00 AM',
    this.status = 'Accepted',
    this.icon = Icons.phone_android,
    this.address = 'B-50, Shiv Residency, Liliya Road, Amreli',
    this.category = 'Mobile',
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final isPlaced = true;
    final isAccepted = status == 'Accepted' || status == 'Completed';
    final isCompleted = status == 'Completed';

    return Scaffold(
      appBar: AppBar(
          title: const Text('Request Details',
              style: TextStyle(fontWeight: FontWeight.w800, color: ink))),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 30),
        children: [
          Row(children: [
            CircleAvatar(
                radius: 30,
                backgroundColor: paleGreen,
                foregroundColor: green,
                child: Icon(icon, size: 30)),
            const SizedBox(width: 16),
            Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                  Text(requestId,
                      style: const TextStyle(
                          color: muted, fontWeight: FontWeight.w700)),
                  Text(itemName,
                      style: const TextStyle(
                          fontSize: 25,
                          fontWeight: FontWeight.w800,
                          color: ink)),
                  Text('Requested on $dateTime',
                      style: const TextStyle(color: muted)),
                ])),
          ]),
          const SizedBox(height: 16),
          Align(alignment: Alignment.centerLeft, child: StatusPill(status)),
          const SizedBox(height: 24),
          const Text('Tracking Status',
              style: TextStyle(
                  fontSize: 20, fontWeight: FontWeight.w800, color: ink)),
          const SizedBox(height: 12),
          _StatusStep('Request Placed', dateTime, isPlaced),
          _StatusStep('Request Accepted',
              isAccepted ? '$dateTime (Confirmed)' : '--', isAccepted),
          _StatusStep('On the Way',
              isAccepted ? 'Assigned to pickup executive' : '--', isAccepted),
          _StatusStep('Picked Up', isCompleted ? 'Completed at door' : '--',
              isCompleted),
          _StatusStep('Completed', isCompleted ? 'Points awarded' : '--',
              isCompleted),
          const SizedBox(height: 20),
          OutlinedButton(
            onPressed: status == 'Completed' || status == 'Rejected'
                ? null
                : () async {
                    await DatabaseService.instance
                        .updateRequestStatus(requestId, 'Rejected');
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                          content: Text('Request cancelled successfully.')));
                      Navigator.pop(context);
                    }
                  },
            style: OutlinedButton.styleFrom(
                foregroundColor: Colors.red,
                padding: const EdgeInsets.symmetric(vertical: 16)),
            child: const Text('CANCEL REQUEST'),
          ),
        ],
      ),
    );
  }
}

class _StatusStep extends StatelessWidget {
  final String title;
  final String time;
  final bool complete;
  const _StatusStep(this.title, this.time, this.complete);
  @override
  Widget build(BuildContext context) => Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Column(children: [
          Icon(complete ? Icons.check_circle : Icons.radio_button_unchecked, color: complete ? green : Colors.grey),
          if (title != 'Completed') Container(width: 2, height: 38, color: complete ? green : Colors.grey.shade300),
        ]),
        const SizedBox(width: 14),
        Expanded(child: Padding(padding: const EdgeInsets.only(top: 2, bottom: 16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.w800, color: ink)),
          Text(time, style: const TextStyle(color: muted)),
        ]))),
      ]);
}
