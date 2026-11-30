import 'package:flutter/material.dart';
import '../database/database_service.dart';
import '../database/app_database.dart';
import '../main.dart';
import 'verify_otp_page.dart';

class ForgotPasswordPage extends StatefulWidget {
  const ForgotPasswordPage({super.key});

  @override
  State<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends State<ForgotPasswordPage> {
  final emailController = TextEditingController();

  @override
  void dispose() {
    emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 20),
              // Container (Lock Icon)
              Container(
                width: 100,
                height: 100,
                decoration: const BoxDecoration(
                  color: paleGreen,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.lock_outline,
                  size: 48,
                  color: green,
                ),
              ),
              const SizedBox(height: 28),
              // Text ("Forgot Password?")
              const Text(
                'Forgot Password?',
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                  color: ink,
                ),
              ),
              const SizedBox(height: 8),
              // Text ("Enter email...")
              const Text(
                "Don't worry! Enter your registered email address below to receive an OTP.",
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 15, color: muted),
              ),
              const SizedBox(height: 32),
              // TextField (Email)
              const Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Email Address',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: ink,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  hintText: 'Enter your registered email',
                  prefixIcon: Icon(Icons.email_outlined, color: muted),
                ),
              ),
              const SizedBox(height: 28),
              // ElevatedButton (Send OTP)
              PrimaryButton(
                label: 'Send OTP',
                onPressed: () async {
                  final email = emailController.text.trim();
                  if (email.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                          content: Text('Please enter your email address.')),
                    );
                    return;
                  }
                  try {
                    await DatabaseService.instance.requestPasswordReset(email);
                  } on ApiException catch (error) {
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(error.message)),
                    );
                    return;
                  }
                  if (!context.mounted) return;
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => VerifyOtpPage(email: email)),
                  );
                },
              ),
              const SizedBox(height: 16),
              // TextButton (Back to Login)
              TextButton.icon(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.arrow_back, size: 18, color: green),
                label: const Text(
                  'Back to Login',
                  style: TextStyle(color: green, fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
