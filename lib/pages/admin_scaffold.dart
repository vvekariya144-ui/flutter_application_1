import 'dart:async';

import 'package:flutter/material.dart';
import '../database/database_service.dart';
import '../main.dart';
import 'admin_categories_page.dart';
import 'admin_dashboard_page.dart';
import 'admin_profile_page.dart';
import 'admin_requests_page.dart';
import 'admin_store.dart';
import 'admin_users_page.dart';

class AdminScaffold extends StatefulWidget {
  final String title;
  final WidgetBuilder bodyBuilder;
  final int selectedIndex;
  final List<Widget>? actions;
  final Widget? leading;
  final Widget? floatingActionButton;

  const AdminScaffold({
    required this.title,
    required this.bodyBuilder,
    this.selectedIndex = 0,
    this.actions,
    this.leading,
    this.floatingActionButton,
    super.key,
  });

  @override
  State<AdminScaffold> createState() => _AdminScaffoldState();
}

class _AdminScaffoldState extends State<AdminScaffold> {
  Timer? _refreshTimer;
  bool _refreshing = false;
  String? _refreshError;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _refresh());
    _refreshTimer = Timer.periodic(
      const Duration(seconds: 10),
      (_) => _refresh(),
    );
  }

  Future<void> _refresh() async {
    if (_refreshing || !mounted) return;
    _refreshing = true;
    try {
      await DatabaseService.instance.reload();
      if (mounted && _refreshError != null) {
        setState(() => _refreshError = null);
      }
    } catch (error) {
      if (mounted && _refreshError != error.toString()) {
        setState(() => _refreshError = error.toString());
      }
    } finally {
      _refreshing = false;
    }
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: AdminStore.instance,
        builder: (context, _) => Scaffold(
          appBar: AppBar(
            leading: widget.leading,
            title: Text(
              widget.title,
              style: const TextStyle(
                fontWeight: FontWeight.w800,
                color: ink,
                fontSize: 22,
              ),
            ),
            actions: widget.actions,
            backgroundColor: Colors.white,
            elevation: 0,
          ),
          body: Column(
            children: [
              if (_refreshError != null)
                MaterialBanner(
                  content: Text('Could not sync admin data: $_refreshError'),
                  actions: [
                    TextButton(
                      onPressed: () => _refresh(),
                      child: const Text('RETRY'),
                    ),
                  ],
                ),
              Expanded(child: widget.bodyBuilder(context)),
            ],
          ),
          floatingActionButton: widget.floatingActionButton,
          bottomNavigationBar: NavigationBar(
            selectedIndex: widget.selectedIndex,
            backgroundColor: Colors.white,
            indicatorColor: paleGreen,
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.grid_view),
                selectedIcon: Icon(Icons.grid_view, color: green),
                label: 'Dashboard',
              ),
              NavigationDestination(
                icon: Icon(Icons.person_outline),
                selectedIcon: Icon(Icons.person, color: green),
                label: 'Users',
              ),
              NavigationDestination(
                icon: Icon(Icons.article_outlined),
                selectedIcon: Icon(Icons.article, color: green),
                label: 'Requests',
              ),
              NavigationDestination(
                icon: Icon(Icons.assignment_outlined),
                selectedIcon: Icon(Icons.assignment, color: green),
                label: 'Category',
              ),
              NavigationDestination(
                icon: Icon(Icons.person_outline),
                selectedIcon: Icon(Icons.person, color: green),
                label: 'Profile',
              ),
            ],
            onDestinationSelected: (index) {
              if (index == widget.selectedIndex) return;
              final pages = [
                const AdminDashboardPage(),
                const ManageUsersPage(),
                const AdminRequestsPage(),
                const CategoriesPage(),
                const AdminProfilePage(),
              ];
              Navigator.pushReplacement(
                context,
                PageRouteBuilder(
                  pageBuilder: (_, __, ___) => pages[index],
                  transitionDuration: Duration.zero,
                ),
              );
            },
          ),
        ),
      );
}

class AdminStatusPill extends StatelessWidget {
  final String status;
  const AdminStatusPill(this.status, {super.key});

  @override
  Widget build(BuildContext context) {
    Color bg;
    Color fg;

    switch (status) {
      case 'Pending':
        bg = const Color(0xFFFFF3E0);
        fg = const Color(0xFFE65100);
        break;
      case 'Accepted':
        bg = const Color(0xFFE8F5E9);
        fg = const Color(0xFF2E7D32);
        break;
      case 'Completed':
        bg = const Color(0xFFE0F2F1);
        fg = const Color(0xFF00695C);
        break;
      case 'Active':
        bg = const Color(0xFFE8F5E9);
        fg = const Color(0xFF2E7D32);
        break;
      case 'Inactive':
        bg = const Color(0xFFFFEBEE);
        fg = const Color(0xFFC62828);
        break;
      default:
        bg = paleGreen;
        fg = green;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status,
        style: TextStyle(
          color: fg,
          fontWeight: FontWeight.w700,
          fontSize: 12,
        ),
      ),
    );
  }
}
