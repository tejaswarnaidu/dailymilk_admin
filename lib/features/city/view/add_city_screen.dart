import 'package:flutter/material.dart';

class AddCityScreen extends StatelessWidget {
  const AddCityScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final nameController = TextEditingController();
    final deliveryChargeController = TextEditingController();
    bool isActive = true;

    return Scaffold(
      appBar: AppBar(title: const Text('Add City')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(controller: nameController, decoration: const InputDecoration(labelText: 'City Name')),
            TextField(controller: deliveryChargeController, decoration: const InputDecoration(labelText: 'Delivery Charge'), keyboardType: TextInputType.number),
            Row(
              children: [
                const Text('Status: '),
                DropdownButton<bool>(
                  value: isActive,
                  items: const [
                    DropdownMenuItem(value: true, child: Text('Active')),
                    DropdownMenuItem(value: false, child: Text('Inactive')),
                  ],
                  onChanged: (val) {
                    if (val != null) isActive = val;
                  },
                ),
              ],
            ),
            const SizedBox(height: 20),
            ElevatedButton(onPressed: () {
              // Save to repository or Firestore
            }, child: const Text('Submit'))
          ],
        ),
      ),
    );
  }
}
