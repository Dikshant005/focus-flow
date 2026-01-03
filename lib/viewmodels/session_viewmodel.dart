import 'package:flutter/foundation.dart';
import 'package:focus_flow/repositories/session_repository.dart';
import 'package:focus_flow/controllers/session_controller.dart';
import 'package:focus_flow/models/session_model.dart';

class SessionViewModel extends ChangeNotifier {
  final SessionRepository _repo = SessionRepository();
  late final SessionController _controller;

  SessionViewModel() {
    _controller = SessionController(_repo);
  }

  Future<void> start(String activityId) async {
    await _controller.start(activityId);
    notifyListeners();
  }

  Future<void> end() async {
    await _controller.end();
    notifyListeners();
  }

  Duration? getActiveSessionElapsed() => _controller.getActiveSessionElapsed();

  // New helpers to expose repository data
  List<Session> getAll() => _repo.getAll();

  Session? getActiveSession() => _repo.getActiveSession();
}
