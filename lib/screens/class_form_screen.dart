import 'package:flutter/material.dart';

import '../models/class_entry.dart';
import '../services/schedule_service.dart';
import '../widgets/common.dart';

class ClassFormScreen extends StatefulWidget {
  final ScheduleService service;
  final String uid;
  final ClassEntry? entry;
  const ClassFormScreen({
    super.key,
    required this.service,
    required this.uid,
    this.entry,
  });
  @override
  State<ClassFormScreen> createState() => _ClassFormScreenState();
}

class _ClassFormScreenState extends State<ClassFormScreen> {
  final formKey = GlobalKey<FormState>();
  final course = TextEditingController();
  final room = TextEditingController();
  int day = ClassEntry.dayOrder.first;
  TimeOfDay time = const TimeOfDay(hour: 9, minute: 0);
  bool busy = false;

  @override
  void initState() {
    super.initState();
    final entry = widget.entry;
    if (entry != null) {
      course.text = entry.course;
      room.text = entry.room;
      day = entry.day;
      time = TimeOfDay(hour: entry.hour, minute: entry.minute);
    }
  }

  Future<void> save() async {
    if (!formKey.currentState!.validate()) return;
    setState(() => busy = true);
    try {
      await widget.service.save(
        widget.uid,
        ClassEntry(
          id:
              widget.entry?.id ??
              DateTime.now().microsecondsSinceEpoch.toString(),
          course: course.text.trim(),
          day: day,
          hour: time.hour,
          minute: time.minute,
          room: room.text.trim(),
        ),
      );
      if (mounted) Navigator.pop(context);
    } catch (error) {
      if (mounted) {
        setState(() => busy = false);
        showMessage(context, friendlyError(error));
      }
    }
  }

  @override
  void dispose() {
    course.dispose();
    room.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(widget.entry == null ? 'Add class' : 'Edit class'),
    ),
    body: Form(
      key: formKey,
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          TextFormField(
            controller: course,
            decoration: const InputDecoration(labelText: 'Course name'),
            validator: requiredText,
          ),
          const SizedBox(height: 20),
          DropdownButtonFormField<int>(
            initialValue: day,
            isExpanded: true,
            decoration: const InputDecoration(labelText: 'Day'),
            items: [
              for (final i in ClassEntry.dayOrder)
                DropdownMenuItem(value: i, child: Text(ClassEntry.days[i - 1])),
            ],
            onChanged: (value) => setState(() => day = value!),
          ),
          const SizedBox(height: 20),
          OutlinedButton.icon(
            onPressed: () async {
              final selected = await showTimePicker(
                context: context,
                initialTime: time,
              );
              if (selected != null && mounted) setState(() => time = selected);
            },
            icon: const Icon(Icons.access_time),
            label: Text('Time: ${time.format(context)}'),
          ),
          const SizedBox(height: 20),
          TextFormField(
            controller: room,
            decoration: const InputDecoration(labelText: 'Room'),
            validator: requiredText,
          ),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: busy ? null : save,
            child: Text(busy ? 'Saving...' : 'Save class'),
          ),
        ],
      ),
    ),
  );
}
