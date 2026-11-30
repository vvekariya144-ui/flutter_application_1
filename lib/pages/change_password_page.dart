import 'package:flutter/material.dart';
import '../database/app_database.dart';
import '../database/database_service.dart';
import '../main.dart';
import 'page_shell.dart';

class ChangePasswordPage extends StatefulWidget {
  const ChangePasswordPage({super.key});

  @override
  State<ChangePasswordPage> createState() => _ChangePasswordPageState();
}

class _ChangePasswordPageState extends State<ChangePasswordPage> {
  final currentPassController = TextEditingController();
  final newPassController = TextEditingController();
  final confirmPassController = TextEditingController();
  final formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    currentPassController.dispose();
    newPassController.dispose();
    confirmPassController.dispose();
    super.dispose();
  }

  void updatePassword() async {
    if (!(formKey.currentState?.validate() ?? false)) return;
    final currentPass = currentPassController.text;
    final newPass = newPassController.text;
    final confirm = confirmPassController.text;

    if (newPass != confirm) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('New passwords do not match.')),
      );
      return;
    }

    var success = false;
    try {
      success =
          await DatabaseService.instance.changePassword(currentPass, newPass);
    } on ApiException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.message)),
      );
      return;
    }
    if (!mounted) return;
    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Password updated successfully!')),
      );
      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to update password.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
            title: const Text('Change Password',
                style: TextStyle(fontWeight: FontWeight.w800, color: ink))),
        body: Form(
          key: formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
            children: [
              const Text('Choose a new password to keep your account secure.',
                  style: TextStyle(color: muted, fontSize: 16)),
              const SizedBox(height: 24),
              const FormLabel('Current Password'),
              TextFormField(
                controller: currentPassController,
                obscureText: true,
                validator: (v) => v == null || v.isEmpty ? 'Required' : null,
                decoration:
                    const InputDecoration(hintText: 'Enter current password'),
              ),
              const SizedBox(height: 16),
              const FormLabel('New Password'),
              TextFormField(
                controller: newPassController,
                obscureText: true,
                validator: (v) => v == null || v.isEmpty ? 'Required' : null,
                decoration:
                    const InputDecoration(hintText: 'Enter new password'),
              ),
              const SizedBox(height: 16),
              const FormLabel('Confirm New Password'),
              TextFormField(
                controller: confirmPassController,
                obscureText: true,
                validator: (v) => v == null || v.isEmpty ? 'Required' : null,
                decoration:
                    const InputDecoration(hintText: 'Re-enter new password'),
              ),
              const SizedBox(height: 16),
              const Text(
                  'Password must contain:\n• At least 8 characters\n• 1 special character\n• At least 1 number',
                  style: TextStyle(color: muted, height: 1.5)),
              const SizedBox(height: 24),
              PrimaryButton(
                label: 'UPDATE PASSWORD',
                onPressed: updatePassword,
              ),
            ],
          ),
        ),
      );
}
