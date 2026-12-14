import 'package:intl/intl.dart';

/// `12 Mar 2026, 14:20` in [locale]: when a pharmacy or store request was
/// sent, or a price runs out.
String formatRequestTime(DateTime time, String locale) =>
    '${DateFormat.yMMMd(locale).format(time)}, ${DateFormat.Hm(locale).format(time)}';
