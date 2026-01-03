import 'package:flutter/material.dart';
import 'package:focus_flow/helpers/daily_raw_summary.dart';
import 'package:focus_flow/models/productivity_summary.dart';
import 'package:focus_flow/ui/colors.dart';
import 'package:focus_flow/viewmodels/activity_viewmodel.dart';
import 'package:focus_flow/viewmodels/session_viewmodel.dart';

class DailySummaryScreen extends StatefulWidget {
  const DailySummaryScreen({super.key});

  @override
  State<DailySummaryScreen> createState() => _DailySummaryScreenState();
}

class _DailySummaryScreenState extends State<DailySummaryScreen> {
  final _avm = ActivityViewModel();
  final _svm = SessionViewModel();

  @override
  Widget build(BuildContext context) {
    final activities = _avm.activities;
    final sessions = _svm.getAll();

    // build raw summaries from all sessions
    final rawSummaries = buildDailyActivitySummaries(sessions, activities);

    if (rawSummaries.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Daily Summaries')),
        body: const Padding(
          padding: EdgeInsets.all(16),
          child: Center(child: Text('No daily summaries yet')),
        ),
      );
    }

    final summaries = rawSummaries.map((r) => toProductivitySummary(r)).toList();

    // find most productive day (highest productivityScore)
    int bestIndex = 0;
    double bestScore = summaries.first.productivityScore;
    for (var i = 1; i < summaries.length; i++) {
      if (summaries[i].productivityScore > bestScore) {
        bestScore = summaries[i].productivityScore;
        bestIndex = i;
      }
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Daily Summaries')),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: summaries.length,
        itemBuilder: (context, i) {
          final s = summaries[i];
          final dayStr = s.day.toIso8601String().split('T').first;
          final totalSeconds = s.totalTime.inSeconds;

          double pct(Duration d) => totalSeconds == 0 ? 0.0 : (d.inSeconds / totalSeconds) * 100.0;

          return Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            elevation: 2,
            margin: const EdgeInsets.symmetric(vertical: 8),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(child: Text(dayStr, style: const TextStyle(fontWeight: FontWeight.bold))),
                      if (i == bestIndex) ...[
                        const Icon(Icons.emoji_events, color: kWarning),
                        const SizedBox(width: 6),
                        const Text('Most productive', style: TextStyle(color: kWarning)),
                      ]
                    ],
                  ),
                  const SizedBox(height: 8),

                  // Value
                  _metricRow('Value', s.valueTime, pct(s.valueTime), kValueColor),
                  const SizedBox(height: 6),
                  // Neutral
                  _metricRow('Neutral', s.neutralTime, pct(s.neutralTime), kNeutralColor),
                  const SizedBox(height: 6),
                  // Waste
                  _metricRow('Waste', s.wasteTime, pct(s.wasteTime), kWasteColor),

                  const SizedBox(height: 10),
                  // Productivity score
                  Align(
                    alignment: Alignment.centerRight,
                    child: Card(
                      color: Theme.of(context).cardColor,
                      elevation: 1,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
                        child: Text('Score: ${(s.productivityScore * 100).toStringAsFixed(0)}%', style: const TextStyle(fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _metricRow(String label, Duration d, double percent, Color color) {
    final minutes = (d.inSeconds / 60.0).round();
    return Row(
      children: [
        Container(width: 12, height: 12, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 8),
        Expanded(child: Text(label)),
        Text('$minutes min'),
        const SizedBox(width: 12),
        Text('${percent.toStringAsFixed(0)}%'),
      ],
    );
  }
}
