import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../models/class_entry.dart';
import '../services/app_services.dart';
import '../widgets/common.dart';
import 'class_form_screen.dart';

class ScheduleScreen extends StatelessWidget {
  final AppServices services;
  const ScheduleScreen({super.key, required this.services});

  @override
  Widget build(BuildContext context) {
    final uid = services.auth.uid!;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text('Saved on this device. Available offline.'),
              const SizedBox(height: 12),
              FilledButton.icon(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute<void>(
                    builder: (_) =>
                        ClassFormScreen(service: services.schedule, uid: uid),
                  ),
                ),
                icon: const Icon(Icons.add),
                label: const Text('Add class'),
              ),
            ],
          ),
        ),
        Expanded(
          child: ValueListenableBuilder<Box<dynamic>>(
            valueListenable: services.schedule.listen(uid),
            builder: (context, box, _) {
              final classes = services.schedule.getClasses(uid);
              if (classes.isEmpty) {
                return const Center(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: Text(
                      'No classes yet. Add your first class above.',
                      textAlign: TextAlign.center,
                    ),
                  ),
                );
              }
              return ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: classes.length,
                itemBuilder: (context, index) {
                  final entry = classes[index];
                  return Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            entry.course,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '${ClassEntry.days[entry.day - 1]} at ${entry.timeLabel}',
                          ),
                          Text('Room: ${entry.room}'),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            children: [
                              TextButton.icon(
                                onPressed: () => Navigator.push(
                                  context,
                                  MaterialPageRoute<void>(
                                    builder: (_) => ClassFormScreen(
                                      service: services.schedule,
                                      uid: uid,
                                      entry: entry,
                                    ),
                                  ),
                                ),
                                icon: const Icon(Icons.edit_outlined),
                                label: const Text('Edit'),
                              ),
                              TextButton.icon(
                                onPressed: () => delete(context, uid, entry),
                                icon: const Icon(Icons.delete_outline),
                                label: const Text('Delete'),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }

  Future<void> delete(
    BuildContext context,
    String uid,
    ClassEntry entry,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete class?'),
        content: Text('Remove ${entry.course} from your schedule?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await services.schedule.delete(uid, entry.id);
    } catch (error) {
      if (context.mounted) showMessage(context, friendlyError(error));
    }
  }
}
