import 'package:flutter/material.dart';

enum AppLanguage {
  english('en', 'English'),
  sinhala('si', 'සිංහල'),
  tamil('ta', 'தமிழ்');

  const AppLanguage(this.code, this.nativeLabel);

  final String code;
  final String nativeLabel;

  Locale get locale => Locale(code);

  static AppLanguage fromIndex(int index) {
    if (index < 0 || index >= AppLanguage.values.length) {
      return AppLanguage.english;
    }
    return AppLanguage.values[index];
  }
}

class LanguageService {
  LanguageService._();

  static final LanguageService instance = LanguageService._();

  final ValueNotifier<AppLanguage> currentLanguage =
      ValueNotifier<AppLanguage>(AppLanguage.english);

  int get selectedIndex => currentLanguage.value.index;

  void setLanguage(AppLanguage language) {
    if (currentLanguage.value != language) {
      currentLanguage.value = language;
    }
  }

  void setLanguageByIndex(int index) {
    setLanguage(AppLanguage.fromIndex(index));
  }
}

class AppStrings {
  const AppStrings._(this._lang);

  final AppLanguage _lang;

  factory AppStrings.of(AppLanguage language) => AppStrings._(language);

  String get appTitle => 'Cropora';

  String get heroHeadline {
    switch (_lang) {
      case AppLanguage.english:
        return 'Smarter Farming,\nBetter Future';
      case AppLanguage.sinhala:
        return 'වඩාත් හොඳ ගොවිතැනක්,\nසුන්දර අනාගතයක්';
      case AppLanguage.tamil:
        return 'சிறந்த விவசாயம்,\nசிறந்த எதிர்காலம்';
    }
  }

  String get heroSubtitle {
    switch (_lang) {
      case AppLanguage.english:
        return 'Your agricultural information, farm records, marketplace and services — all in one place.';
      case AppLanguage.sinhala:
        return 'ඔබගේ කෘෂිකාර්මික තොරතුරු, ගොවිපළ වාර්තා, වෙළඳපොළ සහ සේවා — සියල්ල එකම තැනකින්.';
      case AppLanguage.tamil:
        return 'உங்கள் விவசாயத் தகவல்கள், பண்ணைப் பதிவுகள், சந்தை மற்றும் சேவைகள் — அனைத்தும் ஒரே இடத்தில்.';
    }
  }

  String get selectLanguageLabel {
    switch (_lang) {
      case AppLanguage.english:
        return 'SELECT LANGUAGE';
      case AppLanguage.sinhala:
        return 'භාෂාව තෝරන්න';
      case AppLanguage.tamil:
        return 'மொழியைத் தேர்ந்தெடுக்கவும்';
    }
  }

  String get continueButton {
    switch (_lang) {
      case AppLanguage.english:
        return 'Continue';
      case AppLanguage.sinhala:
        return 'ඉදිරියට';
      case AppLanguage.tamil:
        return 'தொடரவும்';
    }
  }

  String get continueAsGuestButton {
    switch (_lang) {
      case AppLanguage.english:
        return 'Continue as Guest';
      case AppLanguage.sinhala:
        return 'අමුත්තෙකු ලෙස පිවිසෙන්න';
      case AppLanguage.tamil:
        return 'விருந்தினராகத் தொடரவும்';
    }
  }

  String get profileAndSettings {
    switch (_lang) {
      case AppLanguage.english:
        return 'Profile & Settings';
      case AppLanguage.sinhala:
        return 'ගිණුම සහ සැකසුම්';
      case AppLanguage.tamil:
        return 'சுயவிவரம் மற்றும் அமைப்புகள்';
    }
  }

  String get languageSectionTitle {
    switch (_lang) {
      case AppLanguage.english:
        return 'Language';
      case AppLanguage.sinhala:
        return 'භාෂාව';
      case AppLanguage.tamil:
        return 'மொழி';
    }
  }

  String languageChangedMessage(AppLanguage lang) {
    switch (_lang) {
      case AppLanguage.english:
        return 'Language changed to ${lang.nativeLabel}';
      case AppLanguage.sinhala:
        return 'භාෂාව ${lang.nativeLabel} ලෙස වෙනස් කරන ලදී';
      case AppLanguage.tamil:
        return 'மொழி ${lang.nativeLabel} ஆக மாற்றப்பட்டது';
    }
  }
}