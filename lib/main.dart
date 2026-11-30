import 'package:flutter/material.dart';

import 'pages/change_password_page.dart';
import 'pages/edit_profile_page.dart';
import 'pages/forgot_password_page.dart';
import 'pages/register_page.dart';
import 'pages/rates_page.dart';
import 'pages/notifications_page.dart';
import 'pages/recycling_history_page.dart';
import 'pages/admin_pages.dart';

import 'database/database_service.dart';

const green = Color(0xFF287D32);
const deepGreen = Color(0xFF155D20);
const ink = Color(0xFF151C2E);
const muted = Color(0xFF718096);
const paleGreen = Color(0xFFEAF5EC);

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await DatabaseService.instance.init();
  runApp(const EWasteApp());
}

class EWasteApp extends StatelessWidget {
  const EWasteApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'E-Waste Collection',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: green),
        scaffoldBackgroundColor: Colors.white,
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: const Color(0xFFF9FAFC),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        ),
      ),
      home: const OnboardingScreen(),
    );
  }
}

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});
  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  static const slides = [
    ('E-Waste\nCollection', 'Recycle Smart, Save Earth', Icons.recycling),
    (
      'Recycle Your\nE-Waste',
      'Dispose of electronic items responsibly.',
      Icons.devices_other
    ),
    (
      'Schedule a\nPickup',
      'Book a free pickup from your location.',
      Icons.calendar_month
    ),
    (
      'Earn Rewards,\nSave Planet',
      'Earn points for every successful recycle.',
      Icons.stars
    ),
  ];
  int page = 0;

  void next() {
    if (page == slides.length - 1) {
      Navigator.pushReplacement(
          context, MaterialPageRoute(builder: (_) => const LoginScreen()));
    } else {
      setState(() => page++);
    }
  }

  @override
  Widget build(BuildContext context) {
    final slide = slides[page];
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            children: [
              Align(
                  alignment: Alignment.topRight,
                  child: TextButton(
                      onPressed: () => Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                              builder: (_) => const LoginScreen())),
                      child: const Text('SKIP'))),
              const Spacer(),
              Icon(slide.$3, size: 142, color: green),
              const SizedBox(height: 48),
              Text(slide.$1,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      fontSize: 40, fontWeight: FontWeight.w800)),
              const SizedBox(height: 24),
              Text(slide.$2,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 18, color: muted)),
              const Spacer(),
              Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(
                      slides.length,
                      (i) => AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          margin: const EdgeInsets.all(4),
                          height: 8,
                          width: i == page ? 36 : 24,
                          decoration: BoxDecoration(
                              color: i == page ? green : Colors.black12,
                              borderRadius: BorderRadius.circular(8))))),
              const SizedBox(height: 28),
              PrimaryButton(
                  label: page == slides.length - 1 ? 'GET STARTED' : 'NEXT',
                  onPressed: next),
            ],
          ),
        ),
      ),
    );
  }
}

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final identifierController = TextEditingController();
  final passwordController = TextEditingController();

  @override
  void dispose() {
    identifierController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  String get displayName {
    final value = identifierController.text.trim();
    if (value.isEmpty) return 'User';
    final raw = value.contains('@') ? value.split('@').first : value;
    return raw
        .replaceAll(RegExp(r'[._-]+'), ' ')
        .split(' ')
        .where((part) => part.isNotEmpty)
        .map((part) =>
            '${part[0].toUpperCase()}${part.substring(1).toLowerCase()}')
        .join(' ');
  }

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      title: 'Welcome!',
      subtitle: 'Login to continue',
      children: [
        const FieldLabel('Email or Phone'),
        TextField(
            controller: identifierController,
            keyboardType: TextInputType.emailAddress,
            decoration:
                const InputDecoration(hintText: 'Enter email or phone')),
        const SizedBox(height: 16),
        const FieldLabel('Password'),
        TextField(
            controller: passwordController,
            obscureText: true,
            decoration: const InputDecoration(hintText: 'Enter your password')),
        Align(
            alignment: Alignment.centerRight,
            child: TextButton(
                onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => const ForgotPasswordPage())),
                child: const Text('Forgot Password?'))),
        PrimaryButton(
            label: 'LOGIN',
            onPressed: () async {
              final identifier = identifierController.text.trim();
              final password = passwordController.text;
              if (identifier.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                    content: Text('Enter your email or phone number.')));
                return;
              }
              final res = await DatabaseService.instance.login(identifier, password);
              if (!context.mounted) return;

              if (res.success) {
                if (res.user?.role == 'admin') {
                  Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const AdminDashboardPage()));
                  return;
                }
                Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                        builder: (_) => HomeShell(
                            userName: res.user?.name ?? displayName,
                            userEmail: res.user?.email ??
                                (identifier.contains('@')
                                    ? identifier
                                    : 'Phone: $identifier'))));
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(res.message)),
                );
              }
            }),
        Center(
            child: TextButton(
                onPressed: () => Navigator.push(context,
                    MaterialPageRoute(builder: (_) => const RegisterPage())),
                child: const Text("Don't have an account? Register"))),
      ],
    );
  }
}


