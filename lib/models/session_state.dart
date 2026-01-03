import 'package:hive/hive.dart';
part 'session_state.g.dart';

@HiveType(typeId: 3)
enum SessionState {
  @HiveField(0)
  idle,

  @HiveField(1)
  running,
}
