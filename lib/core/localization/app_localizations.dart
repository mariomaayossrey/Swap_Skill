// lib/core/localization/app_localizations.dart
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class AppLocalizations {
  final Locale locale;

  AppLocalizations(this.locale);

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

  // FIX: Remove 'late' and make it nullable with initial null value
  Map<String, dynamic>? _localizedStrings;

  Future<bool> load() async {
    try {
      String jsonString = await rootBundle.loadString('assets/locales/${locale.languageCode}.json');
      _localizedStrings = json.decode(jsonString) as Map<String, dynamic>;
      return true;
    } catch (e) {
      print('Error loading localization for ${locale.languageCode}: $e');
      // Load English as fallback
      if (locale.languageCode != 'en') {
        try {
          String jsonString = await rootBundle.loadString('assets/locales/en.json');
          _localizedStrings = json.decode(jsonString) as Map<String, dynamic>;
          return true;
        } catch (e2) {
          print('Error loading fallback localization: $e2');
          // Initialize with empty map to prevent null access
          _localizedStrings = {};
          return false;
        }
      }
      // Initialize with empty map to prevent null access
      _localizedStrings = {};
      return false;
    }
  }

  String translate(String key) {
    // FIX: Add null check before accessing
    if (_localizedStrings == null) {
      print('Warning: Localization not loaded for key: $key');
      return key;
    }
    return _localizedStrings?[key]?.toString() ?? key;
  }

  String translateWithParams(String key, Map<String, String> params) {
    // FIX: Use translate method which now has null check
    String translation = translate(key);

    params.forEach((paramKey, paramValue) {
      translation = translation.replaceAll('{$paramKey}', paramValue);
    });

    return translation;
  }

  bool isRTL() {
    return locale.languageCode == 'ar';
  }

  // FIX: Helper method to check if localization is loaded
  bool get isLoaded => _localizedStrings != null;
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) {
    return ['en', 'ar'].contains(locale.languageCode);
  }

  @override
  Future<AppLocalizations> load(Locale locale) async {
    AppLocalizations localizations = AppLocalizations(locale);
    await localizations.load();
    return localizations;
  }

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}