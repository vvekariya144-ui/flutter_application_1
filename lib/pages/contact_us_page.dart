import 'package:flutter/material.dart';
import 'page_shell.dart';

class ContactUsPage extends StatelessWidget {
  const ContactUsPage({super.key});
  @override
  Widget build(BuildContext context) => const FeaturePage(title: 'Contact Us', description: 'Our team is happy to help with your recycling journey.', icon: Icons.contact_support_outlined, items: ['Call: +91 1800 123 4567', 'Email: support@ewastecore.org', 'Chat with us on WhatsApp'], actionLabel: 'START CHAT');
}
