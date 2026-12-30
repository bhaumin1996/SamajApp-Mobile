import 'package:flutter_riverpod/flutter_riverpod.dart';

class LanguageState {
  final String languageCode;
  final Map<String, String> labels;

  const LanguageState({
    this.languageCode = 'gu',
    this.labels = defaultGujaratiLabels,
  });

  String t(String key) => labels[key] ?? defaultGujaratiLabels[key] ?? key;

  LanguageState copyWith({
    String? languageCode,
    Map<String, String>? labels,
  }) {
    return LanguageState(
      languageCode: languageCode ?? this.languageCode,
      labels: labels ?? this.labels,
    );
  }
}

const Map<String, String> defaultGujaratiLabels = {
  'home': 'હોમ',
  'members': 'સભ્યો',
  'events': 'કાર્યક્રમો',
  'donation': 'દાન',
  'profile': 'પ્રોફાઇલ',
  'settings': 'સેટિંગ્સ',
  'mobile_number': 'મોબાઇલ નંબર',
  'send_otp': 'OTP મોકલો',
  'verify_otp': 'OTP ચકાસો',
  'admin': 'એડમિન',
  'approve': 'મંજૂર કરો',
  'reject': 'નામંજૂર કરો',
  'pending': 'મંજૂરી બાકી',
};

const Map<String, String> defaultHindiLabels = {
  'home': 'होम',
  'members': 'सदस्य',
  'events': 'कार्यक्रम',
  'donation': 'दान',
  'profile': 'प्रोफ़ाइल',
  'settings': 'सेटिंग्स',
  'mobile_number': 'मोबाइल नंबर',
  'send_otp': 'OTP भेजें',
  'verify_otp': 'OTP सत्यापित करें',
  'admin': 'एडमिन',
  'approve': 'स्वीकृत करें',
  'reject': 'अस्वीकार करें',
  'pending': 'लंबित',
};

const Map<String, String> defaultEnglishLabels = {
  'home': 'Home',
  'members': 'Members',
  'events': 'Events',
  'donation': 'Donation',
  'profile': 'Profile',
  'settings': 'Settings',
  'mobile_number': 'Mobile Number',
  'send_otp': 'Send OTP',
  'verify_otp': 'Verify OTP',
  'admin': 'Admin',
  'approve': 'Approve',
  'reject': 'Reject',
  'pending': 'Pending',
};

class LanguageNotifier extends StateNotifier<LanguageState> {
  LanguageNotifier() : super(const LanguageState());

  void switchLanguage(String code, {Map<String, String>? remoteLabels}) {
    final fallback = switch (code) {
      'hi' => defaultHindiLabels,
      'en' => defaultEnglishLabels,
      _ => defaultGujaratiLabels,
    };
    state = state.copyWith(
      languageCode: code,
      labels: remoteLabels ?? fallback,
    );
  }
}

final languageProvider = StateNotifierProvider<LanguageNotifier, LanguageState>(
  (ref) => LanguageNotifier(),
);
