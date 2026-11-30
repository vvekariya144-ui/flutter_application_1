import 'package:flutter/material.dart';
import 'page_shell.dart';

class PickupTrackingPage extends StatelessWidget {
  const PickupTrackingPage({super.key});
  @override
  Widget build(BuildContext context) => const FeaturePage(title: 'Pickup Tracking', description: 'Follow your pickup from confirmation to completion.', icon: Icons.local_shipping_outlined, items: ['Request confirmed', 'Pickup partner assigned', 'Pickup scheduled for 12 May'], actionLabel: 'REFRESH STATUS');
}
