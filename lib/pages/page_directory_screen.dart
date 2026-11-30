import 'package:flutter/material.dart';

import '../main.dart';
import 'admin_pages.dart';
import 'booking_confirmation_page.dart';
import 'change_password_page.dart';
import 'edit_profile_page.dart';
import 'forgot_password_page.dart';
import 'help_support_page.dart';
import 'home_page.dart';
import 'login_page.dart';
import 'notifications_page.dart';
import 'pickup_booking_page.dart';
import 'profile_page.dart';
import 'rates_page.dart';
import 'recycling_history_page.dart';
import 'register_page.dart';
import 'request_details_page.dart';
import 'requests_page.dart';
import 'reset_password_page.dart';
import 'verify_otp_page.dart';
import 'waste_details_page.dart';
import 'welcome_page.dart';
import 'add_waste_page.dart';

class PageDirectoryScreen extends StatelessWidget {
  const PageDirectoryScreen({super.key});

  static const pages = <({String title, Widget page, IconData icon})>[
    (title: 'Welcome', page: WelcomePage(), icon: Icons.waving_hand_outlined),
    (title: 'Login', page: LoginPage(), icon: Icons.login),
    (title: 'Register', page: RegisterPage(), icon: Icons.person_add_outlined),
    (
      title: 'Forgot Password',
      page: ForgotPasswordPage(),
      icon: Icons.lock_reset
    ),
    (title: 'Verify OTP', page: VerifyOtpPage(), icon: Icons.password),
    (
      title: 'Reset Password',
      page: ResetPasswordPage(),
      icon: Icons.lock_outline
    ),
    (title: 'Home', page: HomePage(), icon: Icons.home),
    (
      title: 'Waste Price Rates',
      page: RatesPage(),
      icon: Icons.currency_exchange
    ),
    (
      title: 'Add E-Waste',
      page: AddWastePage(),
      icon: Icons.add_circle_outline
    ),
    (
      title: 'Waste Details',
      page: WasteDetailsPage(),
      icon: Icons.devices_other
    ),
    (
      title: 'Pickup Booking',
      page: PickupBookingPage(),
      icon: Icons.calendar_month
    ),
    (
      title: 'Booking Confirmation',
      page: BookingConfirmationPage(),
      icon: Icons.event_available
    ),
    (title: 'Requests', page: RequestsPage(), icon: Icons.receipt_long),
    (
      title: 'Request Details',
      page: RequestDetailsPage(),
      icon: Icons.description_outlined
    ),
    (
      title: 'Recycling History',
      page: RecyclingHistoryPage(),
      icon: Icons.history
    ),
    (
      title: 'Notifications',
      page: NotificationsPage(),
      icon: Icons.notifications_outlined
    ),
    (title: 'Help & Support', page: HelpSupportPage(), icon: Icons.support_agent),
    (title: 'Profile', page: ProfilePage(), icon: Icons.person_outline),
    (title: 'Edit Profile', page: EditProfilePage(), icon: Icons.edit_outlined),
    (title: 'Change Password', page: ChangePasswordPage(), icon: Icons.key),
    (title: 'Admin Dashboard', page: AdminDashboardPage(), icon: Icons.dashboard),
    (title: 'Manage Users', page: ManageUsersPage(), icon: Icons.people_outline),
    (title: 'Add New User', page: AddUserPage(), icon: Icons.person_add),
    (title: 'Pickup Requests', page: AdminRequestsPage(), icon: Icons.receipt_long),
    (title: 'Approve Request', page: ApproveRequestPage(), icon: Icons.approval),
    (title: 'Categories', page: CategoriesPage(), icon: Icons.category),
    (title: 'Add / Edit Category', page: EditCategoryPage(), icon: Icons.edit_note),
    (title: 'Admin Profile', page: AdminProfilePage(), icon: Icons.admin_panel_settings),
    (title: 'Edit Admin Profile', page: AdminEditProfilePage(), icon: Icons.manage_accounts),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
          title: const Text('All App Pages',
              style: TextStyle(fontWeight: FontWeight.w800, color: ink))),
      body: ListView.separated(
        padding: const EdgeInsets.all(20),
        itemCount: pages.length,
        separatorBuilder: (_, __) => const SizedBox(height: 8),
        itemBuilder: (context, index) {
          final entry = pages[index];
          return ListTile(
            tileColor: const Color(0xFFF8FAFC),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            leading: CircleAvatar(
                backgroundColor: paleGreen,
                foregroundColor: green,
                child: Icon(entry.icon)),
            title: Text('${index + 1}. ${entry.title}',
                style:
                    const TextStyle(fontWeight: FontWeight.w700, color: ink)),
            trailing: const Icon(Icons.chevron_right, color: muted),
            onTap: () => Navigator.push(
                context, MaterialPageRoute(builder: (_) => entry.page)),
          );
        },
      ),
    );
  }
}
