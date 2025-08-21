import 'package:flutter/material.dart';
import '../widget/general_settings_form.dart';
import '../widget/api_config_form.dart';
import '../widget/sms_config_form.dart';
import '../widget/legal_pages_editor.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  // Example initial data for forms
  Map<String, dynamic> generalSettings = {
    'websiteTitle': 'DailyMilk',
    'signupCredit': 5,
    'referCredit': 5,
    'currency': '\$',
    'timezone': 'Asia/Kolkata',
    'payoutLimit': 200,
  };

  Map<String, String> apiConfig = {
    'userAppOneSignalAppId': '',
    'userAppOneSignalRestApiKey': '',
    'deliveryAppOneSignalAppId': '',
    'deliveryAppOneSignalRestApiKey': '',
  };

  Map<String, String> smsConfig = {
    'smsType': 'Msg91',
    'msg91AccountSid': '',
    'msg91AuthKey': '',
    'twilioAccountSid': '',
    'twilioAuthToken': '',
    'twilioNumber': '',
  };

  String privacyPolicyContent = "Your privacy policy here...";

  void saveGeneralSettings(Map<String, dynamic> data) {
    setState(() {
      generalSettings = data;
    });
    // TODO: Save data to backend or local storage
  }

  void saveApiConfig(Map<String, String> data) {
    setState(() {
      apiConfig = data;
    });
    // TODO: Save data to backend or local storage
  }

  void saveSmsConfig(Map<String, String> data) {
    setState(() {
      smsConfig = data;
    });
    // TODO: Save data to backend or local storage
  }

  void savePrivacyPolicy(String content) {
    setState(() {
      privacyPolicyContent = content;
    });
    // TODO: Save data to backend or local storage
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            GeneralSettingsForm(
              initialData: generalSettings,
              onSave: saveGeneralSettings,
            ),
            const SizedBox(height: 32),
            ApiConfigForm(
              initialData: apiConfig,
              onSave: saveApiConfig,
            ),
            const SizedBox(height: 32),
            SmsConfigForm(
              initialData: smsConfig,
              onSave: saveSmsConfig,
            ),
            const SizedBox(height: 32),
            LegalPagesEditor(
              title: 'Privacy Policy',
              initialContent: privacyPolicyContent,
              onSave: savePrivacyPolicy,
            ),
          ],
        ),
      ),
    );
  }
}
