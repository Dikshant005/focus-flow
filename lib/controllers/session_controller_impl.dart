// Implementation file to be imported by export if needed. Kept for compatibility.
import 'package:focus_flow/models/session_model.dart';
import 'package:focus_flow/models/session_state.dart';
import 'package:focus_flow/repositories/session_repository.dart';
import 'package:uuid/uuid.dart';

class SessionControllerImpl {
  final SessionRepository _repo;

  SessionControllerImpl(this._repo);

  SessionState get state {
    return _repo.getActiveSession() == null
        ? SessionState.idle
        : SessionState.running;
  }

  Future<void> start(String activityId) async {
    final active = _repo.getActiveSession();

    // Auto-end if already running
    if (active != null) {
      await _repo.endSession(active.id, DateTime.now());
    }

    final session = Session(
      id: const Uuid().v4(),
      activityId: activityId,
      startTime: DateTime.now(),
    );

    await _repo.startSession(session);
  }

  Future<void> end() async {
    final active = _repo.getActiveSession();
    if (active == null) return;

    await _repo.endSession(active.id, DateTime.now());
  }

  Duration? getActiveSessionElapsed() {
    final active = _repo.getActiveSession();
    if (active == null) return null;
    final end = active.endTime ?? DateTime.now();
    return end.difference(active.startTime);
  }
}
