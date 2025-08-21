import 'package:flutter/material.dart';

class AddDeliveriesScreen extends StatefulWidget {
  const AddDeliveriesScreen({super.key});

  @override
  State<AddDeliveriesScreen> createState() => _AddDeliveriesScreenState();
}

class _AddDeliveriesScreenState extends State<AddDeliveriesScreen> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _digitController = TextEditingController();
  String? _status;

  final List<String> _statusOptions = ['Publish', 'Unpublish'];

  void _submitForm() {
    if (_formKey.currentState!.validate()) {
      final title = _titleController.text;
      final digit = int.tryParse(_digitController.text) ?? 0;
      final status = _status ?? 'Publish';

      // TODO: Implement actual save logic here

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Delivery "$title" added successfully!')),
      );

      // Optionally clear the form
      _titleController.clear();
      _digitController.clear();
      setState(() {
        _status = null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Breadcrumb
          Row(
            children: const [
              Text('Home', style: TextStyle(color: Colors.grey)),
              SizedBox(width: 5),
              Icon(Icons.chevron_right, size: 16, color: Colors.grey),
              SizedBox(width: 5),
              Text('Add Deliveries', style: TextStyle(fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 20),

          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey.shade300),
              borderRadius: BorderRadius.circular(10),
              color: Colors.white,
            ),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title field
                  TextFormField(
                    controller: _titleController,
                    decoration: const InputDecoration(
                      labelText: 'Deliveries Title',
                      hintText: 'Enter Deliveries Title',
                      border: OutlineInputBorder(),
                    ),
                    validator: (val) =>
                    val == null || val.isEmpty ? 'Please enter deliveries title' : null,
                  ),
                  const SizedBox(height: 15),

                  // Digit field
                  TextFormField(
                    controller: _digitController,
                    decoration: const InputDecoration(
                      labelText: 'Deliveries IN Digit',
                      hintText: 'Enter Deliveries Digit',
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: TextInputType.number,
                    validator: (val) {
                      if (val == null || val.isEmpty) return 'Please enter deliveries digit';
                      if (int.tryParse(val) == null) return 'Enter a valid number';
                      return null;
                    },
                  ),
                  const SizedBox(height: 15),

                  // Status dropdown
                  DropdownButtonFormField<String>(
                    value: _status,
                    decoration: const InputDecoration(
                      labelText: 'Deliveries Status',
                      border: OutlineInputBorder(),
                    ),
                    hint: const Text('Select Status'),
                    items: _statusOptions
                        .map((status) =>
                        DropdownMenuItem(value: status, child: Text(status)))
                        .toList(),
                    onChanged: (val) => setState(() => _status = val),
                    validator: (val) => val == null ? 'Please select status' : null,
                  ),
                  const SizedBox(height: 20),

                  // Submit button
                  Align(
                    alignment: Alignment.centerLeft,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.teal, // teal/light green button
                      ),
                      onPressed: _submitForm,
                      child: const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                        child: Text('Add Deliveries', style: TextStyle(color: Colors.white)),
                      ),
                    ),
                  )
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