class AuthScaffold extends StatelessWidget {
  final String title;
  final String subtitle;
  final List<Widget> children;
  const AuthScaffold(
      {required this.title,
      required this.subtitle,
      required this.children,
      super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(28, 70, 28, 28),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Center(
                  child: Icon(Icons.recycling, size: 76, color: green)),
              const SizedBox(height: 28),
              Text(title,
                  style: const TextStyle(
                      fontSize: 32, fontWeight: FontWeight.w800, color: ink)),
              const SizedBox(height: 6),
              Text(subtitle,
                  style: const TextStyle(fontSize: 17, color: muted)),
              const SizedBox(height: 30),
              ...children,
            ]),
          ),
        ),
      );
}

class HomeShell extends StatefulWidget {
  final String userName;
  final String userEmail;
  const HomeShell(
      {this.userName = 'User', this.userEmail = 'user@example.com', super.key});
  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int index = 0;
  @override
  Widget build(BuildContext context) => Scaffold(
        body: [
          HomeScreen(userName: widget.userName),
          const RequestsScreen(),
          const ContactScreen(),
          ProfileScreen(userName: widget.userName, userEmail: widget.userEmail),
        ][index],
        floatingActionButton: FloatingActionButton(
          backgroundColor: deepGreen,
          foregroundColor: Colors.white,
          onPressed: () => Navigator.push(
              context, MaterialPageRoute(builder: (_) => const RatesPage())),
          child: const Icon(Icons.add, size: 34),
        ),
        floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
        bottomNavigationBar: BottomAppBar(
          shape: const CircularNotchedRectangle(),
          notchMargin: 8,
          height: 76,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _NavItem(
                  icon: Icons.home,
                  label: 'Home',
                  selected: index == 0,
                  onTap: () => setState(() => index = 0)),
              _NavItem(
                  icon: Icons.receipt_long,
                  label: 'Requests',
                  selected: index == 1,
                  onTap: () => setState(() => index = 1)),
              const SizedBox(width: 52),
              _NavItem(
                  icon: Icons.support_agent,
                  label: 'Contact Us',
                  selected: index == 2,
                  onTap: () => setState(() => index = 2)),
              _NavItem(
                  icon: Icons.person_outline,
                  label: 'Profile',
                  selected: index == 3,
                  onTap: () => setState(() => index = 3)),
            ],
          ),
        ),
      );
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _NavItem(
      {required this.icon,
      required this.label,
      required this.selected,
      required this.onTap});
  @override
  Widget build(BuildContext context) => InkWell(
        onTap: onTap,
        child: SizedBox(
          width: 62,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: selected ? green : const Color(0xFF9CA6B5)),
              Text(label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: selected ? green : const Color(0xFF9CA6B5))),
            ],
          ),
        ),
      );
}

