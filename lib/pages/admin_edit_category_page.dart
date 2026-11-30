import 'package:flutter/material.dart';
import '../main.dart';
import 'admin_store.dart';
import 'page_shell.dart';

class EditCategoryPage extends StatefulWidget {
  final WasteCategory? category;
  const EditCategoryPage({this.category, super.key});

  @override
  State<EditCategoryPage> createState() => _EditCategoryPageState();
}

typedef AdminEditCategoryPage = EditCategoryPage;

class _EditCategoryPageState extends State<EditCategoryPage> {
  late final TextEditingController nameController;
  late final TextEditingController rateController;
  late final TextEditingController descriptionController;
  late String unitType;
  final formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    nameController =
        TextEditingController(text: widget.category?.name ?? 'Mobile Phones');
    rateController = TextEditingController(
        text: widget.category != null
            ? widget.category!.rate.toInt().toString()
            : '50');
    descriptionController = TextEditingController(
      text: widget.category?.description ??
          'Applicable for smartphones, keypad phones, and handheld mobile devices.',
    );
    unitType = widget.category?.unit ?? 'per piece';
  }

  @override
  void dispose() {
    nameController.dispose();
    rateController.dispose();
    descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.category != null;

    return Scaffold(
      appBar: AppBar(
        leading: Container(
          margin: const EdgeInsets.all(8),
          decoration: const BoxDecoration(
            color: Color(0xFFF5F6F8),
            shape: BoxShape.circle,
          ),
          child: IconButton(
            icon: const Icon(Icons.arrow_back, color: ink, size: 20),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        title: Text(
          isEditing ? 'Edit Category' : 'Add Category',
          style: const TextStyle(
            fontWeight: FontWeight.w800,
            color: ink,
            fontSize: 22,
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: Form(
        key: formKey,
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            // Top Icon Header (Figma Page 28)
            Center(
              child: Column(
                children: [
                  Container(
                    width: 100,
                    height: 100,
                    decoration: const BoxDecoration(
                      color: paleGreen,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.local_offer_outlined,
                      size: 48,
                      color: green,
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Change Icon',
                    style: TextStyle(
                      color: green,
                      fontWeight: FontWeight.w800,
                      fontSize: 15,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),

            // Category Name
            const FormLabel('Category Name'),
            TextFormField(
              controller: nameController,
              validator: (v) => v == null || v.isEmpty ? 'Required' : null,
              decoration:
                  const InputDecoration(hintText: 'Enter category name'),
            ),
            const SizedBox(height: 16),

            // Row: Price Rate (₹) & Unit Type (Figma Page 28)
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const FormLabel('Price Rate (₹)'),
                      TextFormField(
                        controller: rateController,
                        keyboardType: TextInputType.number,
                        validator: (v) =>
                            v == null || v.isEmpty ? 'Required' : null,
                        decoration: InputDecoration(
                          prefixText: '₹ ',
                          prefixStyle: const TextStyle(
                            color: green,
                            fontWeight: FontWeight.w800,
                            fontSize: 16,
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide:
                                const BorderSide(color: green, width: 1.5),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide:
                                const BorderSide(color: green, width: 2),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const FormLabel('Unit Type'),
                      DropdownButtonFormField<String>(
                        initialValue: unitType,
                        decoration: const InputDecoration(),
                        items: ['per piece', 'per kg']
                            .map((unit) => DropdownMenuItem(
                                  value: unit,
                                  child: Text(unit),
                                ))
                            .toList(),
                        onChanged: (val) {
                          if (val != null) setState(() => unitType = val);
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Description
            const FormLabel('Description'),
            TextFormField(
              controller: descriptionController,
              maxLines: 4,
              validator: (v) => v == null || v.isEmpty ? 'Required' : null,
              decoration: const InputDecoration(hintText: 'Enter description'),
            ),
            const SizedBox(height: 32),

            // Primary Button: Save Category
            PrimaryButton(
              label: 'Save Category',
              onPressed: () async {
                if (!(formKey.currentState?.validate() ?? false)) return;
                try {
                  await AdminStore.instance.addCategory(
                    WasteCategory(
                      nameController.text.trim(),
                      double.tryParse(rateController.text.trim()) ?? 0,
                      unitType,
                      descriptionController.text.trim(),
                      id: widget.category?.id ?? '',
                      itemCount: widget.category?.itemCount ?? 50,
                    ),
                  );
                } catch (error) {
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(error.toString())),
                  );
                  return;
                }
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Category saved successfully!')),
                );
                Navigator.pop(context);
              },
            ),
          ],
        ),
      ),
    );
  }
}
