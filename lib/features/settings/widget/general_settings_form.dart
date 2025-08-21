import 'package:flutter/material.dart';

class GeneralSettingsForm extends StatefulWidget {
  final Map<String, dynamic> initialData;
  final void Function(Map<String, dynamic>) onSave;

  const GeneralSettingsForm({Key? key, required this.initialData, required this.onSave}) : super(key: key);

  @override
  State<GeneralSettingsForm> createState() => _GeneralSettingsFormState();
}

class _GeneralSettingsFormState extends State<GeneralSettingsForm> {
  late TextEditingController _websiteTitleController;
  late TextEditingController _signupCreditController;
  late TextEditingController _referCreditController;
  late TextEditingController _currencyController;
  late TextEditingController _timezoneController;
  late TextEditingController _payoutLimitController;

  @override
  void initState() {
    super.initState();
    _websiteTitleController = TextEditingController(text: widget.initialData['websiteTitle'] ?? '');
    _signupCreditController = TextEditingController(text: widget.initialData['signupCredit']?.toString() ?? '');
    _referCreditController = TextEditingController(text: widget.initialData['referCredit']?.toString() ?? '');
    _currencyController = TextEditingController(text: widget.initialData['currency'] ?? '');
    _timezoneController = TextEditingController(text: widget.initialData['timezone'] ?? '');
    _payoutLimitController = TextEditingController(text: widget.initialData['payoutLimit']?.toString() ?? '');
  }

  @override
  void dispose() {
    _websiteTitleController.dispose();
    _signupCreditController.dispose();
    _referCreditController.dispose();
    _currencyController.dispose();
    _timezoneController.dispose();
    _payoutLimitController.dispose();
    super.dispose();
  }

  void _submit() {
    final data = {
      'websiteTitle': _websiteTitleController.text,
      'signupCredit': int.tryParse(_signupCreditController.text) ?? 0,
      'referCredit': int.tryParse(_referCreditController.text) ?? 0,
      'currency': _currencyController.text,
      'timezone': _timezoneController.text,
      'payoutLimit': int.tryParse(_payoutLimitController.text) ?? 0,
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
              controller: _websiteTitleController,
              decoration: const InputDecoration(labelText: 'Website Title'),
            ),
            TextFormField(
              controller: _timezoneController,
              decoration: const InputDecoration(labelText: 'Timezone (e.g., Asia/Kolkata)'),
            ),
            TextFormField(
              controller: _signupCreditController,
              decoration: const InputDecoration(labelText: 'Sign Up Credit'),
              keyboardType: TextInputType.number,
            ),
            TextFormField(
              controller: _referCreditController,
              decoration: const InputDecoration(labelText: 'Refer Credit'),
              keyboardType: TextInputType.number,
            ),
            TextFormField(
              controller: _currencyController,
              decoration: const InputDecoration(labelText: 'Currency Symbol'),
            ),
            TextFormField(
              controller: _payoutLimitController,
              decoration: const InputDecoration(labelText: 'Payout Limit'),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _submit,
              child: const Text('Save General Settings'),
            ),
          ],
        ),
      ),
    );
  }
}
