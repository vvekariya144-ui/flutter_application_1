import 'package:flutter/material.dart';
import '../main.dart';
import 'admin_edit_profile_page.dart';
import 'admin_scaffold.dart';
import 'admin_store.dart';

class AdminProfilePage extends StatelessWidget {
  const AdminProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final store = AdminStore.instance;

    return AdminScaffold(
      title: 'Admin Profile',
      selectedIndex: 4,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back, color: ink),
        onPressed: () => Navigator.pop(context),
      ),
      bodyBuilder: (context) => ListView(
        padding: const EdgeInsets.all(24),
        children: [
          const SizedBox(height: 10),

          // Center Avatar with edit badge (Figma Page 29)
          Center(
            child: Stack(
              children: [
                Container(
                  width: 110,
                  height: 110,
                  decoration: const BoxDecoration(
                    color: paleGreen,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.person, size: 64, color: green),
                ),
                Positioned(
                  right: 4,
                  bottom: 4,
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black12,
                          blurRadius: 4,
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.edit,
                      size: 16,
                      color: green,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 36),

          // Detail Rows
          _ProfileDetailTile('Name', store.adminName),
          _ProfileDetailTile('Email', store.adminEmail),
          _ProfileDetailTile('Phone', store.adminPhone),
          const SizedBox(height: 28),

          // Primary Button: Edit Profile
          PrimaryButton(
            label: 'Edit Profile',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const AdminEditProfilePage()),
            ),
          ),
          const SizedBox(height: 16),

          // Solid RED Button: Log Out (Figma Page 29)
          SizedBox(
            width: double.infinity,
            height: 54,
            child: ElevatedButton(
              onPressed: () => Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => const LoginScreen()),
                (_) => false,
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFD32F2F),
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: const Text(
                'Log Out',
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 16,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileDetailTile extends StatelessWidget {
  final String label;
  final String value;
  const _ProfileDetailTile(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: ink,
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: muted,
            ),
          ),
        ],
      ),
    );
  }
}
