import 'package:flutter/material.dart';
import '../database/database_service.dart';
import '../main.dart';
import 'change_password_page.dart';
import 'edit_profile_page.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: DatabaseService.instance,
        builder: (context, _) {
          final user = DatabaseService.instance.currentUser;
          final displayName =
              user != null && user.name.isNotEmpty ? user.name : 'DHYEY PATEL';
          final displayEmail =
              user != null && user.email.isNotEmpty ? user.email : 'dhyeypatel@gmail.com';
          final displayPhone = user?.phone ?? '';

          return Scaffold(
            body: Column(children: [
              Container(
                height: 300,
                width: double.infinity,
                color: green,
                padding: const EdgeInsets.only(top: 55),
                child: Column(children: [
                  const CircleAvatar(
                      radius: 48,
                      backgroundColor: paleGreen,
                      foregroundColor: green,
                      child: Icon(Icons.person, size: 54)),
                  const SizedBox(height: 18),
                  Text(displayName.toUpperCase(),
                      style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w800,
                          color: Colors.white)),
                  const SizedBox(height: 6),
                  Text(displayEmail,
                      style:
                          const TextStyle(color: Colors.white70, fontSize: 17)),
                ]),
              ),
              Expanded(
                  child: ListView(children: [
                _ProfileAction(
                    Icons.edit_outlined,
                    'Edit Profile',
                    () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => EditProfilePage(
                                  initialName: displayName,
                                  initialEmail: displayEmail,
                                  initialPhone: displayPhone,
                                  onSaved: (data) async {
                                    await DatabaseService.instance.updateUserProfile(
                                      name: data.name,
                                      email: data.email,
                                      phone: data.phone,
                                    );
                                  },
                                )))),
                _ProfileAction(
                    Icons.lock_outline,
                    'Change Password',
                    () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const ChangePasswordPage()))),
                _ProfileAction(
                    Icons.logout,
                    'Logout',
                    () => Navigator.popUntil(
                        context, (route) => route.isFirst)),
              ])),
            ]),
          );
        },
      );
}

class _ProfileAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _ProfileAction(this.icon, this.label, this.onTap);
  @override
  Widget build(BuildContext context) => ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 28, vertical: 8),
        leading: Icon(icon, size: 28, color: const Color(0xFF354052)),
        title: Text(label,
            style: const TextStyle(
                fontSize: 20, fontWeight: FontWeight.w800, color: ink)),
        trailing:
            const Icon(Icons.chevron_right, color: Color(0xFF9CA6B5), size: 30),
      );
}
