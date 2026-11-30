import 'package:flutter/material.dart';
import '../database/database_service.dart';
import '../main.dart';
import 'page_shell.dart';

class AddAddressPage extends StatefulWidget {
  const AddAddressPage({super.key});

  @override
  State<AddAddressPage> createState() => _AddAddressPageState();
}

class _AddAddressPageState extends State<AddAddressPage> {
  final labelController = TextEditingController(text: 'Home');
  final streetController = TextEditingController();
  final cityController = TextEditingController(text: 'Rajkot');
  final pincodeController = TextEditingController();
  final formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    labelController.dispose();
    streetController.dispose();
    cityController.dispose();
    pincodeController.dispose();
    super.dispose();
  }

  void saveAddress() async {
    if (!(formKey.currentState?.validate() ?? false)) return;
    final label = labelController.text.trim();
    final street = streetController.text.trim();
    final city = cityController.text.trim();
    final pin = pincodeController.text.trim();

    final fullAddress = '$street, $city - $pin';
    await DatabaseService.instance.addAddress(label, fullAddress);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Address saved successfully!')),
      );
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
            title: const Text('Add Address',
                style: TextStyle(fontWeight: FontWeight.w800, color: ink))),
        body: Form(
          key: formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
            children: [
              const Center(
                child: CircleAvatar(
                  radius: 42,
                  backgroundColor: paleGreen,
                  foregroundColor: green,
                  child: Icon(Icons.add_location_alt_outlined, size: 42),
                ),
              ),
              const SizedBox(height: 22),
              const Text(
                'Add a complete address so our pickup partner can find you easily.',
                textAlign: TextAlign.center,
                style: TextStyle(color: muted, fontSize: 16),
              ),
              const SizedBox(height: 24),
              const FormLabel('Address Label'),
              TextFormField(
                controller: labelController,
                validator: (v) => v == null || v.isEmpty ? 'Required' : null,
                decoration: const InputDecoration(hintText: 'Home / Office / Other'),
              ),
              const SizedBox(height: 16),
              const FormLabel('House and Street Details'),
              TextFormField(
                controller: streetController,
                validator: (v) => v == null || v.isEmpty ? 'Required' : null,
                decoration: const InputDecoration(hintText: 'Enter street and building details'),
              ),
              const SizedBox(height: 16),
              const FormLabel('City & State'),
              TextFormField(
                controller: cityController,
                validator: (v) => v == null || v.isEmpty ? 'Required' : null,
                decoration: const InputDecoration(hintText: 'Enter city and state'),
              ),
              const SizedBox(height: 16),
              const FormLabel('PIN Code'),
              TextFormField(
                controller: pincodeController,
                keyboardType: TextInputType.number,
                validator: (v) => v == null || v.isEmpty ? 'Required' : null,
                decoration: const InputDecoration(hintText: 'Enter 6-digit PIN code'),
              ),
              const SizedBox(height: 24),
              PrimaryButton(
                label: 'SAVE ADDRESS',
                onPressed: saveAddress,
              ),
            ],
          ),
        ),
      );
}
