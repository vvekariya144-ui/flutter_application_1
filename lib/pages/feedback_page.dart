import 'package:flutter/material.dart';
import 'page_shell.dart';

class FeedbackPage extends StatelessWidget {
  const FeedbackPage({super.key});
  @override
  Widget build(BuildContext context) => const FeaturePage(title: 'Feedback', description: 'Tell us how we can make e-waste recycling easier for you.', icon: Icons.rate_review_outlined, items: ['Rate your pickup experience', 'Share a suggestion', 'Report a service issue'], actionLabel: 'SUBMIT FEEDBACK');
}
