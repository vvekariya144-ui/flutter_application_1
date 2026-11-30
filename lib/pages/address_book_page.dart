import 'package:flutter/material.dart';
import '../database/database_service.dart';
import 'add_address_page.dart';
import 'page_shell.dart';

class AddressBookPage extends StatelessWidget {
  const AddressBookPage({super.key});

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: DatabaseService.instance,
        builder: (context, _) {
          final addresses = DatabaseService.instance.addresses;
          final items = addresses.isNotEmpty
              ? addresses.map((a) => '${a.label} - ${a.addressLine}').toList()
              : [
                  'Home - B-50, Shiv Residency, Liliya Road, Amreli',
                  'Office - Kalawad Road, Rajkot',
                ];

          return FeaturePage(
            title: 'Address Book',
            description:
                'Save pickup locations and select one during booking.',
            icon: Icons.location_on_outlined,
            items: items,
            actionLabel: 'ADD ADDRESS',
            onAction: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const AddAddressPage()),
            ),
          );
        },
      );
}
