class Settings {
  // General
  final String websiteTitle;
  final String timezone;
  final int signUpCredit;
  final int referCredit;
  final String currencySymbol;
  final int payoutLimit;

  // API Keys
  final String onesignalUserAppId;
  final String onesignalUserRestApiKey;
  final String onesignalDeliveryAppId;
  final String onesignalDeliveryRestApiKey;

  // SMS Gateway
  final String smsType;
  final String twilioAccountSid;
  final String twilioAuthToken;
  final String twilioAuthKey;
  final String twilioNumber;

  // OTP
  final bool otpAuthInSignUp;

  // Legal Pages Content
  final String privacyPolicy;
  final String aboutUs;
  final String contactUs;
  final String termsConditions;

  Settings({
    required this.websiteTitle,
    required this.timezone,
    required this.signUpCredit,
    required this.referCredit,
    required this.currencySymbol,
    required this.payoutLimit,
    required this.onesignalUserAppId,
    required this.onesignalUserRestApiKey,
    required this.onesignalDeliveryAppId,
    required this.onesignalDeliveryRestApiKey,
    required this.smsType,
    required this.twilioAccountSid,
    required this.twilioAuthToken,
    required this.twilioAuthKey,
    required this.twilioNumber,
    required this.otpAuthInSignUp,
    required this.privacyPolicy,
    required this.aboutUs,
    required this.contactUs,
    required this.termsConditions,
  });
}
