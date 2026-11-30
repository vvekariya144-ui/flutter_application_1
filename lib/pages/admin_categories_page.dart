import 'package:flutter/material.dart';
import '../main.dart';
import 'admin_edit_category_page.dart';
import 'admin_scaffold.dart';
import 'admin_store.dart';

class CategoriesPage extends StatelessWidget {
  const CategoriesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return AdminScaffold(
      title: 'Categories',
      selectedIndex: 3,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back, color: ink),
        onPressed: () => Navigator.pop(context),
      ),
      actions: [
        Container(
          margin: const EdgeInsets.only(right: 16),
          decoration: const BoxDecoration(
            color: green,
            shape: BoxShape.circle,
          ),
          child: IconButton(
            icon: const Icon(Icons.add, color: Colors.white, size: 24),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const EditCategoryPage()),
            ),
          ),
        ),
      ],
      bodyBuilder: (context) => ListView(
        padding: const EdgeInsets.all(20),
        children: [
          ...AdminStore.instance.categories.map((category) {
            IconData icon;
            switch (category.name.toLowerCase()) {
              case 'mobile phones':
                icon = Icons.smartphone;
                break;
              case 'laptops':
                icon = Icons.laptop_mac;
                break;
              case 'desktop':
                icon = Icons.desktop_windows;
                break;
              case 'battery':
                icon = Icons.battery_charging_full;
                break;
              case 'printer':
                icon = Icons.print;
                break;
              default:
                icon = Icons.more_horiz;
            }

            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFEEEEEE)),
              ),
              child: ListTile(
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => EditCategoryPage(category: category)),
                ),
                contentPadding: const EdgeInsets.all(12),
                leading: CircleAvatar(
                  radius: 24,
                  backgroundColor: paleGreen,
                  child: Icon(icon, color: green, size: 24),
                ),
                title: Text(
                  category.name,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                    color: ink,
                  ),
                ),
                subtitle: Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    category.name == 'Others'
                        ? '(${category.itemCount} Items)'
                        : '${category.itemCount} Items',
                    style: const TextStyle(color: muted, fontSize: 13),
                  ),
                ),
                trailing: const Icon(
                  Icons.chevron_right,
                  color: muted,
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}

typedef AdminCategoriesPage = CategoriesPage;
