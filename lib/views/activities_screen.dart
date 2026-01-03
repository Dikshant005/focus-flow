import 'package:flutter/material.dart';
import 'package:focus_flow/viewmodels/activity_viewmodel.dart';
import 'package:focus_flow/models/activity_model.dart';
import 'package:focus_flow/models/activity_type.dart';
import 'package:focus_flow/ui/colors.dart';
import 'package:uuid/uuid.dart';

class ActivitiesScreen extends StatefulWidget {
  const ActivitiesScreen({super.key});

  @override
  State<ActivitiesScreen> createState() => _ActivitiesScreenState();
}

class _ActivitiesScreenState extends State<ActivitiesScreen> {
  final _vm = ActivityViewModel();
  final _nameCtrl = TextEditingController();
  ActivityType _type = ActivityType.neutral;
  final _uuid = const Uuid();
  final List<int> _presetColors = [kPresetGreen.value, kPresetAmber.value, kPresetRed.value, kDefaultActivityColor.value];
  int _selectedColor = kDefaultActivityColor.value;

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  Future<void> _addActivity() async {
    final name = _nameCtrl.text.trim();
    if (name.isEmpty) return;
    final activity = Activity(id: _uuid.v4(), name: name, type: _type, colorValue: _selectedColor);
    await _vm.addActivity(activity);
    _nameCtrl.clear();
    setState(() {});
  }

  Future<void> _editActivity(Activity a) async {
    final nameCtrl = TextEditingController(text: a.name);
    ActivityType type = a.type;
    int color = a.colorValue == 0 ? _presetColors.first : a.colorValue;
    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Edit activity'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Name')),
            const SizedBox(height: 8),
            DropdownButton<ActivityType>(value: type, items: ActivityType.values.map((t) => DropdownMenuItem(value: t, child: Text(t.name))).toList(), onChanged: (v) { if (v!=null) type = v; }),
            const SizedBox(height: 8),
            Wrap(spacing: 8, children: _presetColors.map((c) => GestureDetector(onTap: () => color = c, child: Container(width: 28, height: 28, decoration: BoxDecoration(color: Color(c), shape: BoxShape.circle)))) .toList()),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(onPressed: () async {
            final updated = Activity(id: a.id, name: nameCtrl.text.trim(), type: type, colorValue: color);
            await _vm.updateActivity(updated);
            Navigator.pop(ctx);
            setState(() {});
          }, child: const Text('Save')),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final activities = _vm.activities;
    return Scaffold(
      appBar: AppBar(title: const Text('Activities')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Add activity card
            Card(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              elevation: 3,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _nameCtrl,
                            decoration: InputDecoration(
                              labelText: 'Activity name',
                              prefixIcon: const Icon(Icons.edit),
                              isDense: true,
                              filled: true,
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        DropdownButton<ActivityType>(
                          value: _type,
                          items: ActivityType.values.map((t) => DropdownMenuItem(value: t, child: Text(t.name))).toList(),
                          onChanged: (v) {
                            if (v != null) setState(() => _type = v);
                          },
                        ),
                      ],
                    ),

                    const SizedBox(height: 12),

                    // color presets
                    Row(
                      children: [
                        const Text('Color:'),
                        const SizedBox(width: 8),
                        Wrap(
                          spacing: 8,
                          children: _presetColors.map((c) {
                            final selected = _selectedColor == c;
                            return GestureDetector(
                              onTap: () => setState(() => _selectedColor = c),
                              child: Container(
                                padding: selected ? const EdgeInsets.all(3) : EdgeInsets.zero,
                                decoration: selected
                                    ? BoxDecoration(borderRadius: BorderRadius.circular(20), border: Border.all(color: Theme.of(context).colorScheme.primary, width: 2))
                                    : null,
                                child: CircleAvatar(radius: 14, backgroundColor: Color(c)),
                              ),
                            );
                          }).toList(),
                        ),
                        const Spacer(),
                        ElevatedButton.icon(
                          onPressed: _addActivity,
                          icon: const Icon(Icons.save),
                          label: const Text('Save'),
                          style: ElevatedButton.styleFrom(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 12),

            // Activities list
            Expanded(
              child: activities.isEmpty
                  ? Center(child: Text('No activities yet. Tap Save to add one.', style: Theme.of(context).textTheme.bodyMedium))
                  : ListView.separated(
                      itemCount: activities.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 8),
                      itemBuilder: (context, i) {
                        final a = activities[i];
                        final color = Color(a.colorValue == 0 ? _presetColors.first : a.colorValue);
                        return Card(
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          elevation: 2,
                          child: ListTile(
                            contentPadding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
                            leading: CircleAvatar(radius: 20, backgroundColor: color, child: Text(a.name.isNotEmpty ? a.name[0].toUpperCase() : '?', style: const TextStyle(color: kOnPrimary))),
                            title: Text(a.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                            subtitle: Text(a.type.name),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.edit),
                                  onPressed: () => _editActivity(a),
                                  tooltip: 'Edit',
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete_outline),
                                  onPressed: () async {
                                    final ok = await showDialog<bool>(
                                        context: context,
                                        builder: (ctx) => AlertDialog(
                                              title: const Text('Delete activity'),
                                              content: const Text('Delete this activity? This will not remove past sessions.'),
                                              actions: [
                                                TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
                                                ElevatedButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Delete')),
                                              ],
                                            ));
                                    if (ok == true) {
                                      await _vm.deleteActivityById(a.id);
                                      setState(() {});
                                    }
                                  },
                                  tooltip: 'Delete',
                                ),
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
}
