import 'package:flutter_riverpod/flutter_riverpod.dart';

/// "Now" for screens that show time left; tests override it.
final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

/// Whole calendar days from [now] to the last day [end] (0 = the last day is
/// today, negative = the period is over). Compares dates, not moments.
int daysUntil(DateTime end, DateTime now) {
  final last = DateTime.utc(end.year, end.month, end.day);
  final today = DateTime.utc(now.year, now.month, now.day);
  return last.difference(today).inDays;
}
