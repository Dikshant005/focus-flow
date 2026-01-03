import 'dart:async';

import 'package:flutter/material.dart';
import 'package:focus_flow/viewmodels/session_viewmodel.dart';
import 'package:focus_flow/viewmodels/activity_viewmodel.dart';
import 'package:focus_flow/models/activity_model.dart';
import 'package:focus_flow/models/activity_type.dart';
import 'package:focus_flow/ui/colors.dart';

class SessionsScreen extends StatefulWidget {
  const SessionsScreen({super.key});

  @override
  State<SessionsScreen> createState() => _SessionsScreenState();
}

class _SessionsScreenState extends State<SessionsScreen> {
  final _svm = SessionViewModel();
  final _avm = ActivityViewModel();
  String? _selectedActivityId;
  Timer? _ticker;
  Duration _elapsed = Duration.zero;

  @override
  void initState() {
    super.initState();
    // start a timer to update elapsed display
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      final e = _svm.getActiveSessionElapsed();
      setState(() {
        _elapsed = e ?? Duration.zero;
      });
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  Future<void> _startSession() async {
    if (_selectedActivityId == null) return;
    await _svm.start(_selectedActivityId!);
    setState(() {});
  }

  Future<void> _endSession() async {
    await _svm.end();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final activities = _avm.activities;
    final sessions = _svm.getAll();
    final active = _svm.getActiveSession();

    // ensure dropdown default
    if (_selectedActivityId == null && activities.isNotEmpty) {
      _selectedActivityId = activities.first.id;
    }

    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Controls - styled
            Card(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Start a session', style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            decoration: InputDecoration(
                              contentPadding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                            ),
                            isExpanded: true,
                            value: _selectedActivityId,
                            items: activities
                                .map((a) => DropdownMenuItem(
                                    value: a.id,
                                    child: Row(children: [
                                      CircleAvatar(radius: 10, backgroundColor: Color(a.colorValue == 0 ? kDefaultActivityColor.value : a.colorValue)),
                                      const SizedBox(width: 8),
                                      Text(a.name, overflow: TextOverflow.ellipsis),
                                    ])))
                                .toList(),
                            onChanged: (v) => setState(() => _selectedActivityId = v),
                          ),
                        ),
                        const SizedBox(width: 8),
                        ElevatedButton.icon(
                          onPressed: activities.isEmpty ? null : _startSession,
                          icon: const Icon(Icons.play_arrow),
                          label: const Text('Start'),
                          style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
                        ),
                        const SizedBox(width: 8),
                        OutlinedButton.icon(
                          onPressed: active == null ? null : _endSession,
                          icon: const Icon(Icons.stop),
                          label: const Text('End'),
                          style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 12),

            // Active session display - prominent
            if (active != null) ...[
              Card(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                elevation: 4,
                child: Row(
                  children: [
                    // colored strip
                    Container(width: 6, height: 110, decoration: BoxDecoration(color: activities.firstWhere((a) => a.id == active.activityId, orElse: () => Activity(id: 'unknown', name: 'Unknown', type: ActivityType.neutral, colorValue: 0)).colorValue == 0 ? kDefaultActivityColor : Color(activities.firstWhere((a) => a.id == active.activityId).colorValue), borderRadius: const BorderRadius.only(topLeft: Radius.circular(12), bottomLeft: Radius.circular(12)))),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              activities.firstWhere((a) => a.id == active.activityId, orElse: () => Activity(id: 'unknown', name: 'Unknown', type: ActivityType.neutral, colorValue: 0)).name,
                              style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 6),
                            Text(activities.firstWhere((a) => a.id == active.activityId, orElse: () => Activity(id: 'unknown', name: 'Unknown', type: ActivityType.neutral, colorValue: 0)).type.name, style: Theme.of(context).textTheme.bodySmall),
                            const SizedBox(height: 8),
                            Text(_formatDuration(_elapsed), style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
                          ],
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(right: 12),
                      child: ElevatedButton.icon(
                        onPressed: _endSession,
                        icon: const Icon(Icons.stop_circle),
                        label: const Text('End'),
                        style: ElevatedButton.styleFrom(backgroundColor: kError, padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
                      ),
                    )
                  ],
                ),
              ),
            ] else ...[
              Card(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                elevation: 1,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      const Icon(Icons.info_outline),
                      const SizedBox(width: 8),
                      Expanded(child: Text('No active session. Start one using the controls above.')),
                    ],
                  ),
                ),
              ),
            ],

            const SizedBox(height: 12),

            // Recent sessions - nicer cards
            Expanded(
              child: sessions.isEmpty
                  ? Center(child: Text('No sessions recorded yet', style: Theme.of(context).textTheme.bodyMedium))
                  : ListView.separated(
                      itemCount: sessions.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 8),
                      itemBuilder: (context, i) {
                        final s = sessions[i];
                        final activity = activities.firstWhere((a) => a.id == s.activityId, orElse: () => Activity(id: 'unknown', name: 'Unknown', type: ActivityType.neutral, colorValue: 0));
                        final duration = s.endTime != null ? s.endTime!.difference(s.startTime) : DateTime.now().difference(s.startTime);
                        final isValue = activity.type == ActivityType.value;
                        return Card(
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          elevation: isValue ? 4 : 2,
                          child: ListTile(
                            contentPadding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
                            leading: CircleAvatar(radius: 20, backgroundColor: Color(activity.colorValue == 0 ? kDefaultActivityColor.value : activity.colorValue), child: Text(activity.name.isNotEmpty ? activity.name[0].toUpperCase() : '?', style: const TextStyle(color: kOnPrimary))),
                            title: Text(activity.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                            subtitle: Text('${_formatTime(s.startTime)} → ${s.endTime != null ? _formatTime(s.endTime!) : 'RUNNING'}'),
                            trailing: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(_formatDuration(duration), style: const TextStyle(fontWeight: FontWeight.bold)),
                                const SizedBox(height: 4),
                                if (isValue) const Icon(Icons.star, color: kWarning, size: 18) else const SizedBox.shrink(),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatTime(DateTime t) {
    final local = t.toLocal();
    final hh = local.hour.toString().padLeft(2, '0');
    final mm = local.minute.toString().padLeft(2, '0');
    return '$hh:$mm';
  }

  String _formatDuration(Duration d) {
    if (d.inHours > 0) return '${d.inHours}h ${d.inMinutes.remainder(60)}m';
    if (d.inMinutes > 0) return '${d.inMinutes}m ${d.inSeconds.remainder(60)}s';
    return '${d.inSeconds}s';
  }
}
