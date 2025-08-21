import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../model/settings_model.dart';

final settingsProvider = StateNotifierProvider<SettingsNotifier, Settings>((ref) {
  return SettingsNotifier();
});

class SettingsNotifier extends StateNotifier<Settings> {
  SettingsNotifier() : super(_initialSettings());

  static Settings _initialSettings() {
    return Settings(
      websiteTitle: 'DailyMilk',
      timezone: 'Asia/Kolkata',
      signUpCredit: 5,
      referCredit: 5,
      currencySymbol: '\$',
      payoutLimit: 200,
      onesignalUserAppId: '',
      onesignalUserRestApiKey: '',
      onesignalDeliveryAppId: '',
      onesignalDeliveryRestApiKey: '',
      smsType: 'Msg91',
      twilioAccountSid: '',
      twilioAuthToken: '',
      twilioAuthKey: '',
      twilioNumber: '',
      otpAuthInSignUp: false,
      privacyPolicy: '',
      aboutUs: '',
      contactUs: '',
      termsConditions: '',
    );
  }

  void updateSettings(Settings newSettings) {
    state = newSettings;
    // TODO: Save to backend or local storage
  }
}
