import 'package:hive/hive.dart';
part 'activity_type.g.dart';

@HiveType(typeId: 2)
enum ActivityType {
  @HiveField(0)
  value,

  @HiveField(1)
  neutral,

  @HiveField(2)
  waste,
}
