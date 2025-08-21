// File: lib/features/product_attributes/view/add_product_attributes_screen.dart
import 'package:flutter/material.dart';

class AddProductAttributesScreen extends StatefulWidget {
  const AddProductAttributesScreen({super.key});

  @override
  State<AddProductAttributesScreen> createState() => _AddProductAttributesScreenState();
}

class _AddProductAttributesScreenState extends State<AddProductAttributesScreen> {
  final _formKey = GlobalKey<FormState>();

  String? selectedProduct;
  String productType = '';
  double discount = 0.0;
  double price = 0.0;
  double subscriptionPrice = 0.0;
  String stockStatus = 'In Stock';
  String subscriptionRequired = 'No';

  final List<String> productList = [
    'Amul Cow Milk',
    'Amul Toned Milk',
    'Amul Full Cream',
  ];

  final List<String> stockOptions = ['In Stock', 'Out of Stock'];
  final List<String> subscriptionOptions = ['Yes', 'No'];

  void _submitForm() {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();
      // TODO: Call your provider/controller logic here to save the attribute.
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Product Attributes Added')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add Product Attributes')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              DropdownButtonFormField<String>(
                value: selectedProduct,
                hint: const Text('Select product'),
                items: productList
                    .map((product) => DropdownMenuItem(
                  value: product,
                  child: Text(product),
                ))
                    .toList(),
                onChanged: (value) => setState(() => selectedProduct = value),
                validator: (value) => value == null ? 'Please select a product' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                decoration: const InputDecoration(labelText: 'Enter product Type'),
                onSaved: (value) => productType = value ?? '',
                validator: (value) => (value == null || value.isEmpty) ? 'Required' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                decoration: const InputDecoration(labelText: 'Enter product Discount'),
                keyboardType: TextInputType.number,
                onSaved: (value) => discount = double.tryParse(value ?? '0') ?? 0,
              ),
              const SizedBox(height: 12),
              TextFormField(
                decoration: const InputDecoration(labelText: 'Enter product Price'),
                keyboardType: TextInputType.number,
                onSaved: (value) => price = double.tryParse(value ?? '0') ?? 0,
              ),
              const SizedBox(height: 12),
              TextFormField(
                decoration: const InputDecoration(labelText: 'Enter product Subscription Price'),
                keyboardType: TextInputType.number,
                onSaved: (value) => subscriptionPrice = double.tryParse(value ?? '0') ?? 0,
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: stockStatus,
                decoration: const InputDecoration(labelText: 'Select Stock Status'),
                items: stockOptions
                    .map((status) => DropdownMenuItem(
                  value: status,
                  child: Text(status),
                ))
                    .toList(),
                onChanged: (value) => setState(() => stockStatus = value ?? 'In Stock'),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: subscriptionRequired,
                decoration: const InputDecoration(labelText: 'Subscription Required?'),
                items: subscriptionOptions
                    .map((opt) => DropdownMenuItem(
                  value: opt,
                  child: Text(opt),
                ))
                    .toList(),
                onChanged: (value) => setState(() => subscriptionRequired = value ?? 'No'),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _submitForm,
                style: ElevatedButton.styleFrom(backgroundColor: Colors.teal),
                child: const Text('Add Product Attributes'),
              )
            ],
          ),
        ),
      ),
    );
  }
}
