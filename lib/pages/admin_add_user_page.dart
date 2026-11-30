import 'package:flutter/material.dart';
import '../main.dart';
import 'admin_store.dart';
import 'page_shell.dart';

class AddUserPage extends StatefulWidget {
  const AddUserPage({super.key});

  @override
  State<AddUserPage> createState() => _AddUserPageState();
}

typedef AdminAddUserPage = AddUserPage;

class _AddUserPageState extends State<AddUserPage> {
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final phoneController = TextEditingController();
  final passwordController = TextEditingController();
  String accountStatus = 'Active';
  final formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: Container(
          margin: const EdgeInsets.all(8),
          decoration: const BoxDecoration(
            color: Color(0xFFF5F6F8),
            shape: BoxShape.circle,
          ),
          child: IconButton(
            icon: const Icon(Icons.arrow_back, color: ink, size: 20),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        title: const Text(
          'Add New User',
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

            // Full Name
            const FormLabel('Full Name'),
            TextFormField(
              controller: nameController,
              validator: (v) => v == null || v.isEmpty ? 'Required' : null,
              decoration: const InputDecoration(hintText: 'Enter full name'),
            ),
            const SizedBox(height: 16),

            // Email Address
            const FormLabel('Email Address'),
            TextFormField(
              controller: emailController,
              keyboardType: TextInputType.emailAddress,
              validator: (v) => v == null || v.isEmpty ? 'Required' : null,
              decoration: const InputDecoration(hintText: 'user@example.com'),
            ),
            const SizedBox(height: 16),

            // Phone Number
            const FormLabel('Phone Number'),
            TextFormField(
              controller: phoneController,
              keyboardType: TextInputType.phone,
              validator: (v) => v == null || v.isEmpty ? 'Required' : null,
              decoration: const InputDecoration(hintText: '+91 9876543210'),
            ),
            const SizedBox(height: 16),

            // Password
            const FormLabel('Password'),
            TextFormField(
              controller: passwordController,
              obscureText: true,
              validator: (v) => v == null ||
                      v.length < 8 ||
                      !RegExp(r'\d').hasMatch(v) ||
                      !RegExp(r'[^A-Za-z0-9]').hasMatch(v)
                  ? 'Use at least 8 characters, a number, and a special character'
                  : null,
              decoration: const InputDecoration(hintText: 'Enter password'),
            ),
            const SizedBox(height: 16),

            // Account Status
            const FormLabel('Account Status'),
            DropdownButtonFormField<String>(
              initialValue: accountStatus,
              decoration: const InputDecoration(),
              items: ['Active', 'Inactive']
                  .map((status) => DropdownMenuItem(
                        value: status,
                        child: Text(
                          status,
                          style: TextStyle(
                            color: status == 'Active' ? green : Colors.red,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ))
                  .toList(),
              onChanged: (val) {
                if (val != null) setState(() => accountStatus = val);
              },
            ),
            const SizedBox(height: 32),

            // Primary Button: Save User
            PrimaryButton(
              label: 'Save User',
              onPressed: () async {
                if (!(formKey.currentState?.validate() ?? false)) return;
                try {
                  await AdminStore.instance.addUser(
                    AdminUser(
                      nameController.text.trim(),
                      emailController.text.trim(),
                      phoneController.text.trim(),
                      active: accountStatus == 'Active',
                    ),
                    password: passwordController.text,
                  );
                } catch (error) {
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(error.toString())),
                  );
                  return;
                }
                if (!context.mounted) return;
                Navigator.pop(context);
              },
            ),
          ],
        ),
      ),
    );
  }
}
