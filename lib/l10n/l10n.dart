import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

import 'app_localizations.dart';

export 'app_localizations.dart';

/// `context.l10n.signIn` instead of `AppLocalizations.of(context).signIn`.
extension L10nContext on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}

/// Dates in the app's language. Arabic keeps Latin digits, as on the web portal.
class AppDates {
  AppDates._();

  static bool _digitsSet = false;

  static void _latinDigits() {
    if (_digitsSet) return;
    DateFormat.useNativeDigitsByDefaultFor('ar', false);
    _digitsSet = true;
  }

  static String _locale(BuildContext context) => Localizations.localeOf(context).languageCode;

  /// "7 Dec 2026" / "7 ديسمبر 2026"
  static String date(BuildContext context, DateTime value) {
    _latinDigits();
    return DateFormat('d MMM yyyy', _locale(context)).format(value);
  }

  /// "Mon 7 Dec · 6:30 PM"
  static String dateTime(BuildContext context, DateTime value) {
    _latinDigits();
    return DateFormat('EEE d MMM · h:mm a', _locale(context)).format(value);
  }

  /// "Monday 7 December" / "الاثنين 7 ديسمبر"
  static String day(BuildContext context, DateTime value) {
    _latinDigits();
    return DateFormat('EEEE d MMMM', _locale(context)).format(value);
  }

  /// "6:30 PM" / "6:30 م"
  static String time(BuildContext context, DateTime value) {
    _latinDigits();
    return DateFormat('h:mm a', _locale(context)).format(value);
  }

  /// "6:30" (no AM/PM), for big numerals.
  static String clock(BuildContext context, DateTime value) {
    _latinDigits();
    return DateFormat('h:mm', _locale(context)).format(value);
  }

  /// "PM" / "م".
  static String dayPeriod(BuildContext context, DateTime value) {
    _latinDigits();
    return DateFormat('a', _locale(context)).format(value);
  }

  /// "December 2026" / "ديسمبر 2026".
  static String month(BuildContext context, DateTime value) {
    _latinDigits();
    return DateFormat('MMMM yyyy', _locale(context)).format(value);
  }

  /// "Mon" / "الاثنين".
  static String weekdayShort(BuildContext context, DateTime value) {
    _latinDigits();
    return DateFormat('EEE', _locale(context)).format(value);
  }

  /// Joins names with the language's list comma ("Yoga, Spin" / "يوجا، سبين").
  static String list(BuildContext context, Iterable<String> items) =>
      items.join(_locale(context) == 'ar' ? '، ' : ', ');
}
