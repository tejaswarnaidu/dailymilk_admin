import 'package:flutter/material.dart';

class SmsConfigForm extends StatefulWidget {
  final Map<String, String> initialData;
  final void Function(Map<String, String>) onSave;

  const SmsConfigForm({Key? key, required this.initialData, required this.onSave}) : super(key: key);

  @override
  State<SmsConfigForm> createState() => _SmsConfigFormState();
}

class _SmsConfigFormState extends State<SmsConfigForm> {
  late TextEditingController _smsTypeController;
  late TextEditingController _msg91AccountSidController;
  late TextEditingController _msg91AuthKeyController;
  late TextEditingController _twilioAccountSidController;
  late TextEditingController _twilioAuthTokenController;
  late TextEditingController _twilioNumberController;

  @override
  void initState() {
    super.initState();
    _smsTypeController = TextEditingController(text: widget.initialData['smsType'] ?? '');
    _msg91AccountSidController = TextEditingController(text: widget.initialData['msg91AccountSid'] ?? '');
    _msg91AuthKeyController = TextEditingController(text: widget.initialData['msg91AuthKey'] ?? '');
    _twilioAccountSidController = TextEditingController(text: widget.initialData['twilioAccountSid'] ?? '');
    _twilioAuthTokenController = TextEditingController(text: widget.initialData['twilioAuthToken'] ?? '');
    _twilioNumberController = TextEditingController(text: widget.initialData['twilioNumber'] ?? '');
  }

  @override
  void dispose() {
    _smsTypeController.dispose();
    _msg91AccountSidController.dispose();
    _msg91AuthKeyController.dispose();
    _twilioAccountSidController.dispose();
    _twilioAuthTokenController.dispose();
    _twilioNumberController.dispose();
    super.dispose();
  }

  void _submit() {
    final data = {
      'smsType': _smsTypeController.text,
      'msg91AccountSid': _msg91AccountSidController.text,
      'msg91AuthKey': _msg91AuthKeyController.text,
      'twilioAccountSid': _twilioAccountSidController.text,
      'twilioAuthToken': _twilioAuthTokenController.text,
      'twilioNumber': _twilioNumberController.text,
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
            DropdownButtonFormField<String>(
              value: _smsTypeController.text.isNotEmpty ? _smsTypeController.text : null,
              decoration: const InputDecoration(labelText: 'SMS Provider Type'),
              items: const [
                DropdownMenuItem(value: 'Msg91', child: Text('Msg91')),
                DropdownMenuItem(value: 'Twilio', child: Text('Twilio')),
              ],
              onChanged: (val) {
                if (val != null) setState(() => _smsTypeController.text = val);
              },
            ),
            TextFormField(
              controller: _msg91AccountSidController,
              decoration: const InputDecoration(labelText: 'Msg91 Account SID'),
            ),
            TextFormField(
              controller: _msg91AuthKeyController,
              decoration: const InputDecoration(labelText: 'Msg91 Auth Key'),
            ),
            const Divider(),
            TextFormField(
              controller: _twilioAccountSidController,
              decoration: const InputDecoration(labelText: 'Twilio Account SID'),
            ),
            TextFormField(
              controller: _twilioAuthTokenController,
              decoration: const InputDecoration(labelText: 'Twilio Auth Token'),
            ),
            TextFormField(
              controller: _twilioNumberController,
              decoration: const InputDecoration(labelText: 'Twilio Number'),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _submit,
              child: const Text('Save SMS Configuration'),
            ),
          ],
        ),
      ),
    );
  }
}
