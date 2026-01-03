import 'package:flutter/foundation.dart';
import 'package:focus_flow/models/productivity_summary.dart';
import 'package:focus_flow/helpers/daily_raw_summary.dart';

class AnalyticsViewModel extends ChangeNotifier {
  List<ProductivitySummary> _summaries = [];

  List<ProductivitySummary> get summaries => List.unmodifiable(_summaries);

  void loadFromRaw(List<DailyActivitySummary> raw) {
    _summaries = raw.map((r) => toProductivitySummary(r)).toList();
    notifyListeners();
  }
}
