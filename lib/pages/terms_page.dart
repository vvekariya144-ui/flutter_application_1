import 'package:flutter/material.dart';
import 'page_shell.dart';

class TermsPage extends StatelessWidget {
  const TermsPage({super.key});
  @override
  Widget build(BuildContext context) => const FeaturePage(title: 'Terms & Conditions', description: 'Please review the terms that govern use of the e-waste collection service.', icon: Icons.gavel_outlined, items: ['Pickup eligibility and access', 'Item acceptance and valuation', 'User responsibilities'], actionLabel: 'I UNDERSTAND');
}
