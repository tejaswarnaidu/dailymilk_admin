import 'package:flutter/material.dart';

class ApiConfigForm extends StatefulWidget {
  final Map<String, String> initialData;
  final void Function(Map<String, String>) onSave;

  const ApiConfigForm({Key? key, required this.initialData, required this.onSave}) : super(key: key);

  @override
  State<ApiConfigForm> createState() => _ApiConfigFormState();
}

class _ApiConfigFormState extends State<ApiConfigForm> {
  late TextEditingController _userAppOneSignalAppIdController;
  late TextEditingController _userAppOneSignalRestApiKeyController;
  late TextEditingController _deliveryAppOneSignalAppIdController;
  late TextEditingController _deliveryAppOneSignalRestApiKeyController;

  @override
  void initState() {
    super.initState();
    _userAppOneSignalAppIdController = TextEditingController(text: widget.initialData['userAppOneSignalAppId'] ?? '');
    _userAppOneSignalRestApiKeyController = TextEditingController(text: widget.initialData['userAppOneSignalRestApiKey'] ?? '');
    _deliveryAppOneSignalAppIdController = TextEditingController(text: widget.initialData['deliveryAppOneSignalAppId'] ?? '');
    _deliveryAppOneSignalRestApiKeyController = TextEditingController(text: widget.initialData['deliveryAppOneSignalRestApiKey'] ?? '');
  }

  @override
  void dispose() {
    _userAppOneSignalAppIdController.dispose();
    _userAppOneSignalRestApiKeyController.dispose();
    _deliveryAppOneSignalAppIdController.dispose();
    _deliveryAppOneSignalRestApiKeyController.dispose();
    super.dispose();
  }

  void _submit() {
    final data = {
      'userAppOneSignalAppId': _userAppOneSignalAppIdController.text,
      'userAppOneSignalRestApiKey': _userAppOneSignalRestApiKeyController.text,
      'deliveryAppOneSignalAppId': _deliveryAppOneSignalAppIdController.text,
      'deliveryAppOneSignalRestApiKey': _deliveryAppOneSignalRestApiKeyController.text,
    };
    widget.onSave(data);
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.all(12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextFormField(
              controller: _userAppOneSignalAppIdController,
              decoration: const InputDecoration(labelText: 'User App OneSignal App ID'),
            ),
            TextFormField(
              controller: _userAppOneSignalRestApiKeyController,
              decoration: const InputDecoration(labelText: 'User App OneSignal REST API Key'),
            ),
            const Divider(),
            TextFormField(
              controller: _deliveryAppOneSignalAppIdController,
              decoration: const InputDecoration(labelText: 'Delivery App OneSignal App ID'),
            ),
            TextFormField(
              controller: _deliveryAppOneSignalRestApiKeyController,
              decoration: const InputDecoration(labelText: 'Delivery App OneSignal REST API Key'),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _submit,
              child: const Text('Save API Configurations'),
            ),
          ],
        ),
      ),
    );
  }
}
