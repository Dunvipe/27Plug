import 'dart:ui';

class AppInfo {

  // App Info
  static const String packageNameAndroid = "com.interesting.wooshop";
  static const String appBundleID = "com.interesting.wooshop";
  static const String iosAppStoreId = "";
  static const String packageName = "com.interesting.wooshop";
  static const String appName = "HiTalk";
  static const String appVersion = "1.0.0";
  static const String companyName = "";
  static const String appOrCompanyUrl = "";
  static const String initialCountry = "AO"; // Angola

  // Phone number Input Default values
  static const String initialDialCode = "+244";
  static const String initialIsoCode = "AO";

  //Languages Setup
  static String defaultLanguage = "en"; // English is default language.
  static List<Locale> languages = [
    Locale(defaultLanguage),
    const Locale('ar'),
    const Locale('de'),
    const Locale('es'),
    const Locale('et'),
    const Locale('fr'),
    const Locale('ga'),
    const Locale('hi'),
    const Locale('it'),
    const Locale('ja'),
    const Locale('jv'),
    const Locale('ka'),
    const Locale('kn'),
    const Locale('nl'),
    const Locale('pl'),
    const Locale('pt'),
    const Locale('ru'),
    const Locale('zu'),
    //Locale('fr')
  ];

  static String selectedCountry = 'US'; // Default country code

  // List of countries and their codes
  static final  List<Map<String, String>> countries = [
    {'name': 'United States', 'code': 'US'},
    {'name': 'Canada', 'code': 'CA'},
    {'name': 'United Kingdom', 'code': 'GB'},
    {'name': 'Brazil', 'code': 'BR'},
    {'name': 'Angola', 'code': 'AO'},

  ];

 static final List<String> gifPaths = [
    'assets/emojis/1.gif',
    'assets/emojis/2.gif',
    'assets/emojis/3.gif',
    'assets/emojis/4.gif',
    // Adicione mais GIFs
  ];


  // Web links for help, privacy policy and terms of use. Setup
  static const String helpCenterUrl = "";
  static const String privacyPolicyUrl = "";
  static const String termsOfUseUrl = "";

}