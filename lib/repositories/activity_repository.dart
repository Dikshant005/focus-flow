import 'package:focus_flow/models/activity_model.dart';
import 'package:hive/hive.dart';

class ActivityRepository {
  final Box<Activity> _box = Hive.box<Activity>('activities');
  List<Activity> getAllActivities() {
    return _box.values.toList();
  }

  Future<void> addActivity(Activity activity) async {
    await _box.add(activity);
  }

  Future<void> updateActivity(Activity activity) async {
    // find the key for the activity id and replace; if not found, add
    final keys = _box.keys.cast<dynamic>();
    for (final key in keys) {
      final existing = _box.get(key);
      if (existing != null && existing.id == activity.id) {
        await _box.put(key, activity);
        return;
      }
    }
    await _box.add(activity);
  }

  Future<void> deleteActivityAtIndex(int index) async {
    await _box.deleteAt(index);
  }

  Future<void> deleteActivityById(String id) async {
    final keys = _box.keys.cast<dynamic>();
    for (final key in keys) {
      final existing = _box.get(key);
      if (existing != null && existing.id == id) {
        await _box.delete(key);
        return;
      }
    }
  }
}