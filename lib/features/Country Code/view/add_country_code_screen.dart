import 'package:flutter/material.dart';

class AddCountryCodeScreen extends StatefulWidget {
  const AddCountryCodeScreen({super.key});

  @override
  State<AddCountryCodeScreen> createState() => _AddCountryCodeScreenState();
}

class _AddCountryCodeScreenState extends State<AddCountryCodeScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _codeController = TextEditingController();
  String? _status;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add Country Code')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _codeController,
                decoration: const InputDecoration(
                  labelText: 'Country Code',
                  hintText: 'Enter Country Code (e.g. +91)',
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter country code';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                decoration: const InputDecoration(labelText: 'Status'),
                items: const [
                  DropdownMenuItem(value: 'Publish', child: Text('Publish')),
                  DropdownMenuItem(value: 'Unpublish', child: Text('Unpublish')),
                ],
                onChanged: (value) {
                  setState(() {
                    _status = value;
                  });
                },
                validator: (value) {
                  if (value == null) {
                    return 'Please select status';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),
              Align(
                alignment: Alignment.centerLeft,
                child: ElevatedButton(
                  onPressed: () {
                    if (_formKey.currentState!.validate()) {
                      // Process form data here
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Country Code added')),
                      );
                    }
                  },
                  child: const Text('Add Country Code'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
