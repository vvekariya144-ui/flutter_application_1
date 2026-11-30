import 'package:flutter/material.dart';
import '../main.dart';
import 'admin_store.dart';
import 'page_shell.dart';

class AdminEditProfilePage extends StatefulWidget {
  const AdminEditProfilePage({super.key});

  @override
  State<AdminEditProfilePage> createState() => _AdminEditProfilePageState();
}

class _AdminEditProfilePageState extends State<AdminEditProfilePage> {
  late final TextEditingController nameController;
  late final TextEditingController empIdController;
  late final TextEditingController emailController;
  final formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    final store = AdminStore.instance;
    nameController = TextEditingController(text: store.adminName);
    empIdController = TextEditingController(text: store.employeeId);
    emailController = TextEditingController(text: store.businessEmail);
  }

  @override
  void dispose() {
    nameController.dispose();
    empIdController.dispose();
    emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: ink),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Edit Profile (Admin)',
          style: TextStyle(
            fontWeight: FontWeight.w800,
            color: ink,
            fontSize: 22,
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: Form(
        key: formKey,
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            // Avatar with camera icon badge (Figma Page 30)
            Center(
              child: Stack(
                children: [
                  Container(
                    width: 100,
                    height: 100,
                    decoration: const BoxDecoration(
                      color: paleGreen,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.person, size: 56, color: green),
                  ),
                  Positioned(
                    right: 0,
                    bottom: 0,
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: const BoxDecoration(
                        color: green,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.camera_alt,
                        size: 16,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),

            // Admin Full Name
            const FormLabel('Admin Full Name'),
            TextFormField(
              controller: nameController,
              validator: (v) => v == null || v.isEmpty ? 'Required' : null,
              decoration: const InputDecoration(hintText: 'Enter full name'),
            ),
            const SizedBox(height: 16),

            // Employee ID / Serial No.
            const FormLabel('Employee ID / Serial No.'),
            TextFormField(
              controller: empIdController,
              validator: (v) => v == null || v.isEmpty ? 'Required' : null,
              decoration: const InputDecoration(hintText: 'Enter employee ID'),
            ),
            const SizedBox(height: 16),

            // Business Email Address (Non-editable)
            const FormLabel('Business Email Address (Non-editable)'),
            TextFormField(
              controller: emailController,
              readOnly: true,
              style: const TextStyle(color: muted),
              decoration: const InputDecoration(
                filled: true,
                fillColor: Color(0xFFF5F6F8),
                suffixIcon: Icon(Icons.lock_outline, color: muted, size: 20),
              ),
            ),
            const SizedBox(height: 32),

            // Primary Button: Save Admin Profile
            PrimaryButton(
              label: 'Save Admin Profile',
              onPressed: () async {
                if (!(formKey.currentState?.validate() ?? false)) return;
                try {
                  await AdminStore.instance.updateAdmin(
                    nameController.text.trim(),
                    employeeId: empIdController.text.trim(),
                  );
                } catch (error) {
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(error.toString())),
                  );
                  return;
                }
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Admin profile updated successfully!'),
                  ),
                );
                Navigator.pop(context);
              },
            ),
          ],
        ),
      ),
    );
  }
}
