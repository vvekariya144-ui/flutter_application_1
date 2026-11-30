import 'package:flutter/material.dart';
import 'page_shell.dart';

class FaqPage extends StatelessWidget {
  const FaqPage({super.key});
  @override
  Widget build(BuildContext context) => const FeaturePage(title: 'Frequently Asked Questions', description: 'Learn more about accepted items, pickup, payments, and rewards.', icon: Icons.question_answer_outlined, items: ['How do I schedule a pickup?', 'Which items are accepted?', 'When do I receive my reward?'], actionLabel: 'ASK A QUESTION');
}
