import '../models/session_model.dart';
import '../models/activity_model.dart';
import '../models/activity_type.dart';
import 'productive_summary.dart';

// Re-export moved AnalyticsService from services to keep existing imports working.
export '../services/analytics_service.dart';

class AnalyticsService {
  ProductivitySummary buildDailySummary({
    required DateTime day,
    required List<Session> sessions,
    required List<Activity> activities,
  }) {
    Duration value = Duration.zero;
    Duration neutral = Duration.zero;
    Duration waste = Duration.zero;

    final activityMap = {
      for (final a in activities) a.id: a,
    };

    for (final s in sessions) {
      if (s.endTime == null) continue;

      final sessionDay = DateTime(
        s.startTime.year,
        s.startTime.month,
        s.startTime.day,
      );

      if (sessionDay != day) continue;

      final duration = s.endTime!.difference(s.startTime);
      final activity = activityMap[s.activityId];
      if (activity == null) continue;

      switch (activity.type) {
        case ActivityType.value:
          value += duration;
          break;
        case ActivityType.neutral:
          neutral += duration;
          break;
        case ActivityType.waste:
          waste += duration;
          break;
      }
    }

    return ProductivitySummary(
      day: day,
      valueTime: value,
      neutralTime: neutral,
      wasteTime: waste,
    );
  }
}
