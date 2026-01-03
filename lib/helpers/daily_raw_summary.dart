import 'package:focus_flow/models/activity_model.dart';
import 'package:focus_flow/models/activity_type.dart';
import 'package:focus_flow/models/session_model.dart';

/// Holds raw time spent per activity for a single day
class DailyActivitySummary {
  final DateTime day;
  final Map<Activity, Duration> activityDurations;

  DailyActivitySummary({
    required this.day,
    required this.activityDurations,
  });
}

/// Builds daily activity summaries from sessions
List<DailyActivitySummary> buildDailyActivitySummaries(
  List<Session> sessions,
  List<Activity> activities,
) {
  final Map<String, Map<Activity, Duration>> temp = {};

  for (final session in sessions) {
    // Skip running sessions
    if (session.endTime == null) continue;

    final day = DateTime(
      session.startTime.year,
      session.startTime.month,
      session.startTime.day,
    );

    final activity = activities.firstWhere(
      (a) => a.id == session.activityId,
      orElse: () => Activity(
        id: 'unknown',
        name: 'Unknown',
        type: ActivityType.neutral,
        colorValue: 0,
      ),
    );

    final duration =
        session.endTime!.difference(session.startTime);

    temp.putIfAbsent(day.toIso8601String(), () => {});
    temp[day.toIso8601String()]!.update(
      activity,
      (existing) => existing + duration,
      ifAbsent: () => duration,
    );
  }

  return temp.entries.map((entry) {
    return DailyActivitySummary(
      day: DateTime.parse(entry.key),
      activityDurations: entry.value,
    );
  }).toList()
    ..sort((a, b) => b.day.compareTo(a.day)); // latest first
}
