/// Numeric day-first date shared by all clients (stage 2.4):
/// ru, he -> "dd.MM.yyyy"; en, ar -> "dd/MM/yyyy". Latin digits everywhere
/// (ar included), matching the web: Intl.DateTimeFormat with ru-RU, he-IL,
/// en-GB and ar-u-nu-latn, {day: 2-digit, month: 2-digit, year: numeric}.
/// Shown in the device's local time zone.
String formatShortDate(DateTime date, String languageCode) {
  final local = date.toLocal();
  final dd = local.day.toString().padLeft(2, '0');
  final mm = local.month.toString().padLeft(2, '0');
  final yyyy = local.year.toString().padLeft(4, '0');
  final separator = (languageCode == 'en' || languageCode == 'ar') ? '/' : '.';
  return '$dd$separator$mm$separator$yyyy';
}
