import 'package:flutter/material.dart';
import '../main.dart';

class HelpSupportPage extends StatelessWidget {
  const HelpSupportPage({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
            title: const Text('Help & Support',
                style: TextStyle(fontWeight: FontWeight.w800, color: ink))),
        body: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            _ContactTile(
                Icons.phone_outlined,
                'Call Us',
                'We are available 9 AM - 6 PM',
                () => _showMessage(context, 'Calling support...')),
            _ContactTile(
                Icons.email_outlined,
                'Email Us',
                'support@ewastecore.org',
                () => _showMessage(context, 'Opening email...')),
            _ContactTile(
                Icons.chat_outlined,
                'WhatsApp Chat',
                'Chat with our support team',
                () => _showMessage(context, 'Opening WhatsApp...')),
            const SizedBox(height: 22),
            const Text('Frequently Asked Questions',
                style: TextStyle(
                    fontSize: 20, fontWeight: FontWeight.w800, color: ink)),
            const ExpansionTile(
                title: Text('How do I schedule an e-waste pickup?'),
                children: [
                  Padding(
                      padding: EdgeInsets.all(16),
                      child: Text(
                          'Add your e-waste details, choose a convenient time, and confirm your address.'))
                ]),
            const ExpansionTile(
                title: Text('What items are accepted for recycling?'),
                children: [
                  Padding(
                      padding: EdgeInsets.all(16),
                      child: Text(
                          'Mobiles, laptops, desktop computers, printers, batteries, and large appliances.'))
                ]),
            const ExpansionTile(
                title: Text('How are reward points calculated?'),
                children: [
                  Padding(
                      padding: EdgeInsets.all(16),
                      child: Text(
                          'Points are awarded after a successful pickup based on the item category.'))
                ]),
          ],
        ),
      );

  static void _showMessage(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }
}

class _ContactTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  const _ContactTile(this.icon, this.title, this.subtitle, this.onTap);
  @override
  Widget build(BuildContext context) => Card(
        elevation: 0,
        margin: const EdgeInsets.only(bottom: 12),
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: Color(0xFFE0E6EE))),
        child: ListTile(
          onTap: onTap,
          leading: CircleAvatar(
              backgroundColor: paleGreen,
              foregroundColor: green,
              child: Icon(icon)),
          title: Text(title,
              style: const TextStyle(fontWeight: FontWeight.w800, color: ink)),
          subtitle: Text(subtitle),
          trailing: const Icon(Icons.chevron_right),
        ),
      );
}
