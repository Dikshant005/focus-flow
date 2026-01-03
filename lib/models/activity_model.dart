import 'package:hive/hive.dart';
import 'activity_type.dart';
part 'activity_model.g.dart';


@HiveType(typeId: 0)
class Activity extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String name;

  @HiveField(2)
  final ActivityType type;

  @HiveField(3)
  final int colorValue;

  Activity({
    required this.id,
    required this.name,
    required this.type,
    required this.colorValue,
  });
}