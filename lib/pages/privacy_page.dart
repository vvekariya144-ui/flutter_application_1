import 'package:flutter/material.dart';
import 'page_shell.dart';

class PrivacyPage extends StatelessWidget {
  const PrivacyPage({super.key});
  @override
  Widget build(BuildContext context) => const FeaturePage(title: 'Privacy Policy', description: 'Learn how we collect, use, and protect your personal information.', icon: Icons.privacy_tip_outlined, items: ['Information we collect', 'How information is used', 'Your privacy choices'], actionLabel: 'CLOSE');
}
