import 'package:flutter/foundation.dart';
import '../l10n/app_localizations.dart';
import '../storage/storage_helper.dart';

class LocaleProvider with ChangeNotifier {
  static const String _localeKey = 'app_locale';
  String _locale = 'en';

  LocaleProvider() {
    _loadLocale();
  }

  String get locale => _locale;
  AppLocalizations get l10n => AppLocalizations(_locale);

  void _loadLocale() {
    final saved = StorageHelper.getString(_localeKey);
    if (saved != null) {
      _locale = saved;
    }
    notifyListeners();
  }

  Future<void> setLocale(String locale) async {
    if (_locale == locale) return;
    _locale = locale;
    await StorageHelper.setString(_localeKey, locale);
    notifyListeners();
  }

}
