import 'package:flutter/material.dart';
import 'package:focus_flow/ui/colors.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:focus_flow/services/notification_service.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class SettingsScreen extends StatefulWidget {
  final ThemeMode initialThemeMode;
  final ValueChanged<ThemeMode> onThemeModeChanged;

  const SettingsScreen({super.key, required this.initialThemeMode, required this.onThemeModeChanged});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late Box _settingsBox;
  bool _loading = true;
  ThemeMode _themeMode = ThemeMode.system;
  bool _dailyEnabled = false;
  TimeOfDay _dailyTime = const TimeOfDay(hour: 8, minute: 0);
  bool _notifyOnSessionEnd = false;

  // New fields for reminder text and start date
  final TextEditingController _dailyTitleController = TextEditingController();
  final TextEditingController _dailyBodyController = TextEditingController();
  DateTime _dailyStartDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    _init();
  }

  @override
  void dispose() {
    _dailyTitleController.dispose();
    _dailyBodyController.dispose();
    super.dispose();
  }

  Future<void> _init() async {
    _settingsBox = await Hive.openBox('settings');
    final themeStr = _settingsBox.get('themeMode', defaultValue: 'system') as String;
    final dailyEnabled = _settingsBox.get('daily_enabled', defaultValue: false) as bool;
    final dailyTimeStr = _settingsBox.get('daily_time', defaultValue: '08:00') as String;
    final notifyOnSessionEnd = _settingsBox.get('notify_on_session_end', defaultValue: false) as bool;
    final title = _settingsBox.get('daily_title', defaultValue: 'Time for your daily focus session') as String;
    final body = _settingsBox.get('daily_body', defaultValue: 'Keep focused and make progress!') as String;
    final startDateStr = _settingsBox.get('daily_start_date', defaultValue: '${DateTime.now().year}-${DateTime.now().month.toString().padLeft(2,'0')}-${DateTime.now().day.toString().padLeft(2,'0')}') as String;

    final parts = dailyTimeStr.split(':');
    TimeOfDay parsedTime = const TimeOfDay(hour: 8, minute: 0);
    if (parts.length == 2) {
      try {
        parsedTime = TimeOfDay(hour: int.parse(parts[0]), minute: int.parse(parts[1]));
      } catch (_) {}
    }

    DateTime parsedDate = DateTime.now();
    try {
      final dparts = startDateStr.split('-');
      if (dparts.length == 3) {
        parsedDate = DateTime(int.parse(dparts[0]), int.parse(dparts[1]), int.parse(dparts[2]));
      }
    } catch (_) {}

    setState(() {
      _themeMode = _themeFromString(themeStr);
      _dailyEnabled = dailyEnabled;
      _dailyTime = parsedTime;
      _notifyOnSessionEnd = notifyOnSessionEnd;
      _dailyTitleController.text = title;
      _dailyBodyController.text = body;
      _dailyStartDate = parsedDate;
      _loading = false;
    });

    // If daily was enabled but there is no scheduled notification (app may have been reinstalled), try scheduling
    if (_dailyEnabled) {
      await _scheduleDailyReminder(_dailyTime);
    }
  }

  ThemeMode _themeFromString(String s) {
    switch (s) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      default:
        return ThemeMode.system;
    }
  }

  String _themeToString(ThemeMode m) {
    switch (m) {
      case ThemeMode.light:
        return 'light';
      case ThemeMode.dark:
        return 'dark';
      case ThemeMode.system:
        return 'system';
    }
  }

  Future<void> _pickTime() async {
    final t = await showTimePicker(context: context, initialTime: _dailyTime);
    if (t == null) return;
    setState(() => _dailyTime = t);
    await _settingsBox.put('daily_time', '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}');
    if (_dailyEnabled) {
      await _scheduleDailyReminder(t);
    }
  }

  Future<void> _pickStartDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _dailyStartDate,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 365 * 5)),
    );
    if (picked == null) return;
    setState(() => _dailyStartDate = picked);
    await _settingsBox.put('daily_start_date', '${picked.year}-${picked.month.toString().padLeft(2,'0')}-${picked.day.toString().padLeft(2,'0')}');
    if (_dailyEnabled) await _scheduleDailyReminder(_dailyTime);
  }

  Future<void> _scheduleDailyReminder(TimeOfDay time) async {
    try {
      final plugin = NotificationService().plugin;
      final now = tz.TZDateTime.now(tz.local);
      // Use user-chosen start date for the first occurrence
      var scheduled = tz.TZDateTime(tz.local, _dailyStartDate.year, _dailyStartDate.month, _dailyStartDate.day, time.hour, time.minute);
      if (scheduled.isBefore(now)) {
        // If start date is in the past, schedule for next available time (today or tomorrow)
        scheduled = tz.TZDateTime(tz.local, now.year, now.month, now.day, time.hour, time.minute);
        if (scheduled.isBefore(now)) scheduled = scheduled.add(const Duration(days: 1));
      }

      final title = _dailyTitleController.text.isEmpty ? 'Focus Flow' : _dailyTitleController.text;
      final body = _dailyBodyController.text.isEmpty ? 'Time for your daily focus session' : _dailyBodyController.text;

      await plugin.zonedSchedule(
        1000,
        title,
        body,
        scheduled,
        NotificationDetails(
          android: AndroidNotificationDetails(
            'focus_channel',
            'Focus Reminders',
            channelDescription: 'Daily reminders',
            importance: Importance.max,
            priority: Priority.high,
          ),
          iOS: DarwinNotificationDetails(),
        ),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.time,
        payload: 'daily_reminder',
      );
    } catch (e) {
      // ignore errors but log
      // print('Failed to schedule daily reminder: $e');
    }
  }

  Future<void> _cancelDailyReminder() async {
    try {
      await NotificationService().plugin.cancel(1000);
    } catch (_) {}
  }

  Future<void> _onDailyToggleChanged(bool v) async {
    setState(() => _dailyEnabled = v);
    await _settingsBox.put('daily_enabled', v);
    // save current title/body/start date when enabling
    await _settingsBox.put('daily_title', _dailyTitleController.text);
    await _settingsBox.put('daily_body', _dailyBodyController.text);
    await _settingsBox.put('daily_start_date', '${_dailyStartDate.year}-${_dailyStartDate.month.toString().padLeft(2,'0')}-${_dailyStartDate.day.toString().padLeft(2,'0')}');
    if (v) {
      try {
        await _scheduleDailyReminder(_dailyTime);
        final scheduledText = '${_dailyStartDate.year}-${_dailyStartDate.month.toString().padLeft(2,'0')}-${_dailyStartDate.day.toString().padLeft(2,'0')} at ${_dailyTime.format(context)}';
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Daily reminder scheduled for $scheduledText')));
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Failed to schedule daily reminder')));
      }
    } else {
      try {
        await _cancelDailyReminder();
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Daily reminder canceled')));
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Failed to cancel daily reminder')));
      }
    }
  }

  Future<void> _onSessionEndToggleChanged(bool v) async {
    setState(() => _notifyOnSessionEnd = v);
    await _settingsBox.put('notify_on_session_end', v);
  }

  Future<void> _onThemeChanged(ThemeMode? v) async {
    if (v == null) return;
    setState(() => _themeMode = v);
    await _settingsBox.put('themeMode', _themeToString(v));
    widget.onThemeModeChanged(v);
  }

  Future<void> _confirmClearData() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Clear data'),
        content: const Text('This will delete all local data (activities, sessions, settings). Continue?'),
        actions: [
          TextButton(onPressed: () => Navigator.of(c).pop(false), child: const Text('Cancel')),
          ElevatedButton(onPressed: () => Navigator.of(c).pop(true), child: const Text('Confirm')),
        ],
      ),
    );
    if (ok != true) return;

    try {
      if (Hive.isBoxOpen('activities')) await Hive.box('activities').clear();
      if (Hive.isBoxOpen('sessions')) await Hive.box('sessions').clear();
      await _settingsBox.clear();
      await _cancelDailyReminder();
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Local data cleared')));
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Failed to clear data')));
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator());

    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: ListView(
          children: [
            const Text('Theme', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            DropdownButton<ThemeMode>(
              value: _themeMode,
              items: const [
                DropdownMenuItem(value: ThemeMode.system, child: Text('System')),
                DropdownMenuItem(value: ThemeMode.light, child: Text('Light')),
                DropdownMenuItem(value: ThemeMode.dark, child: Text('Dark')),
              ],
              onChanged: _onThemeChanged,
            ),
            const Divider(height: 28),
            const Text('Notifications', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Card(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              elevation: 2,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Daily reminder', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    const SizedBox(height: 8),
                    const Text('Write the title and message for your daily reminder. Pick a start date and time below — the first notification will fire on the chosen date at the selected time.'),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _dailyTitleController,
                      decoration: const InputDecoration(labelText: 'Reminder title', border: OutlineInputBorder()),
                      onChanged: (v) => _settingsBox.put('daily_title', v),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _dailyBodyController,
                      decoration: const InputDecoration(labelText: 'Reminder message', border: OutlineInputBorder()),
                      maxLines: 2,
                      onChanged: (v) => _settingsBox.put('daily_body', v),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: _pickStartDate,
                            icon: const Icon(Icons.calendar_today),
                            label: Text('Start: ${_dailyStartDate.year}-${_dailyStartDate.month.toString().padLeft(2,'0')}-${_dailyStartDate.day.toString().padLeft(2,'0')}'),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: _pickTime,
                            icon: const Icon(Icons.access_time),
                            label: Text('Time: ${_dailyTime.format(context)}'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(child: Text('Enable daily reminder', style: Theme.of(context).textTheme.bodyMedium)),
                        Switch(
                          value: _dailyEnabled,
                          onChanged: (v) => _onDailyToggleChanged(v),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
            SwitchListTile(
              title: const Text('Notify when session ends'),
              subtitle: const Text('Show a notification when a session is completed'),
              value: _notifyOnSessionEnd,
              onChanged: _onSessionEndToggleChanged,
              secondary: const Icon(Icons.notifications_active),
            ),
            const Divider(height: 28),
            ElevatedButton(
              onPressed: _confirmClearData,
              style: ElevatedButton.styleFrom(backgroundColor: kError),
              child: const Text('Clear Data', style: TextStyle(color: kOnPrimary)),
            ),
            const SizedBox(height: 12),
            const Text('About\nVersion 0.1.0\nDeveloper: You')
          ],
        ),
      ),
    );
  }
}
