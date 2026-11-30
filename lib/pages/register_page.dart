import 'package:flutter/material.dart';
import '../database/database_service.dart';
import '../main.dart';
import 'login_page.dart';
import 'page_shell.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final fullNameController = TextEditingController();
  final emailController = TextEditingController();
  final phoneController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();
  bool obscurePassword = true;
  bool obscureConfirm = true;
  bool acceptedTerms = true;

  @override
  void dispose() {
    fullNameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(28, 40, 28, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Text ("Create Account")
              const Text(
                'Create Account',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.w800,
                  color: ink,
                ),
              ),
              const SizedBox(height: 6),
              // Text ("Join us and make a green future")
              const Text(
                'Join us and make a green future',
                style: TextStyle(fontSize: 17, color: muted),
              ),
              const SizedBox(height: 30),
              // TextField (Full Name)
              const FormLabel('Full Name'),
              TextField(
                controller: fullNameController,
                decoration: const InputDecoration(hintText: 'Enter full name'),
              ),
              const SizedBox(height: 16),
              // TextField (Email)
              const FormLabel('Email'),
              TextField(
                controller: emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(hintText: 'Enter your email'),
              ),
              const SizedBox(height: 16),
              // TextField (Phone)
              const FormLabel('Phone Number'),
              TextField(
                controller: phoneController,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(hintText: '+91 9876543210'),
              ),
              const SizedBox(height: 16),
              // TextFields (Password)
              const FormLabel('Password'),
              TextField(
                controller: passwordController,
                obscureText: obscurePassword,
                decoration: InputDecoration(
                  hintText: 'Enter password',
                  suffixIcon: IconButton(
                    icon: Icon(
                      obscurePassword ? Icons.visibility_off : Icons.visibility,
                      color: muted,
                    ),
                    onPressed: () =>
                        setState(() => obscurePassword = !obscurePassword),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              // TextFields (Confirm Password)
              const FormLabel('Confirm Password'),
              TextField(
                controller: confirmPasswordController,
                obscureText: obscureConfirm,
                decoration: InputDecoration(
                  hintText: 'Re-enter password',
                  suffixIcon: IconButton(
                    icon: Icon(
                      obscureConfirm
                          ? Icons.visibility_off
                          : Icons.visibility,
                      color: muted,
                    ),
                    onPressed: () =>
                        setState(() => obscureConfirm = !obscureConfirm),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              // Row (Checkbox + T&C)
              Row(
                children: [
                  Checkbox(
                    value: acceptedTerms,
                    activeColor: green,
                    onChanged: (val) =>
                        setState(() => acceptedTerms = val ?? false),
                  ),
                  const Text('I agree to ', style: TextStyle(color: ink)),
                  const Text(
                    'Terms & Conditions',
                    style: TextStyle(
                      color: green,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              // ElevatedButton (REGISTER)
              PrimaryButton(
                label: 'REGISTER',
                onPressed: () async {
                  final name = fullNameController.text.trim();
                  final email = emailController.text.trim();
                  final phone = phoneController.text.trim();
                  final password = passwordController.text;
                  final confirm = confirmPasswordController.text;

                  if (name.isEmpty || email.isEmpty || phone.isEmpty || password.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Please fill all fields.')),
                    );
                    return;
                  }
                  if (password != confirm) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Passwords do not match.')),
                    );
                    return;
                  }
                  if (!acceptedTerms) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Please accept Terms & Conditions.')),
                    );
                    return;
                  }

                  final res = await DatabaseService.instance.registerUser(
                    name: name,
                    email: email,
                    phone: phone,
                    password: password,
                  );

                  if (!context.mounted) return;
                  if (res.success) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(res.message)),
                    );
                    Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(builder: (_) => const LoginPage()),
                      (_) => false,
                    );
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(res.message)),
                    );
                  }
                },
              ),
              const SizedBox(height: 16),
              // Row (Login Link)
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('Already have an account? ',
                      style: TextStyle(color: muted)),
                  GestureDetector(
                    onTap: () => Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(builder: (_) => const LoginPage()),
                    ),
                    child: const Text(
                      'Login',
                      style: TextStyle(
                        color: green,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