class HomeScreen extends StatelessWidget {
  final String userName;
  const HomeScreen({this.userName = 'User', super.key});
  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: DatabaseService.instance,
        builder: (context, _) {
          final earnings = DatabaseService.instance.userTotalEarnings.toInt();
          final recentReqs = DatabaseService.instance.requests.take(2).toList();
          final user = DatabaseService.instance.currentUser;
          final display = user != null && user.name.isNotEmpty ? user.name : userName;

          return SafeArea(
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Text('Hello, $display!',
                    style: const TextStyle(
                        fontSize: 28, fontWeight: FontWeight.w800, color: ink)),
                const Text("Let's recycle e-waste",
                    style: TextStyle(color: muted, fontSize: 17)),
                Align(
                    alignment: Alignment.topRight,
                    child: IconButton(
                        onPressed: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => const NotificationsPage())),
                        icon: const Icon(Icons.notifications_none, size: 30))),
                const SizedBox(height: 22),
                Container(
                  height: 182,
                  padding: const EdgeInsets.fromLTRB(34, 28, 24, 24),
                  decoration: BoxDecoration(
                      color: deepGreen, borderRadius: BorderRadius.circular(24)),
                  child: Stack(children: [
                    Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      const Text('Total Price',
                          style: TextStyle(color: Color(0xFFB5D7B9), fontSize: 18)),
                      const SizedBox(height: 8),
                      Text('$earnings',
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 54,
                              fontWeight: FontWeight.w800))
                    ]),
                    const Positioned(
                        right: 0,
                        top: 5,
                        child: Icon(Icons.monetization_on_outlined,
                            color: Color(0xFFF0B900), size: 92)),
                  ]),
                ),
                const SizedBox(height: 24),
                const Text('Quick Actions',
                    style: TextStyle(
                        fontSize: 21, fontWeight: FontWeight.w800, color: ink)),
                const SizedBox(height: 12),
                Row(children: [
                  _QuickAction(
                      icon: Icons.insert_drive_file,
                      label: 'Add E-Waste',
                      onTap: () => Navigator.push(context,
                          MaterialPageRoute(builder: (_) => const RatesPage()))),
                  _QuickAction(
                      icon: Icons.list_alt,
                      label: 'My Requests',
                      onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => const RequestsScreen()))),
                  _QuickAction(
                      icon: Icons.history,
                      label: 'Recycling\nHistory',
                      onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => const RecyclingHistoryPage()))),
                ]),
                const SizedBox(height: 28),
                const Text('Recent Requests',
                    style: TextStyle(
                        fontSize: 21, fontWeight: FontWeight.w800, color: ink)),
                Container(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    decoration: BoxDecoration(
                        border: Border.all(color: const Color(0xFFE7EBF0)),
                        borderRadius: BorderRadius.circular(22)),
                    child: Column(
                      children: recentReqs.isEmpty
                          ? const [
                              Padding(
                                padding: EdgeInsets.all(16),
                                child: Text('No requests yet.',
                                    style: TextStyle(color: muted)),
                              )
                            ]
                          : recentReqs.map((r) {
                              final icon = r.category.toLowerCase().contains('phone') ||
                                      r.category.toLowerCase().contains('mobile')
                                  ? Icons.phone_android
                                  : r.category.toLowerCase().contains('laptop')
                                      ? Icons.laptop
                                      : r.category.toLowerCase().contains('desktop')
                                          ? Icons.desktop_windows
                                          : Icons.devices_other;
                              return RequestCard(
                                title: r.item,
                                date: 'Pickup on ${r.dateTime}',
                                status: r.status,
                                icon: icon,
                                onTap: () => Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => RequestInfoScreen(
                                      requestId: r.id,
                                      itemName: r.item,
                                      dateTime: r.dateTime,
                                      status: r.status,
                                      category: r.category,
                                    ),
                                  ),
                                ),
                              );
                            }).toList(),
                    )),
              ],
            ),
          );
        },
      );
}

