import 'package:flutter/material.dart';
import '../main.dart';
import 'admin_add_user_page.dart';
import 'admin_scaffold.dart';
import 'admin_store.dart';

class ManageUsersPage extends StatefulWidget {
  const ManageUsersPage({super.key});

  @override
  State<ManageUsersPage> createState() => _ManageUsersPageState();
}

typedef AdminUsersPage = ManageUsersPage;

class _ManageUsersPageState extends State<ManageUsersPage> {
  String query = '';

  @override
  Widget build(BuildContext context) {
    return AdminScaffold(
      title: 'Manage Users',
      selectedIndex: 1,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back, color: ink),
        onPressed: () => Navigator.pop(context),
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.search, color: ink),
          onPressed: () {},
        ),
      ],
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const AddUserPage()),
        ),
        backgroundColor: green,
        child: const Icon(Icons.add, color: Colors.white, size: 28),
      ),
      bodyBuilder: (context) {
        final users = AdminStore.instance.users
            .where((user) => '${user.name} ${user.email} ${user.phone}'
                .toLowerCase()
                .contains(query.toLowerCase()))
            .toList();

        return ListView(
          padding: const EdgeInsets.all(20),
          children: [
            // Search Bar
            TextField(
              onChanged: (value) => setState(() => query = value),
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search, color: muted),
                hintText: 'Search users...',
                hintStyle: const TextStyle(color: muted),
                filled: true,
                fillColor: const Color(0xFFF5F6F8),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 20),

            // User Cards List (matching Figma Page 23)
            ...users.map((user) => Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFEEEEEE)),
                  ),
                  child: ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const CircleAvatar(
                      radius: 22,
                      backgroundColor: paleGreen,
                      child: Icon(Icons.person, color: green),
                    ),
                    title: Text(
                      user.name,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        color: ink,
                        fontSize: 16,
                      ),
                    ),
                    subtitle: Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        '${user.email}\n${user.phone}',
                        style: const TextStyle(color: muted, fontSize: 13),
                      ),
                    ),
                    isThreeLine: true,
                    trailing: GestureDetector(
                      onTap: () async {
                        try {
                          await AdminStore.instance.toggleUser(user);
                        } catch (error) {
                          if (!context.mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(error.toString())),
                          );
                        }
                      },
                      child:
                          AdminStatusPill(user.active ? 'Active' : 'Inactive'),
                    ),
                  ),
                )),
          ],
        );
      },
    );
  }
}
