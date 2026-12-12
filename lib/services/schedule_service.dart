import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../models/class_entry.dart';

class ScheduleService {
  final Box<dynamic> box;
  ScheduleService(this.box);

  ValueListenable<Box<dynamic>> listen(String uid) =>
      box.listenable(keys: ['schedule_$uid']);

  List<ClassEntry> getClasses(String uid) {
    final saved = box.get('schedule_$uid', defaultValue: <dynamic>[]) as List;
    final classes = saved
        .map((item) => ClassEntry.fromMap(item as Map))
        .toList();
    classes.sort((a, b) {
      final day = ClassEntry.dayOrder
          .indexOf(a.day)
          .compareTo(ClassEntry.dayOrder.indexOf(b.day));
      return day != 0
          ? day
          : (a.hour * 60 + a.minute).compareTo(b.hour * 60 + b.minute);
    });
    return classes;
  }

  Future<void> save(String uid, ClassEntry entry) async {
    final classes = getClasses(uid);
    final index = classes.indexWhere((item) => item.id == entry.id);
    if (index == -1) {
      classes.add(entry);
    } else {
      classes[index] = entry;
    }
    await box.put(
      'schedule_$uid',
      classes.map((item) => item.toMap()).toList(),
    );
  }

  Future<void> delete(String uid, String id) async {
    final classes = getClasses(uid)..removeWhere((item) => item.id == id);
    await box.put(
      'schedule_$uid',
      classes.map((item) => item.toMap()).toList(),
    );
  }
}
