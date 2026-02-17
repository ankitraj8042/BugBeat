import 'package:flutter/material.dart';

class AppLocalizations {
  final Locale locale;

  AppLocalizations(this.locale);

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  static const List<Locale> supportedLocales = [
    Locale('en', ''), // English
    Locale('hi', ''), // Hindi
    Locale('kn', ''), // Kannada
  ];

  static final Map<String, Map<String, String>> _localizedValues = {
    'en': {
      'app_name': 'Bug Beat',
      'app_subtitle': 'AI-Powered Pest Detection',
      'login': 'Login',
      'register': 'Register',
      'email': 'Email',
      'password': 'Password',
      'name': 'Name',
      'phone': 'Phone Number',
      'forgot_password': 'Forgot Password?',
      'dont_have_account': "Don't have an account?",
      'already_have_account': 'Already have an account?',
      'pest_detection': 'Pest Detection',
      'scan_history': 'Scan History',
      'deterrence': 'Active Deterrence',
      'chatbot': 'Ask ChatBot',
      'profile': 'Profile',
      'record_live': 'Record Live',
      'upload_file': 'Upload File',
      'analyze_audio': 'Analyze Audio',
      'processing': 'Processing...',
      'no_pests_detected': 'No pests detected',
      'detection_results': 'Detection Results',
      'close': 'Close',
      'deter_it': 'Deter It',
      'done': 'Done',
      'low_confidence': 'Low Confidence Detection',
      'low_confidence_msg':
          'Could not determine pest with confidence. Please record again.',
      'beneficial': 'BENEFICIAL - Do NOT kill!',
      'harmful': 'HARMFUL PEST - Control recommended',
    },
    'hi': {
      'app_name': 'बग बीट',
      'app_subtitle': 'एआई-संचालित कीट पहचान',
      'login': 'लॉगिन',
      'register': 'पंजीकरण',
      'email': 'ईमेल',
      'password': 'पासवर्ड',
      'name': 'नाम',
      'phone': 'फ़ोन नंबर',
      'forgot_password': 'पासवर्ड भूल गए?',
      'dont_have_account': 'खाता नहीं है?',
      'already_have_account': 'पहले से खाता है?',
      'pest_detection': 'कीट पहचान',
      'scan_history': 'स्कैन इतिहास',
      'deterrence': 'सक्रिय निवारण',
      'chatbot': 'चैटबॉट से पूछें',
      'profile': 'प्रोफ़ाइल',
      'record_live': 'लाइव रिकॉर्ड करें',
      'upload_file': 'फ़ाइल अपलोड करें',
      'analyze_audio': 'ऑडियो का विश्लेषण करें',
      'processing': 'प्रसंस्करण...',
      'no_pests_detected': 'कोई कीट नहीं मिला',
      'detection_results': 'पहचान परिणाम',
      'close': 'बंद करें',
      'deter_it': 'इसे रोकें',
      'done': 'पूर्ण',
      'low_confidence': 'कम विश्वास पहचान',
      'low_confidence_msg':
          'विश्वास के साथ कीट निर्धारित नहीं कर सका। कृपया फिर से रिकॉर्ड करें।',
      'beneficial': 'लाभकारी - मत मारो!',
      'harmful': 'हानिकारक कीट - नियंत्रण की सिफारिश की जाती है',
    },
    'kn': {
      'app_name': 'ಬಗ್ ಬೀಟ್',
      'app_subtitle': 'AI-ಚಾಲಿತ ಕೀಟ ಪತ್ತೆ',
      'login': 'ಲಾಗಿನ್',
      'register': 'ನೋಂದಣಿ',
      'email': 'ಇಮೇಲ್',
      'password': 'ಪಾಸ್‌ವರ್ಡ್',
      'name': 'ಹೆಸರು',
      'phone': 'ಫೋನ್ ಸಂಖ್ಯೆ',
      'forgot_password': 'ಪಾಸ್‌ವರ್ಡ್ ಮರೆತಿರಾ?',
      'dont_have_account': 'ಖಾತೆ ಇಲ್ಲವೇ?',
      'already_have_account': 'ಈಗಾಗಲೇ ಖಾತೆ ಇದೆಯೇ?',
      'pest_detection': 'ಕೀಟ ಪತ್ತೆ',
      'scan_history': 'ಸ್ಕ್ಯಾನ್ ಇತಿಹಾಸ',
      'deterrence': 'ಸಕ್ರಿಯ ನಿವಾರಣೆ',
      'chatbot': 'ಚಾಟ್‌ಬಾಟ್ ಕೇಳಿ',
      'profile': 'ಪ್ರೊಫೈಲ್',
      'record_live': 'ಲೈವ್ ರೆಕಾರ್ಡ್ ಮಾಡಿ',
      'upload_file': 'ಫೈಲ್ ಅಪ್‌ಲೋಡ್ ಮಾಡಿ',
      'analyze_audio': 'ಆಡಿಯೊ ವಿಶ್ಲೇಷಿಸಿ',
      'processing': 'ಪ್ರಕ್ರಿಯೆಗೊಳಿಸಲಾಗುತ್ತಿದೆ...',
      'no_pests_detected': 'ಯಾವುದೇ ಕೀಟಗಳು ಪತ್ತೆಯಾಗಿಲ್ಲ',
      'detection_results': 'ಪತ್ತೆ ಫಲಿತಾಂಶಗಳು',
      'close': 'ಮುಚ್ಚಿ',
      'deter_it': 'ಇದನ್ನು ತಡೆಯಿರಿ',
      'done': 'ಮುಗಿದಿದೆ',
      'low_confidence': 'ಕಡಿಮೆ ವಿಶ್ವಾಸ ಪತ್ತೆ',
      'low_confidence_msg':
          'ವಿಶ್ವಾಸದಿಂದ ಕೀಟವನ್ನು ನಿರ್ಧರಿಸಲಾಗಲಿಲ್ಲ. ದಯವಿಟ್ಟು ಮತ್ತೆ ರೆಕಾರ್ಡ್ ಮಾಡಿ.',
      'beneficial': 'ಪ್ರಯೋಜನಕಾರಿ - ಕೊಲ್ಲಬೇಡಿ!',
      'harmful': 'ಹಾನಿಕಾರಕ ಕೀಟ - ನಿಯಂತ್ರಣ ಶಿಫಾರಸು ಮಾಡಲಾಗಿದೆ',
    },
  };

