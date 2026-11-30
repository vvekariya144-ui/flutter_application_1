import 'package:flutter/material.dart';
import '../database/database_service.dart';
import '../main.dart';
import 'booking_confirmation_page.dart';
import 'page_shell.dart';

class PickupBookingPage extends StatefulWidget {
  final String category;
  final String itemName;
  final String description;

  const PickupBookingPage({
    this.category = 'Laptop',
    this.itemName = 'Old Dell Laptop',
    this.description = 'Working and non-working items.',
    super.key,
  });

  @override
  State<PickupBookingPage> createState() => _PickupBookingPageState();
}

class _PickupBookingPageState extends State<PickupBookingPage> {
  late final TextEditingController addressController;
  late final TextEditingController dateController;
  String selectedTime = '10:00 AM - 12:00 PM';

  @override
  void initState() {
    super.initState();
    final defaultAddr = DatabaseService.instance.currentUser?.address.isNotEmpty == true
        ? DatabaseService.instance.currentUser!.address
        : 'B-50, SHIV RESIDENCY,\nLILIYA ROAD, AMRELI, 365601';
    addressController = TextEditingController(text: defaultAddr);
    dateController = TextEditingController(text: '23-07-2026');
  }

  @override
  void dispose() {
    addressController.dispose();
    dateController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Find rate for selected category
    final matchedCat = DatabaseService.instance.categories.firstWhere(
      (c) =>
          c.name.toLowerCase().contains(widget.category.toLowerCase()) ||
          widget.category.toLowerCase().contains(c.name.toLowerCase()),
      orElse: () => DatabaseService.instance.categories.first,
    );

    final rateDisplay = '₹ ${matchedCat.rate.toInt()} / ${matchedCat.unit.replaceFirst("per ", "")}';

    return Scaffold(
      appBar: AppBar(
          title: const Text('Pickup Booking',
              style: TextStyle(fontWeight: FontWeight.w800, color: ink))),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        children: [
          const Text('Select pickup date and time',
              style: TextStyle(color: muted, fontSize: 16)),
          const SizedBox(height: 26),
          const FormLabel('Pickup Date'),
          TextField(
              readOnly: true,
              controller: dateController,
              onTap: () async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate: DateTime.now().add(const Duration(days: 1)),
                  firstDate: DateTime.now(),
                  lastDate: DateTime.now().add(const Duration(days: 90)),
                );
                if (picked != null) {
                  setState(() {
                    dateController.text =
                        '${picked.day.toString().padLeft(2, '0')}-${picked.month.toString().padLeft(2, '0')}-${picked.year}';
                  });
                }
              },
              decoration: const InputDecoration(
                  suffixIcon: Icon(Icons.calendar_today_outlined))),
          const SizedBox(height: 18),
          const FormLabel('Pickup Time'),
          DropdownButtonFormField<String>(
              initialValue: selectedTime,
              items: const [
                DropdownMenuItem(
                    value: '10:00 AM - 12:00 PM',
                    child: Text('10:00 AM - 12:00 PM')),
                DropdownMenuItem(
                    value: '02:00 PM - 04:00 PM',
                    child: Text('02:00 PM - 04:00 PM')),
              ],
              onChanged: (val) {
                if (val != null) setState(() => selectedTime = val);
              }),
          const SizedBox(height: 18),
          const FormLabel('Pickup Address'),
          TextField(
              controller: addressController,
              maxLines: 3,
              decoration: const InputDecoration(
                  suffixIcon:
                      Icon(Icons.location_on, color: green))),
          const SizedBox(height: 22),
          Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                  color: paleGreen, borderRadius: BorderRadius.circular(22)),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Total Price You Earn',
                        style: TextStyle(
                            color: green,
                            fontSize: 17,
                            fontWeight: FontWeight.w800)),
                    const SizedBox(height: 12),
                    Text(rateDisplay,
                        style: const TextStyle(
                            color: green,
                            fontSize: 24,
                            fontWeight: FontWeight.w800)),
                  ])),
          const SizedBox(height: 48),
          PrimaryButton(
              label: 'CONFIRM BOOKING',
              onPressed: () async {
                final addr = addressController.text.trim();
                if (addr.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Please enter pickup address.')),
                  );
                  return;
                }

                await DatabaseService.instance.createPickupRequest(
                  category: widget.category,
                  item: widget.itemName.isNotEmpty ? widget.itemName : 'E-Waste Item',
                  address: addr,
                  dateTime: '${dateController.text}, ${selectedTime.split(" - ").first}',
                  quantityWeight: 'Quantity: 1 unit | Est. Weight: 2.0 kg',
                  note: widget.description.isNotEmpty
                      ? '"${widget.description}"'
                      : '"${widget.itemName}"',
                  totalPrice: matchedCat.rate,
                  rewardPoints: 50,
                );

                if (!context.mounted) return;
                Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => const BookingConfirmationPage()));
              }),
        ],
      ),
    );
  }
}
