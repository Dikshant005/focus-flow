import 'package:hive/hive.dart';
part 'session_model.g.dart';

@HiveType(typeId: 1)
class Session extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String activityId;

  @HiveField(2)
  final DateTime startTime;

  @HiveField(3)
  DateTime? endTime;

  Session({
    required this.id,
    required this.activityId,
    required this.startTime,
    this.endTime,
  });
}