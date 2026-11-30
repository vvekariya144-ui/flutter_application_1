import 'package:flutter/material.dart';
import 'page_shell.dart';

class WelcomePage extends StatelessWidget {
  const WelcomePage({super.key});
  @override
  Widget build(BuildContext context) => const FeaturePage(title: 'Welcome', description: 'Recycle smart, save Earth, and earn rewards with responsible e-waste collection.', icon: Icons.recycling, items: ['Free doorstep pickup', 'Transparent waste rates', 'Responsible recycling'], actionLabel: 'GET STARTED');
}
