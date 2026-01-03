import 'package:focus_flow/models/session_model.dart';
import 'package:focus_flow/models/session_state.dart';
import 'package:focus_flow/repositories/session_repository.dart';
import 'package:uuid/uuid.dart';
import 'package:hive/hive.dart';
import 'package:focus_flow/models/activity_model.dart';
import 'package:focus_flow/services/notification_service.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class SessionController {
  final SessionRepository _repo;

  SessionController(this._repo);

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

    // If user enabled session-end notifications, show one immediately with the activity title.
    try {
      final settingsBox = Hive.isBoxOpen('settings') ? Hive.box('settings') : await Hive.openBox('settings');
      final notify = settingsBox.get('notify_on_session_end', defaultValue: false) as bool;
      if (notify) {
        String activityName = 'your session';
        try {
          if (Hive.isBoxOpen('activities')) {
            final aBox = Hive.box<Activity>('activities');
            final act = aBox.values.cast<Activity?>().firstWhere((a) => a != null && a.id == active.activityId, orElse: () => null);
            if (act != null) activityName = act.name;
          } else {
            final aBox = await Hive.openBox<Activity>('activities');
            final act = aBox.values.cast<Activity?>().firstWhere((a) => a != null && a.id == active.activityId, orElse: () => null);
            if (act != null) activityName = act.name;
          }
        } catch (_) {}

        final plugin = NotificationService().plugin;
        await plugin.show(
          2000,
          'Session ended',
          'Your session "$activityName" has ended',
          NotificationDetails(
            android: AndroidNotificationDetails(
              'focus_channel',
              'Focus Reminders',
              channelDescription: 'Session notifications',
              importance: Importance.high,
              priority: Priority.high,
            ),
            iOS: DarwinNotificationDetails(),
          ),
          payload: 'session_end',
        );
      }
    } catch (_) {
      // ignore notification errors
    }
  }

  Duration? getActiveSessionElapsed() {
    final active = _repo.getActiveSession();
    if (active == null) return null;
    final end = active.endTime ?? DateTime.now();
    return end.difference(active.startTime);
  }
}