  String translate(String key) {
    return _localizedValues[locale.languageCode]?[key] ?? key;
  }

  // Convenience getters
  String get appName => translate('app_name');
  String get appSubtitle => translate('app_subtitle');
  String get login => translate('login');
  String get register => translate('register');
  String get email => translate('email');
  String get password => translate('password');
  String get name => translate('name');
  String get phone => translate('phone');
  String get forgotPassword => translate('forgot_password');
  String get dontHaveAccount => translate('dont_have_account');
  String get alreadyHaveAccount => translate('already_have_account');
  String get pestDetection => translate('pest_detection');
  String get scanHistory => translate('scan_history');
  String get deterrence => translate('deterrence');
  String get chatbot => translate('chatbot');
  String get profile => translate('profile');
  String get recordLive => translate('record_live');
  String get uploadFile => translate('upload_file');
  String get analyzeAudio => translate('analyze_audio');
  String get processing => translate('processing');
  String get noPestsDetected => translate('no_pests_detected');
  String get detectionResults => translate('detection_results');
  String get close => translate('close');
  String get deterIt => translate('deter_it');
  String get done => translate('done');
  String get lowConfidence => translate('low_confidence');
  String get lowConfidenceMsg => translate('low_confidence_msg');
  String get beneficial => translate('beneficial');
  String get harmful => translate('harmful');
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) {
    return ['en', 'hi', 'kn'].contains(locale.languageCode);
  }

  @override
  Future<AppLocalizations> load(Locale locale) async {
    return AppLocalizations(locale);
  }

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}
