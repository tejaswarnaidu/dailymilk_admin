import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../provider/delivery_boy_provider.dart';
import '../model/delivery_boy_model.dart';

class DeliveryBoyForm extends ConsumerStatefulWidget {
  const DeliveryBoyForm({super.key});

  @override
  ConsumerState<DeliveryBoyForm> createState() => _DeliveryBoyFormState();
}

class _DeliveryBoyFormState extends ConsumerState<DeliveryBoyForm> {
  final _formKey = GlobalKey<FormState>();
  final nameController = TextEditingController();
  final mobileController = TextEditingController();
  final emailController = TextEditingController();
  final addressController = TextEditingController();
  final cityController = TextEditingController();
  final commissionController = TextEditingController(text: '0.0');
  bool isAvailable = true;
  String status = 'active';

  @override
  void dispose() {
    nameController.dispose();
    mobileController.dispose();
    emailController.dispose();
    addressController.dispose();
    cityController.dispose();
    commissionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        children: [
          Row(children: [
            Expanded(
              child: TextFormField(
                controller: nameController, 
                decoration: const InputDecoration(labelText: 'Name'),
                validator: (value) => value?.isEmpty ?? true ? 'Name is required' : null,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: TextFormField(
                controller: mobileController, 
                decoration: const InputDecoration(labelText: 'Mobile'),
                validator: (value) => value?.isEmpty ?? true ? 'Mobile is required' : null,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: TextFormField(
                controller: emailController, 
                decoration: const InputDecoration(labelText: 'Email'),
                validator: (value) => value?.isEmpty ?? true ? 'Email is required' : null,
              ),
            ),
          ]),
          const SizedBox(height: 16),
          Row(children: [
            Expanded(
              child: TextFormField(
                controller: cityController,
                decoration: const InputDecoration(labelText: 'City'),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: TextFormField(
                controller: commissionController,
                decoration: const InputDecoration(labelText: 'Commission (%)'),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value?.isEmpty ?? true) return 'Commission is required';
                  final commission = double.tryParse(value!);
                  if (commission == null || commission < 0) {
                    return 'Enter a valid commission percentage';
                  }
                  return null;
                },
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: DropdownButtonFormField<String>(
                value: status,
                decoration: const InputDecoration(labelText: 'Status'),
                items: const [
                  DropdownMenuItem(value: 'active', child: Text('Active')),
                  DropdownMenuItem(value: 'inactive', child: Text('Inactive')),
                  DropdownMenuItem(value: 'suspended', child: Text('Suspended')),
                ],
                onChanged: (value) => setState(() => status = value ?? 'active'),
              ),
            ),
          ]),
          const SizedBox(height: 16),
          TextFormField(
            controller: addressController,
            maxLines: 3,
            decoration: const InputDecoration(labelText: 'Address'),
            validator: (value) => value?.isEmpty ?? true ? 'Address is required' : null,
          ),
          const SizedBox(height: 16),
          SwitchListTile(
            title: const Text('Available Status'),
            subtitle: Text(isAvailable ? 'Available for deliveries' : 'Not available'),
            value: isAvailable,
            onChanged: (val) => setState(() => isAvailable = val),
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () async {
              if (_formKey.currentState!.validate()) {
                try {
                  final deliveryBoy = DeliveryBoy(
                    id: '', // Empty ID will be auto-generated in repository
                    name: nameController.text.trim(),
                    mobile: mobileController.text.trim(),
                    email: emailController.text.trim(),
                    city: cityController.text.trim().isNotEmpty ? cityController.text.trim() : null,
                    commission: double.parse(commissionController.text),
                    address: addressController.text.trim(),
                    status: status,
                    isAvailable: isAvailable,
                    createdAt: DateTime.now(),
                    updatedAt: DateTime.now(),
                  );
                  
                  await ref.read(addDeliveryBoyProvider)(deliveryBoy);
                  
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Delivery Boy Added Successfully'),
                        backgroundColor: Colors.green,
                      ),
                    );
                    Navigator.pop(context);
                  }
                } catch (e) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Error adding delivery boy: $e'),
                        backgroundColor: Colors.red,
                      ),
                    );
                  }
                }
              }
            },
            child: const Text('Add Delivery Boy'),
          ),
        ],
      ),
    );
  }
}
