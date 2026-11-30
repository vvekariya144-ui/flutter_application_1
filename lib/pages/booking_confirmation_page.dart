import 'package:flutter/material.dart';
import '../main.dart';

class BookingConfirmationPage extends StatelessWidget {
  const BookingConfirmationPage({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(28),
            child:
                Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              const CircleAvatar(
                  radius: 42,
                  backgroundColor: paleGreen,
                  foregroundColor: green,
                  child: Icon(Icons.check, size: 48)),
              const SizedBox(height: 24),
              const Text('Booking Confirmed',
                  style: TextStyle(
                      fontSize: 28, fontWeight: FontWeight.w800, color: ink)),
              const SizedBox(height: 12),
              const Text('Your pickup request has been placed successfully.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: muted, fontSize: 16)),
              const SizedBox(height: 36),
              FilledButton(
                  onPressed: () =>
                      Navigator.popUntil(context, (route) => route.isFirst),
                  style: FilledButton.styleFrom(
                      backgroundColor: green,
                      minimumSize: const Size(double.infinity, 54)),
                  child: const Text('DONE',
                      style: TextStyle(fontWeight: FontWeight.w800))),
            ]),
          ),
        ),
      );
}
