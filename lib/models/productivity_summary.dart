import 'package:focus_flow/models/activity_type.dart';
import 'package:focus_flow/models/activity_model.dart';
import '../helpers/daily_raw_summary.dart';

/// Represents productivity analysis for a day
class ProductivitySummary {
  final DateTime day;
  final Duration valueTime;
  final Duration neutralTime;
  final Duration wasteTime;

  ProductivitySummary({
    required this.day,
    required this.valueTime,
    required this.neutralTime,
    required this.wasteTime,
  });

  Duration get totalTime => valueTime + neutralTime + wasteTime;

  double get productivityScore {
    if (totalTime.inSeconds == 0) return 0;
    return valueTime.inSeconds / totalTime.inSeconds;
  }

  String _formatDuration(Duration d) {
    if (d == Duration.zero) return '0m';
    final hours = d.inHours;
    final minutes = d.inMinutes.remainder(60);
    final seconds = d.inSeconds.remainder(60);
    final parts = <String>[];
    if (hours > 0) parts.add('${hours}h');
    if (minutes > 0) parts.add('${minutes}m');
    if (hours == 0 && minutes == 0 && seconds > 0) parts.add('${seconds}s');
    return parts.join(' ');
  }

  @override
  String toString() {
    return '''
Date: $day
Value: ${_formatDuration(valueTime)} (${valueTime.inMinutes} min)
Neutral: ${_formatDuration(neutralTime)} (${neutralTime.inMinutes} min)
Waste: ${_formatDuration(wasteTime)} (${wasteTime.inMinutes} min)
Total: ${_formatDuration(totalTime)} (${totalTime.inMinutes} min)
Score: ${(productivityScore * 100).toStringAsFixed(1)}%
''';
  }
}

ProductivitySummary toProductivitySummary(
  DailyActivitySummary summary,
) {
  Duration value = Duration.zero;
  Duration neutral = Duration.zero;
  Duration waste = Duration.zero;

  // The map in DailyActivitySummary may use Activity objects or ActivityType keys.
  // Be resilient to both shapes.
  summary.activityDurations.forEach((dynamic activityKey, dynamic durationValue) {
    // Normalize duration to Duration type
    Duration duration;
    if (durationValue is Duration) {
      duration = durationValue;
    } else if (durationValue is int) {
      duration = Duration(seconds: durationValue);
    } else if (durationValue is double) {
      duration = Duration(seconds: durationValue.toInt());
    } else {
      // Unknown duration shape, skip
      return;
    }

    ActivityType? type;
    if (activityKey is ActivityType) {
      type = activityKey;
    } else if (activityKey is Activity) {
      type = activityKey.type;
    } else if (activityKey is String) {
      // Try to parse simple string names of the enum
      switch (activityKey.toLowerCase()) {
        case 'value':
        case 'activitytype.value':
          type = ActivityType.value;
          break;
        case 'neutral':
        case 'activitytype.neutral':
          type = ActivityType.neutral;
          break;
        case 'waste':
        case 'activitytype.waste':
          type = ActivityType.waste;
          break;
        default:
          type = null;
      }
    }

    if (type == null) return;

    switch (type) {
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
  });

  return ProductivitySummary(
    day: summary.day,
    valueTime: value,
    neutralTime: neutral,
    wasteTime: waste,
  );
}
