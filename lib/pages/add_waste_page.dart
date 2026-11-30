import 'package:flutter/material.dart';
import '../database/database_service.dart';
import 'page_shell.dart';
import '../main.dart';
import 'pickup_booking_page.dart';

class AddWastePage extends StatefulWidget {
  const AddWastePage({super.key});
  @override
  State<AddWastePage> createState() => _AddWastePageState();
}

class _AddWastePageState extends State<AddWastePage> {
  final formKey = GlobalKey<FormState>();
  final itemNameController = TextEditingController();
  final descriptionController = TextEditingController();
  String? category;

  @override
  void dispose() {
    itemNameController.dispose();
    descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
            title: const Text('Add E-Waste',
                style: TextStyle(fontWeight: FontWeight.w800, color: ink))),
        body: Form(
          key: formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
            children: [
              const Text('Fill the details about your e-waste',
                  style: TextStyle(color: muted, fontSize: 16)),
              const SizedBox(height: 26),
              const FormLabel('Select Category'),
              DropdownButtonFormField<String>(
                  initialValue: category,
                  hint: const Text('Select Category'),
                  validator: (value) =>
                      value == null ? 'Select a category' : null,
                  items: DatabaseService.instance.categories
                      .map((c) => DropdownMenuItem(
                            value: c.name,
                            child: Text(c.name),
                          ))
                      .toList(),
                  onChanged: (value) => setState(() => category = value)),
              const SizedBox(height: 18),
              const FormLabel('Item Name'),
              TextFormField(
                controller: itemNameController,
                validator: (v) => v == null || v.trim().isEmpty ? 'Required' : null,
                decoration: const InputDecoration(hintText: 'Enter item name'),
              ),
              const SizedBox(height: 18),
              const FormLabel('Description'),
              TextFormField(
                controller: descriptionController,
                maxLines: 4,
                validator: (v) => v == null || v.trim().isEmpty ? 'Required' : null,
                decoration: const InputDecoration(hintText: 'Enter description'),
              ),
              const SizedBox(height: 18),
              const FormLabel('Upload Photos'),
              InkWell(
                onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Photo picker opened.'))),
                child: Container(
                    height: 155,
                    width: 180,
                    decoration: BoxDecoration(
                        color: const Color(0xFFF8FBF8),
                        border: Border.all(
                            color: green,
                            style: BorderStyle.solid,
                            width: 1.5),
                        borderRadius: BorderRadius.circular(16)),
                    child: const Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.add, color: green, size: 42),
                          SizedBox(height: 8),
                          Text('Add Photos',
                              style: TextStyle(
                                  color: green, fontWeight: FontWeight.w800))
                        ])),
              ),
              const SizedBox(height: 44),
              PrimaryButton(
                  label: 'NEXT',
                  onPressed: () {
                    if (formKey.currentState?.validate() ?? false) {
                      Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => PickupBookingPage(
                                    category: category ?? 'Laptop',
                                    itemName: itemNameController.text.trim(),
                                    description:
                                        descriptionController.text.trim(),
                                  )));
                    }
                  }),
            ],
          ),
        ),
      );
}
