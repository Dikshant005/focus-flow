import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:focus_flow/helpers/daily_raw_summary.dart';
import 'package:focus_flow/models/activity_model.dart';
import 'package:focus_flow/models/productivity_summary.dart';
import 'package:focus_flow/models/session_model.dart';
import 'package:focus_flow/ui/colors.dart';

class ProductivityChartScreen extends StatefulWidget {
  final List<Session> sessions;
  final List<Activity> activities;

  const ProductivityChartScreen({
    super.key,
    required this.sessions,
    required this.activities,
  });

  @override
  State<ProductivityChartScreen> createState() => _ProductivityChartScreenState();
}

class _ProductivityChartScreenState extends State<ProductivityChartScreen> {
  int _touchedIndex = -1;

  @override
  Widget build(BuildContext context) {
    final summaries = buildDailyActivitySummaries(widget.sessions, widget.activities);

    if (summaries.isEmpty) {
      return const Center(child: Text('No data yet'));
    }

    final today = summaries.first;
    final productivity = toProductivitySummary(today);

    // Build a filtered map for non-zero durations
    final Map<String, Duration> dataMap = {
      'Value': productivity.valueTime,
      'Neutral': productivity.neutralTime,
      'Waste': productivity.wasteTime,
    }..removeWhere((key, value) => value.inSeconds == 0);

    // Use seconds for accurate percentage calculations
    final totalSeconds = dataMap.values.fold<int>(0, (prev, element) => prev + element.inSeconds);
    final totalSecondsDouble = totalSeconds.toDouble();

    final entries = dataMap.entries.toList();

    // Return page content (no Scaffold) so it can be embedded in HomeScreen
    return Padding(
      padding: const EdgeInsets.all(24),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (totalSeconds == 0)
              const Center(child: Text('No activity recorded today'))
            else
              SizedBox(
                height: 240,
                child: PieChart(
                  PieChartData(
                    sectionsSpace: 4,
                    centerSpaceRadius: 44,
                    startDegreeOffset: -90,
                    pieTouchData: PieTouchData(
                      touchCallback: (event, response) {
                        setState(() {
                          final idx = response?.touchedSection?.touchedSectionIndex ?? -1;
                          _touchedIndex = idx;
                        });
                      },
                    ),
                    sections: entries.asMap().entries.map((mapEntry) {
                      final idx = mapEntry.key;
                      final entry = mapEntry.value;
                      final seconds = entry.value.inSeconds;
                      final percent = totalSecondsDouble == 0
                          ? 0.0
                          : (seconds / totalSecondsDouble) * 100.0;

                      // Use minutes as a double for slice sizing (more precise than int minutes)
                      final value = (seconds / 60.0).clamp(0.1, double.infinity);

                      final isTouched = idx == _touchedIndex;

                      return PieChartSectionData(
                        value: value,
                        color: _getColor(entry.key),
                        radius: isTouched ? 44 : 36,
                        title: '${percent.toStringAsFixed(1)}%',
                        titleStyle: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: kOnPrimary,
                        ),
                      );
                    }).toList(),
                  ),
                  swapAnimationDuration: const Duration(milliseconds: 350),
                  swapAnimationCurve: Curves.easeOutCubic,
                ),
              ),

            const SizedBox(height: 20),

            // Legend
            ...entries.map((entry) {
              final percent = totalSeconds == 0
                  ? 0.0
                  : (entry.value.inSeconds / totalSecondsDouble) * 100.0;
              return _legendRow(
                color: _getColor(entry.key),
                label: entry.key,
                minutes: (entry.value.inSeconds / 60.0).round(),
                percent: percent,
              );
            }).toList(),

            const SizedBox(height: 20),

            Text(
              'Productivity Score: ${(productivity.productivityScore * 100).toStringAsFixed(1)}%',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
          ],
        ),
      ),
    );
  }

  Color _getColor(String key) {
    switch (key) {
      case 'Value':
        return kValueColor;
      case 'Neutral':
        return kNeutralColor;
      case 'Waste':
        return kWasteColor;
      default:
        return kDivider;
    }
  }

  Widget _legendRow({
    required Color color,
    required String label,
    required int minutes,
    required double percent,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(child: Text(label)),
          Text('$minutes min'),
          const SizedBox(width: 12),
          Text('${percent.toStringAsFixed(0)}%'),
        ],
      ),
    );
  }
}
