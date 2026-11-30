import 'package:flutter/material.dart';
import '../main.dart';
import 'page_shell.dart';
import 'pickup_booking_page.dart';

class WasteDetailsPage extends StatefulWidget {
  const WasteDetailsPage({super.key});
  @override
  State<WasteDetailsPage> createState() => _WasteDetailsPageState();
}

class _WasteDetailsPageState extends State<WasteDetailsPage> {
  final categoryController = TextEditingController(text: 'Laptop');
  final itemNameController = TextEditingController();
  final descriptionController = TextEditingController();
  final formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    categoryController.dispose();
    itemNameController.dispose();
    descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
            title: const Text('Waste Details',
                style: TextStyle(fontWeight: FontWeight.w800, color: ink))),
        body: Form(
          key: formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
            children: [
              const Text(
                  'Tell us about the electronic items you want to recycle.',
                  style: TextStyle(color: muted, fontSize: 16)),
              const SizedBox(height: 24),
              const FormLabel('Item Category'),
              TextFormField(
                controller: categoryController,
                validator: (v) => v == null || v.isEmpty ? 'Required' : null,
                decoration: const InputDecoration(
                    hintText: 'Laptop / Mobile / Printer'),
              ),
              const SizedBox(height: 16),
              const FormLabel('Item Name'),
              TextFormField(
                controller: itemNameController,
                validator: (v) => v == null || v.isEmpty ? 'Required' : null,
                decoration:
                    const InputDecoration(hintText: 'Enter item name'),
              ),
              const SizedBox(height: 16),
              const FormLabel('Description'),
              TextFormField(
                controller: descriptionController,
                maxLines: 3,
                validator: (v) => v == null || v.isEmpty ? 'Required' : null,
                decoration: const InputDecoration(
                    hintText: 'Enter condition and quantity'),
              ),
              const SizedBox(height: 24),
              PrimaryButton(
                label: 'NEXT',
                onPressed: () {
                  if (formKey.currentState?.validate() ?? false) {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => PickupBookingPage(
                          category: categoryController.text.trim(),
                          itemName: itemNameController.text.trim(),
                          description: descriptionController.text.trim(),
                        ),
                      ),
                    );
                  }
                },
              ),
            ],
          ),
        ),
      );
}
