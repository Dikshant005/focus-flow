import 'package:flutter/material.dart';
import 'package:focus_flow/views/daily_summary_screen.dart';
import 'package:focus_flow/models/activity_model.dart';
import 'package:focus_flow/models/activity_type.dart';
import 'package:focus_flow/viewmodels/session_viewmodel.dart';
import 'package:focus_flow/viewmodels/activity_viewmodel.dart';
import 'package:focus_flow/helpers/daily_raw_summary.dart';
import 'package:focus_flow/models/productivity_summary.dart';
import 'package:focus_flow/views/productivity_chart_screen.dart';
import 'package:focus_flow/ui/colors.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final _activityVm = ActivityViewModel();
  final _sessionVm = SessionViewModel();

  @override
  Widget build(BuildContext context) {
    final sessions = _sessionVm.getAll();
    final activities = _activityVm.activities;
    final summaries = buildDailyActivitySummaries(sessions, activities);
    final todaySummary = summaries.isEmpty ? null : toProductivitySummary(summaries.first);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Greeting and date
          Text('Focus Flow', style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text('${DateTime.now().toLocal().toIso8601String().split('T').first}', style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 16),

          // Active session card
          _buildActiveSessionCard(),
          const SizedBox(height: 12),

          // Quick activity buttons
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: activities.map((a) {
                final btnColor = a.colorValue == 0 ? kDefaultActivityColor : Color(a.colorValue);
                final textColor = btnColor.computeLuminance() > 0.5 ? kTextPrimary : kOnPrimary;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: btnColor,
                      foregroundColor: textColor,
                      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      minimumSize: const Size(80, 40),
                    ),
                    onPressed: () async { await _sessionVm.start(a.id); setState(() {}); },
                    child: Text(a.name, overflow: TextOverflow.ellipsis),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 12),

          // Quick summary cards
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _summaryCard('Value', todaySummary?.valueTime ?? Duration.zero, kValueColor),
                const SizedBox(width: 8),
                _summaryCard('Neutral', todaySummary?.neutralTime ?? Duration.zero, kNeutralColor),
                const SizedBox(width: 8),
                _summaryCard('Waste', todaySummary?.wasteTime ?? Duration.zero, kWasteColor),
                const SizedBox(width: 8),
                _scoreCard(todaySummary),
              ],
            ),
          ),

          const SizedBox(height: 16),
          // Summary button
          Row(
            children: [
              ElevatedButton.icon(
                onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const DailySummaryScreen())),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Theme.of(context).brightness == Brightness.dark ? kSurfaceDark : kSurface,
                  foregroundColor: Theme.of(context).brightness == Brightness.dark ? kOnPrimary : kTextPrimary,
                  elevation: 2,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                icon: Icon(Icons.calendar_today, color: Theme.of(context).brightness == Brightness.dark ? kOnPrimary : kTextPrimary),
                label: Text('Daily Summary', style: TextStyle(fontWeight: FontWeight.bold, color: Theme.of(context).brightness == Brightness.dark ? kOnPrimary : kTextPrimary)),
              ),
            ],
          ),

          // Mini chart preview
          if (todaySummary != null) ...[
            const SizedBox(height: 8),
            const Text('Today distribution', style: TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            SizedBox(height: 220, child: ProductivityChartScreen(sessions: sessions, activities: activities)),
          ],
        ],
      ),
    );
  }

  Widget _buildActiveSessionCard() {
    final active = _sessionVm.getActiveSession();
    final activities = _activityVm.activities;

    // Empty state: simple prompt card
    if (active == null) {
      return Card(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        elevation: 2,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
          child: Row(
            children: [
              const Icon(Icons.play_circle_outline, size: 32, color: kPrimary),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    Text('No active session', style: TextStyle(fontWeight: FontWeight.bold)),
                    SizedBox(height: 4),
                    Text('Tap Start to resume the last active session.'),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              if (activities.isNotEmpty)
                ElevatedButton(
                  onPressed: () async {
                    await _sessionVm.start(activities.first.id);
                    setState(() {});
                  },
                  child: const Text('Start'),
                ),
            ],
          ),
        ),
      );
    }

    // Active session: show compact card with left color strip, activity name and type, and End button
    final activity = activities.firstWhere(
      (a) => a.id == active.activityId,
      orElse: () => Activity(id: 'unknown', name: 'Unknown', type: ActivityType.neutral, colorValue: 0),
    );

    // choose strip color: prefer activity.colorValue if set, otherwise map by type
    Color stripColor;
    if (activity.colorValue != 0) {
      stripColor = Color(activity.colorValue);
    } else {
      switch (activity.type) {
        case ActivityType.value:
          stripColor = kValueColor;
          break;
        case ActivityType.neutral:
          stripColor = kNeutralColor;
          break;
        case ActivityType.waste:
          stripColor = kWasteColor;
          break;
      }
    }

    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 3,
      child: Row(
        children: [
          // colored left strip
          Container(width: 6, height: 72, decoration: BoxDecoration(color: stripColor, borderRadius: const BorderRadius.only(topLeft: Radius.circular(12), bottomLeft: Radius.circular(12)))),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(activity.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 6),
                  Text(activity.type.name, style: Theme.of(context).textTheme.bodySmall),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: ElevatedButton(
              onPressed: () async {
                await _sessionVm.end();
                setState(() {});
              },
              child: const Text('End'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _summaryCard(String label, Duration d, Color color) {
    // Small fixed-width card with colored accent and proper contrast
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = Theme.of(context).cardColor;
    final textColor = Theme.of(context).textTheme.bodyMedium?.color ?? (isDark ? kOnPrimary : kTextPrimary);

    return SizedBox(
      width: 140,
      child: Card(
        color: bg,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        elevation: 2,
        child: Row(
          children: [
            Container(width: 8, height: 60, decoration: BoxDecoration(color: color, borderRadius: const BorderRadius.only(topLeft: Radius.circular(12), bottomLeft: Radius.circular(12)))),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(label, style: TextStyle(fontWeight: FontWeight.bold, color: textColor)),
                    const SizedBox(height: 8),
                    Text(_formatDuration(d), style: TextStyle(fontWeight: FontWeight.w700, color: textColor)),
                  ],
                ),
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _scoreCard(ProductivitySummary? p) {
    final pct = p == null ? 0.0 : (p.productivityScore * 100.0);
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 20),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(value: pct / 100.0, color: kValueColor, backgroundColor: kDivider, strokeWidth: 8),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Productivity', style: TextStyle(fontWeight: FontWeight.bold)),
                Text('${pct.toStringAsFixed(1)}%'),
              ],
            )
          ],
        ),
      ),
    );
  }

  String _formatDuration(Duration d) {
    if (d.inHours > 0) return '${d.inHours}h ${d.inMinutes.remainder(60)}m';
    if (d.inMinutes > 0) return '${d.inMinutes}m';
    return '${d.inSeconds}s';
  }
}
