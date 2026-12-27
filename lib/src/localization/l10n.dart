import 'package:flutter/widgets.dart';
import 'package:get_storage/get_storage.dart';
import 'package:intl/intl.dart';

import '../providers/models/enum/available_language.dart';
import 'app_localizations.dart';

/// Langue de l'application. Le français est la langue par défaut, quelle que
/// soit la langue du téléphone.
class AppLanguage {
  AppLanguage._();

  static const _storageKey = 'selected_language';

  static const locales = {
    AvailableLanguage.fr: Locale('fr', 'FR'),
    AvailableLanguage.en: Locale('en', 'GB'),
  };

  static final ValueNotifier<AvailableLanguage> current =
      ValueNotifier(AvailableLanguage.fr);

  static Locale get locale => locales[current.value]!;

  static bool get hasChoice => _read() != null;

  /// À appeler au démarrage, après `GetStorage.init()`.
  static void load() => current.value = _read() ?? AvailableLanguage.fr;

  static Future<void> select(AvailableLanguage language) async {
    current.value = language;
    await GetStorage().write(_storageKey, language.name);
  }

  static AvailableLanguage? _read() {
    final name = GetStorage().read<String>(_storageKey);
    return AvailableLanguage.values.where((l) => l.name == name).firstOrNull;
  }
}

/// Textes dans la langue choisie. Accessible sans contexte, pour les énumérations
/// et les notifications.
AppLocalizations get l10n => lookupAppLocalizations(AppLanguage.locale);

bool get _english => AppLanguage.current.value == AvailableLanguage.en;

/// Le mois en lettres évite de confondre jour et mois en anglais.
String formatDate(DateTime date) =>
    DateFormat(_english ? 'd MMM yyyy' : 'dd/MM/yyyy', _english ? 'en_US' : null)
        .format(date);

String formatShortDate(DateTime date) =>
    DateFormat(_english ? 'd MMM yy' : 'dd/MM/yy', _english ? 'en_US' : null)
        .format(date);

String formatDayMonth(DateTime date) =>
    DateFormat(_english ? 'd MMM' : 'dd/MM', _english ? 'en_US' : null)
        .format(date);

String formatDateTime(DateTime date) =>
    '${formatDate(date)}${_english ? ', ' : ' à '}'
    '${DateFormat('HH:mm').format(date)}';

/// Message d'une erreur, sans le préfixe technique de Dart.
String errorText(Object error) =>
    error.toString().replaceFirst('Exception: ', '');

/// Format des nombres et des montants.
String get numberLocale => _english ? 'en_GB' : 'fr_FR';