class _QuickAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _QuickAction(
      {required this.icon, required this.label, required this.onTap});
  @override
  Widget build(BuildContext context) => Expanded(
        child: Padding(
          padding: const EdgeInsets.only(right: 10),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(20),
            child: Container(
              height: 134,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                  border: Border.all(color: const Color(0xFFE7EBF0)),
                  borderRadius: BorderRadius.circular(20)),
              child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircleAvatar(
                        backgroundColor: paleGreen,
                        foregroundColor: green,
                        child: Icon(icon)),
                    const SizedBox(height: 10),
                    Text(label,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                            fontWeight: FontWeight.w700, color: ink))
                  ]),
            ),
          ),
        ),
      );
}

class RequestsScreen extends StatelessWidget {
  const RequestsScreen({super.key});
  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: DatabaseService.instance,
        builder: (context, _) {
          final requests = DatabaseService.instance.requests;
          return Scaffold(
            appBar: AppBar(title: const Text('My Requests')),
            body: requests.isEmpty
                ? const Center(
                    child: Text('No requests found.',
                        style: TextStyle(color: muted)),
                  )
                : ListView(
                    padding: const EdgeInsets.all(20),
                    children: requests.map((r) {
                      final icon = r.category.toLowerCase().contains('phone') ||
                              r.category.toLowerCase().contains('mobile')
                          ? Icons.phone_android
                          : r.category.toLowerCase().contains('laptop')
                              ? Icons.laptop
                              : r.category.toLowerCase().contains('desktop')
                                  ? Icons.desktop_windows
                                  : Icons.devices_other;
                      return RequestCard(
                        title: r.item,
                        date: r.dateTime,
                        status: r.status,
                        icon: icon,
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => RequestInfoScreen(
                              requestId: r.id,
                              itemName: r.item,
                              dateTime: r.dateTime,
                              status: r.status,
                              category: r.category,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
          );
        },
      );
}

class RequestInfoScreen extends StatelessWidget {
  final String requestId;
  final String itemName;
  final String dateTime;
  final String status;
  final String category;
  const RequestInfoScreen(
      {required this.requestId,
      required this.itemName,
      required this.dateTime,
      required this.status,
      required this.category,
      super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
      appBar: AppBar(title: const Text('Request Details')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text('Request ID: $requestId',
              style:
                  const TextStyle(color: muted, fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          Text(itemName,
              style: const TextStyle(
                  fontSize: 28, fontWeight: FontWeight.w800, color: ink)),
          const SizedBox(height: 8),
          Text('Requested on $dateTime', style: const TextStyle(color: muted)),
          const SizedBox(height: 16),
          Align(alignment: Alignment.centerLeft, child: StatusPill(status)),
          const SizedBox(height: 22),
          _DetailRow('Category', category),
          _DetailRow('Pickup Schedule', dateTime),
          const _DetailRow(
              'Pickup Address', 'B-50, Shiv Residency, Liliya Road, Amreli'),
          const _DetailRow('Tracking Status',
              'Request placed → Accepted → On the way → Picked up'),
        ],
      ));
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;
  const _DetailRow(this.label, this.value);
  @override
  Widget build(BuildContext context) => Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label,
            style: const TextStyle(
                color: muted, fontSize: 13, fontWeight: FontWeight.w700)),
        const SizedBox(height: 6),
        Text(value, style: const TextStyle(color: ink, fontSize: 16)),
      ]));
}

class ContactScreen extends StatelessWidget {
  const ContactScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
      appBar: AppBar(title: const Text('Help & Support')),
      body: ListView(padding: const EdgeInsets.all(20), children: const [
        ContactTile(Icons.phone_outlined, 'Call Us', '9 AM - 6 PM'),
        ContactTile(Icons.email_outlined, 'Email Us', 'support@ewastecore.org'),
        ContactTile(
            Icons.chat_outlined, 'WhatsApp Chat', 'Chat with our support team'),
      ]));
}

class ProfileScreen extends StatefulWidget {
  final String userName;
  final String userEmail;
  const ProfileScreen(
      {this.userName = 'User', this.userEmail = 'user@example.com', super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late String userName;
  late String userEmail;

  @override
  void initState() {
    super.initState();
    userName = widget.userName;
    userEmail = widget.userEmail;
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        body: Column(children: [
          Container(
              height: 300,
              width: double.infinity,
              color: green,
              padding: const EdgeInsets.only(top: 54),
              child: Column(children: [
                const CircleAvatar(
                    radius: 48,
                    backgroundColor: paleGreen,
                    foregroundColor: green,
                    child: Icon(Icons.person, size: 54)),
                const SizedBox(height: 18),
                Text(userName.toUpperCase(),
                    style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                        color: Colors.white)),
                const SizedBox(height: 6),
                Text(userEmail,
                    style:
                        const TextStyle(color: Colors.white70, fontSize: 17)),
              ])),
          Expanded(
              child: ListView(children: [
            ProfileTile(Icons.edit_outlined, 'Edit Profile',
                onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => EditProfilePage(
                              initialName: userName,
                              initialEmail: userEmail.startsWith('Phone: ')
                                  ? ''
                                  : userEmail,
                              initialPhone: userEmail.startsWith('Phone: ')
                                  ? userEmail.substring(7)
                                  : '',
                              onSaved: (data) async {
                                await DatabaseService.instance.updateUserProfile(
                                  name: data.name,
                                  email: data.email,
                                  phone: data.phone,
                                );
                                setState(() {
                                  userName = data.name;
                                  userEmail = data.email.isNotEmpty
                                      ? data.email
                                      : 'Phone: ${data.phone}';
                                });
                              },
                            )))),
            ProfileTile(Icons.lock_outline, 'Change Password',
                onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => const ChangePasswordPage()))),
            ProfileTile(Icons.logout, 'Logout',
                onTap: () => Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(builder: (_) => const LoginScreen()),
                    (_) => false)),
          ])),
        ]),
      );
}

