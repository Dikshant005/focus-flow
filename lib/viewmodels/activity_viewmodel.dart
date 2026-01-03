import 'package:flutter/foundation.dart';
import 'package:focus_flow/models/activity_model.dart';
import 'package:focus_flow/repositories/activity_repository.dart';

class ActivityViewModel extends ChangeNotifier {
  final ActivityRepository _repo = ActivityRepository();

  List<Activity> get activities => _repo.getAllActivities();

  Future<void> addActivity(Activity activity) async {
    await _repo.addActivity(activity);
    notifyListeners();
  }

  Future<void> updateActivity(Activity activity) async {
    await _repo.updateActivity(activity);
    notifyListeners();
  }

  Future<void> deleteActivityById(String id) async {
    await _repo.deleteActivityById(id);
    notifyListeners();
  }
}
