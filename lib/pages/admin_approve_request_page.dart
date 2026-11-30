import 'package:flutter/material.dart';
import '../main.dart';
import 'admin_scaffold.dart';
import 'admin_store.dart';

class ApproveRequestPage extends StatelessWidget {
  final AdminRequest? request;
  const ApproveRequestPage({this.request, super.key});

  @override
  Widget build(BuildContext context) {
    final selected = request ?? AdminStore.instance.requests.first;

    return Scaffold(
      appBar: AppBar(
        leading: Container(
          margin: const EdgeInsets.all(8),
          decoration: const BoxDecoration(
            color: Color(0xFFF5F6F8),
            shape: BoxShape.circle,
          ),
          child: IconButton(
            icon: const Icon(Icons.arrow_back, color: ink, size: 20),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        title: const Text(
          'Approve Request',
          style: TextStyle(
            fontWeight: FontWeight.w800,
            color: ink,
            fontSize: 22,
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // User Info Card (Figma Page 26)
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFEEEEEE)),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    const CircleAvatar(
                      radius: 22,
                      backgroundColor: paleGreen,
                      child: Icon(Icons.person_outline, color: green),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            selected.user,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: ink,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            selected.userPhone,
                            style: const TextStyle(color: muted, fontSize: 13),
                          ),
                        ],
                      ),
                    ),
                    AdminStatusPill(selected.status),
                  ],
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 12),
                  child: Divider(height: 1, color: Color(0xFFF0F0F0)),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _SubDetailCol('REQUEST ID', selected.id, ink),
                    _SubDetailCol('CATEGORY', selected.category, green),
                    _SubDetailCol('DATE & TIME', selected.dateTime, ink),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Details Specs Card
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFEEEEEE)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'ITEM SPECS',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: muted,
                  ),
                ),
                const SizedBox(height: 6),
                RichText(
                  text: const TextSpan(
                    style: TextStyle(fontSize: 15, color: ink),
                    children: [
                      TextSpan(
                        text: 'Quantity: ',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                      TextSpan(
                        text: '1 unit',
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          color: green,
                        ),
                      ),
                      TextSpan(
                        text: '| Est. Weight: ',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                      TextSpan(
                        text: '2.5 kg',
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          color: green,
                        ),
                      ),
                    ],
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 12),
                  child: Divider(height: 1, color: Color(0xFFF0F0F0)),
                ),
                const Text(
                  'PICKUP ADDRESS',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: muted,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  selected.address,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    color: ink,
                    fontSize: 14,
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 12),
                  child: Divider(height: 1, color: Color(0xFFF0F0F0)),
                ),
                const Text(
                  'NOTE / DESCRIPTION',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: muted,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  selected.note,
                  style: const TextStyle(
                    fontStyle: FontStyle.italic,
                    color: ink,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Uploaded Photos Section (Figma Page 26)
          const Text(
            'Uploaded Photos',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: ink,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Container(
                  height: 100,
                  decoration: BoxDecoration(
                    color: paleGreen,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.laptop_mac, size: 36, color: green),
                      SizedBox(height: 6),
                      Text(
                        'Photo 1',
                        style: TextStyle(
                          color: green,
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Container(
                  height: 100,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF5F6F8),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.insert_photo_outlined, size: 36, color: muted),
                      SizedBox(height: 6),
                      Text(
                        'Photo 2',
                        style: TextStyle(
                          color: muted,
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 28),

          // Action Buttons Row (Figma Page 26)
          if (selected.status == 'Pending')
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () async {
                      try {
                        await AdminStore.instance
                            .updateRequest(selected, 'Rejected');
                      } catch (error) {
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(error.toString())),
                        );
                        return;
                      }
                      if (!context.mounted) return;
                      Navigator.pop(context);
                    },
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      side: const BorderSide(color: Color(0xFFFFCDD2)),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: const Text(
                      'REJECT',
                      style: TextStyle(
                        color: Colors.red,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: PrimaryButton(
                    label: 'APPROVE REQUEST',
                    onPressed: () async {
                      try {
                        await AdminStore.instance
                            .updateRequest(selected, 'Accepted');
                      } catch (error) {
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(error.toString())),
                        );
                        return;
                      }
                      if (!context.mounted) return;
                      Navigator.pop(context);
                    },
                  ),
                ),
              ],
            ),
          if (selected.status == 'Accepted')
            PrimaryButton(
              label: 'MARK AS COMPLETED',
              onPressed: () async {
                try {
                  await AdminStore.instance
                      .updateRequest(selected, 'Completed');
                } catch (error) {
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(error.toString())),
                  );
                  return;
                }
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Request marked as completed.')),
                );
                Navigator.pop(context);
              },
            ),
        ],
      ),
    );
  }
}

typedef AdminApproveRequestPage = ApproveRequestPage;

class _SubDetailCol extends StatelessWidget {
  final String label;
  final String value;
  final Color valColor;
  const _SubDetailCol(this.label, this.value, this.valColor);

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 10,
              color: muted,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              color: valColor,
              fontWeight: FontWeight.w800,
              fontSize: 13,
            ),
          ),
        ],
      );
}
