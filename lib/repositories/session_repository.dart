import 'package:focus_flow/models/session_model.dart';
import 'package:hive/hive.dart';

class SessionRepository {
  final Box<Session> _box = Hive.box<Session>('sessions');

  List<Session> getAll() => _box.values.toList();

Session? getActiveSession() {
  return _box.values.cast<Session?>().firstWhere(
    (s) => s!.endTime == null,
    orElse: () => null,
  );
}

  Future<void> startSession(Session session) async {
    await _box.put(session.id, session);
  }

  Future<void> endSession(String id, DateTime endTime) async {
    final session = _box.get(id);
    if (session != null) {
      session.endTime = endTime;
      await session.save();
    }
  }
}
