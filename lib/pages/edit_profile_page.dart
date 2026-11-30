import 'package:flutter/material.dart';
import '../database/database_service.dart';
import '../main.dart';
import 'page_shell.dart';

class EditProfilePage extends StatefulWidget {
  final String initialName;
  final String initialEmail;
  final String initialPhone;
  final ValueChanged<ProfileFormData>? onSaved;

  const EditProfilePage({
    this.initialName = '',
    this.initialEmail = '',
    this.initialPhone = '',
    this.onSaved,
    super.key,
  });

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  late final TextEditingController nameController;
  late final TextEditingController emailController;
  late final TextEditingController phoneController;
  late final TextEditingController buildingController;
  late final TextEditingController areaController;
  late final TextEditingController cityController;
  late final TextEditingController pincodeController;
  final formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    nameController = TextEditingController(text: widget.initialName);
    emailController = TextEditingController(text: widget.initialEmail);
    phoneController = TextEditingController(text: widget.initialPhone);
    buildingController = TextEditingController();
    areaController = TextEditingController();
    cityController = TextEditingController();
    pincodeController = TextEditingController();
  }

  @override
  void dispose() {
    for (final controller in [
      nameController,
      emailController,
      phoneController,
      buildingController,
      areaController,
      cityController,
      pincodeController,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  void save() async {
    if (!(formKey.currentState?.validate() ?? false)) return;
    final name = nameController.text.trim();
    final email = emailController.text.trim();
    final phone = phoneController.text.trim();
    final address = [
      buildingController.text.trim(),
      areaController.text.trim(),
      cityController.text.trim(),
      pincodeController.text.trim()
    ].where((p) => p.isNotEmpty).join(', ');

    await DatabaseService.instance.updateUserProfile(
      name: name,
      email: email,
      phone: phone,
      address: address.isNotEmpty ? address : null,
    );

    widget.onSaved?.call(ProfileFormData(
      name: name,
      email: email,
      phone: phone,
    ));
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          title: const Text('Edit Profile',
              style: TextStyle(fontWeight: FontWeight.w800)),
        ),
        body: Form(
          key: formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
            children: [
              const Text('Update your personal and pickup address details.',
                  style: TextStyle(color: muted, fontSize: 16)),
              const SizedBox(height: 24),
              _field('Full Name', nameController),
              _field('Email Address', emailController,
                  keyboardType: TextInputType.emailAddress),
              _field('Phone Number', phoneController,
                  keyboardType: TextInputType.phone),
              _field('House / Flat / Building No.', buildingController),
              _field('Street / Area / Locality', areaController),
              _field('City', cityController),
              _field('Pincode', pincodeController,
                  keyboardType: TextInputType.number),
              const SizedBox(height: 14),
              PrimaryButton(label: 'SAVE PROFILE', onPressed: save),
            ],
          ),
        ),
      );

  Widget _field(String label, TextEditingController controller,
      {TextInputType? keyboardType}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FormLabel(label),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          validator: (value) => value == null || value.trim().isEmpty
              ? 'This field is required'
              : null,
          decoration: InputDecoration(hintText: 'Enter $label'),
        ),
        const SizedBox(height: 16),
      ],
    );
  }
}

class ProfileFormData {
  final String name;
  final String email;
  final String phone;

  const ProfileFormData({
    required this.name,
    required this.email,
    required this.phone,
  });
}
