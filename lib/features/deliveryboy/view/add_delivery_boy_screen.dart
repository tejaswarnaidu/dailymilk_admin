import 'package:flutter/material.dart';
import '../widget/delivery_boy_form.dart';

class AddDeliveryBoyScreen extends StatelessWidget {
  const AddDeliveryBoyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add Delivery Boy')),
      body: const Padding(
        padding: EdgeInsets.all(16),
        child: DeliveryBoyForm(),
      ),
    );
  }
}
