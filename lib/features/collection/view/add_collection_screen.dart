import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../model/collection_model.dart';
import '../provider/collection_provider.dart';
import 'package:uuid/uuid.dart'; // for unique ID

class AddCollectionScreen extends StatefulWidget {
  const AddCollectionScreen({Key? key}) : super(key: key);

  @override
  State<AddCollectionScreen> createState() => _AddCollectionScreenState();
}

class _AddCollectionScreenState extends State<AddCollectionScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  String? selectedCity;
  List<String> selectedProducts = [];
  String? selectedStatus;

  final List<String> cities = ['Surat', 'Mumbai', 'Delhi'];
  final List<String> products = ['Milk', 'Vegetable', 'Butter', 'Cheese'];
  final List<String> statuses = ['Publish', 'Draft'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add Collection')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              // Collection Name
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Collection Name', hintText: 'Enter Collection Name'),
                validator: (value) => value == null || value.isEmpty ? 'Please enter name' : null,
              ),
              const SizedBox(height: 16),

              // City Dropdown
              DropdownButtonFormField<String>(
                value: selectedCity,
                hint: const Text('Select City'),
                items: cities.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                onChanged: (val) => setState(() => selectedCity = val),
                validator: (value) => value == null ? 'Please select city' : null,
              ),
              const SizedBox(height: 16),

              // Products Multi-Select (simple)
              Text('Select Products', style: TextStyle(fontWeight: FontWeight.bold)),
              Wrap(
                spacing: 8,
                children: products.map((p) {
                  final selected = selectedProducts.contains(p);
                  return FilterChip(
                    label: Text(p),
                    selected: selected,
                    onSelected: (bool selectedValue) {
                      setState(() {
                        if (selectedValue) {
                          selectedProducts.add(p);
                        } else {
                          selectedProducts.remove(p);
                        }
                      });
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),

              // Status Dropdown
              DropdownButtonFormField<String>(
                value: selectedStatus,
                hint: const Text('Select Status'),
                items: statuses.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
                onChanged: (val) => setState(() => selectedStatus = val),
                validator: (value) => value == null ? 'Please select status' : null,
              ),
              const SizedBox(height: 24),

              ElevatedButton(
                onPressed: () {
                  if (_formKey.currentState!.validate()) {
                    final newCollection = Collection(
                      id: const Uuid().v4(),
                      name: _nameController.text.trim(),
                      city: selectedCity!,
                      products: selectedProducts,
                      status: selectedStatus!,
                    );
                    Provider.of<CollectionProvider>(context, listen: false).addCollection(newCollection);
                    Navigator.pop(context);
                  }
                },
                child: const Text('Add Collection'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