class RequestCard extends StatelessWidget {
  final String title;
  final String date;
  final String status;
  final IconData icon;
  final VoidCallback? onTap;
  const RequestCard(
      {required this.title,
      required this.date,
      required this.status,
      required this.icon,
      this.onTap,
      super.key});
  @override
  Widget build(BuildContext context) => ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(vertical: 8),
        leading: CircleAvatar(
            backgroundColor: paleGreen,
            foregroundColor: green,
            child: Icon(icon)),
        title: Text(title,
            style: const TextStyle(fontWeight: FontWeight.w800, color: ink)),
        subtitle: Text(date),
        trailing: StatusPill(status),
      );
}

class StatusPill extends StatelessWidget {
  final String text;
  const StatusPill(this.text, {super.key});
  @override
  Widget build(BuildContext context) => Chip(
      label: Text(text),
      backgroundColor: text == 'Pending' ? const Color(0xFFFFF2DE) : paleGreen);
}

class ContactTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  const ContactTile(this.icon, this.title, this.subtitle, {super.key});
  @override
  Widget build(BuildContext context) => ListTile(
      leading: CircleAvatar(
          backgroundColor: paleGreen,
          foregroundColor: green,
          child: Icon(icon)),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
      subtitle: Text(subtitle));
}

class ProfileTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback? onTap;
  const ProfileTile(this.icon, this.title, {this.onTap, super.key});
  @override
  Widget build(BuildContext context) => ListTile(
      onTap: onTap,
      leading: CircleAvatar(
          backgroundColor: paleGreen,
          foregroundColor: green,
          child: Icon(icon)),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
      trailing: const Icon(Icons.chevron_right));
}

class FieldLabel extends StatelessWidget {
  final String text;
  const FieldLabel(this.text, {super.key});
  @override
  Widget build(BuildContext context) => Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(text,
          style: const TextStyle(fontWeight: FontWeight.w700, color: ink)));
}

class PrimaryButton extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;
  const PrimaryButton(
      {required this.label, required this.onPressed, super.key});
  @override
  Widget build(BuildContext context) => SizedBox(
      width: double.infinity,
      child: FilledButton(
          onPressed: onPressed,
          style: FilledButton.styleFrom(
              backgroundColor: green,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14))),
          child: Text(label,
              style: const TextStyle(fontWeight: FontWeight.w800))));
}
