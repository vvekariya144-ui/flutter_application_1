import 'package:flutter/material.dart';
import 'page_shell.dart';

class PaymentMethodsPage extends StatelessWidget {
  const PaymentMethodsPage({super.key});
  @override
  Widget build(BuildContext context) => const FeaturePage(title: 'Payment Methods', description: 'Choose where you want to receive your recycling earnings.', icon: Icons.account_balance_wallet_outlined, items: ['Bank account', 'UPI ID', 'Cash on pickup where available'], actionLabel: 'ADD PAYMENT METHOD');
}
