import '../../../../core/utils/values/strings.dart';

/// "بتوقيت الرياض" / "Riyadh time" for `Asia/Riyadh`, "Time zone: X" for any
/// other IANA name, and `''` when the server sent none.
String timezoneLabel(String timezone) {
  final String name = timezone.trim();
  if (name.isEmpty) return '';
  if (name == 'Asia/Riyadh') return Strings.riyadhTime;
  return Strings.timezoneNamed.replaceAll('{timezone}', name);
}
