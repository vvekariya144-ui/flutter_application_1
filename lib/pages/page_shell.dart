import 'package:flutter/material.dart';

import '../main.dart';

class FeaturePage extends StatelessWidget {
  final String title;
  final String description;
  final IconData icon;
  final List<String> items;
  final String actionLabel;
  final VoidCallback? onAction;

  const FeaturePage({
    required this.title,
    required this.description,
    required this.icon,
    this.items = const [],
    this.actionLabel = 'CONTINUE',
    this.onAction,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(title,
            style: const TextStyle(fontWeight: FontWeight.w800, color: ink)),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
        children: [
          Center(
            child: CircleAvatar(
              radius: 42,
              backgroundColor: paleGreen,
              foregroundColor: green,
              child: Icon(icon, size: 42),
            ),
          ),
          const SizedBox(height: 22),
          Text(description,
              textAlign: TextAlign.center,
              style: const TextStyle(color: muted, fontSize: 16)),
          const SizedBox(height: 24),
          ...items.map((item) => Card(
                elevation: 0,
                margin: const EdgeInsets.only(bottom: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: const BorderSide(color: Color(0xFFE0E6EE)),
                ),
                child: ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: paleGreen,
                    foregroundColor: green,
                    child: Icon(Icons.check),
                  ),
                  title: Text(item,
                      style: const TextStyle(
                          fontWeight: FontWeight.w700, color: ink)),
                ),
              )),
          if (items.isNotEmpty) const SizedBox(height: 12),
          PrimaryButton(
            label: actionLabel,
            onPressed: () {
              if (onAction != null) {
                onAction!();
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('$title is ready for the next step.')),
                );
              }
            },
          ),
        ],
      ),
    );
  }
}

class FormPage extends StatefulWidget {
  final String title;
  final String subtitle;
  final List<Widget> fields;
  final String actionLabel;
  final VoidCallback? onSubmit;

  const FormPage({
    required this.title,
    required this.subtitle,
    required this.fields,
    required this.actionLabel,
    this.onSubmit,
    super.key,
  });

  @override
  State<FormPage> createState() => _FormPageState();
}

class _FormPageState extends State<FormPage> {
  final formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
          title: Text(widget.title,
              style: const TextStyle(fontWeight: FontWeight.w800, color: ink))),
      body: Form(
        key: formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
          children: [
            Text(widget.subtitle,
                style: const TextStyle(color: muted, fontSize: 16)),
            const SizedBox(height: 24),
            ...widget.fields,
            const SizedBox(height: 14),
            PrimaryButton(
              label: widget.actionLabel,
              onPressed: () {
                if (formKey.currentState?.validate() ?? false) {
                  widget.onSubmit?.call();
                  if (widget.onSubmit == null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Saved successfully.')));
                  }
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}

class FormLabel extends StatelessWidget {
  final String text;
  const FormLabel(this.text, {super.key});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(text,
            style: const TextStyle(fontWeight: FontWeight.w700, color: ink)),
      );
}

class RequiredField extends StatelessWidget {
  final String label;
  final String hint;
  final bool obscureText;
  final TextInputType? keyboardType;
  final int maxLines;

  const RequiredField({
    required this.label,
    required this.hint,
    this.obscureText = false,
    this.keyboardType,
    this.maxLines = 1,
    super.key,
  });

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FormLabel(label),
          TextFormField(
            obscureText: obscureText,
            keyboardType: keyboardType,
            maxLines: obscureText ? 1 : maxLines,
            validator: (value) => (value == null || value.trim().isEmpty)
                ? 'This field is required'
                : null,
            decoration: InputDecoration(hintText: hint),
          ),
          const SizedBox(height: 16),
        ],
      );
}
