import 'package:flutter/material.dart';
import '../database/database_service.dart';
import '../main.dart';
import 'admin_pages.dart';
import 'forgot_password_page.dart';
import 'page_shell.dart';
import 'register_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  void login() async {
    final identifier = emailController.text.trim();
    final password = passwordController.text;
    if (identifier.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter your email or phone number.')),
      );
      return;
    }

    final res = await DatabaseService.instance.login(identifier, password);
    if (!mounted) return;

    if (res.success) {
      if (res.user?.role == 'admin') {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const AdminDashboardPage()),
        );
        return;
      }
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => HomeShell(
            userEmail: res.user?.email ?? identifier,
            userName: res.user?.name ?? 'User',
          ),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(res.message)),
      );
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(28, 70, 28, 28),
            children: [
              const Center(
                  child: Icon(Icons.recycling, size: 76, color: green)),
              const SizedBox(height: 32),
              const Text('Welcome!',
                  style: TextStyle(
                      fontSize: 32, fontWeight: FontWeight.w800, color: ink)),
              const SizedBox(height: 6),
              const Text('Login to continue',
                  style: TextStyle(fontSize: 17, color: muted)),
              const SizedBox(height: 30),
              const FormLabel('Email or Phone'),
              TextField(
                controller: emailController,
                decoration:
                    const InputDecoration(hintText: 'Enter email or phone'),
              ),
              const SizedBox(height: 16),
              const FormLabel('Password'),
              TextField(
                controller: passwordController,
                obscureText: true,
                decoration:
                    const InputDecoration(hintText: 'Enter your password'),
              ),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const ForgotPasswordPage())),
                  child: const Text('Forgot Password?'),
                ),
              ),
              PrimaryButton(label: 'LOGIN', onPressed: login),
              Center(
                child: TextButton(
                  onPressed: () => Navigator.push(context,
                      MaterialPageRoute(builder: (_) => const RegisterPage())),
                  child: const Text("Don't have an account? Register"),
                ),
              ),
            ],
          ),
        ),
      );
}
