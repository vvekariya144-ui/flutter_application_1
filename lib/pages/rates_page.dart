import 'package:flutter/material.dart';
import '../database/database_service.dart';
import 'add_waste_page.dart';
import '../main.dart';

class RatesPage extends StatefulWidget {
  const RatesPage({super.key});

  @override
  State<RatesPage> createState() => _RatesPageState();
}

class _RatesPageState extends State<RatesPage> {
  String searchQuery = '';

  IconData _getIconForCategory(String name) {
    final lower = name.toLowerCase();
    if (lower.contains('laptop')) return Icons.laptop;
    if (lower.contains('phone') || lower.contains('mobile')) {
      return Icons.phone_android;
    }
    if (lower.contains('desktop') || lower.contains('cpu')) {
      return Icons.desktop_windows;
    }
    if (lower.contains('battery')) return Icons.battery_charging_full;
    if (lower.contains('print')) return Icons.print;
    if (lower.contains('wash')) return Icons.local_laundry_service;
    if (lower.contains('ac')) return Icons.ac_unit;
    return Icons.devices_other;
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: DatabaseService.instance,
        builder: (context, _) {
          final allCategories = DatabaseService.instance.categories;
          final filtered = allCategories.where((c) {
            if (searchQuery.isEmpty) return true;
            return c.name.toLowerCase().contains(searchQuery.toLowerCase()) ||
                c.description.toLowerCase().contains(searchQuery.toLowerCase());
          }).toList();

          // Group into Computers/Mobiles vs Appliances/Others
          final mobComp = filtered.where((c) {
            final l = c.name.toLowerCase();
            return l.contains('laptop') ||
                l.contains('phone') ||
                l.contains('mobile') ||
                l.contains('desktop');
          }).toList();

          final others =
              filtered.where((c) => !mobComp.contains(c)).toList();

          return Scaffold(
            appBar: AppBar(
              title: const Text('Waste Price Rates',
                  style: TextStyle(fontWeight: FontWeight.w800, color: ink)),
            ),
            body: ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
              children: [
                TextField(
                    onChanged: (val) => setState(() => searchQuery = val),
                    decoration: const InputDecoration(
                        prefixIcon: Icon(Icons.search),
                        hintText: 'Search waste items (Laptop, TV, Mobile...)')),
                const SizedBox(height: 10),
                if (mobComp.isNotEmpty)
                  _RateSection(
                    'Mobiles & Computers',
                    mobComp
                        .map((c) => (
                              c.name,
                              '₹ ${c.rate.toInt()} / ${c.unit.replaceFirst("per ", "")}',
                              _getIconForCategory(c.name),
                            ))
                        .toList(),
                  ),
                if (others.isNotEmpty)
                  _RateSection(
                    'Large Appliances & Others',
                    others
                        .map((c) => (
                              c.name,
                              '₹ ${c.rate.toInt()} / ${c.unit.replaceFirst("per ", "")}',
                              _getIconForCategory(c.name),
                            ))
                        .toList(),
                  ),
                if (filtered.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(32),
                    child: Center(
                      child: Text('No matching items found.',
                          style: TextStyle(color: muted)),
                    ),
                  ),
                const SizedBox(height: 38),
                FilledButton(
                  onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const AddWastePage())),
                  style: FilledButton.styleFrom(
                      backgroundColor: green,
                      padding: const EdgeInsets.symmetric(vertical: 17)),
                  child: const Text('ADD E-WASTE',
                      style: TextStyle(
                          fontSize: 16, fontWeight: FontWeight.w800)),
                ),
              ],
            ),
          );
        },
      );
}

class _RateSection extends StatelessWidget {
  final String title;
  final List<(String, String, IconData)> rates;
  const _RateSection(this.title, this.rates);
  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 8),
          Text(title,
              style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF667892))),
          const SizedBox(height: 8),
          ...rates.map((rate) => Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                    border: Border.all(color: const Color(0xFFDDE4EE)),
                    borderRadius: BorderRadius.circular(18)),
                child: Row(children: [
                  CircleAvatar(
                      radius: 28,
                      backgroundColor: paleGreen,
                      foregroundColor: green,
                      child: Icon(rate.$3, size: 28)),
                  const SizedBox(width: 16),
                  Expanded(
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                        Text(rate.$1,
                            style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                                color: ink)),
                        const SizedBox(height: 4),
                        Text(rate.$2,
                            style: const TextStyle(
                                fontSize: 16,
                                color: green,
                                fontWeight: FontWeight.w800)),
                      ])),
                ]),
              )),
        ],
      );
}
