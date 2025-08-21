import 'package:flutter/material.dart';
import '../widget/delivery_boy_table.dart';

class ListDeliveryBoyScreen extends StatelessWidget {
  const ListDeliveryBoyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('List Delivery Boy')),
      body: const Padding(
        padding: EdgeInsets.all(16),
        child: DeliveryBoyTable(),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.pushNamed(context, '/add-delivery-boy');
        },
        label: const Text('Add Delivery Boy'),
        icon: const Icon(Icons.add),
      ),
    );
  }
}
