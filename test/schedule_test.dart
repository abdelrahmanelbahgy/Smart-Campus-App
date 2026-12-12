import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:smart_campus/models/class_entry.dart';
import 'package:smart_campus/services/schedule_service.dart';

void main() {
  test('Classes survive reopening and stay separate for each user', () async {
    final directory = await Directory.systemTemp.createTemp('campus_schedule_');
    Hive.init(directory.path);
    var box = await Hive.openBox<dynamic>('schedule_test');
    try {
      var service = ScheduleService(box);
      const first = ClassEntry(
        id: '1',
        course: 'Mobile Computing',
        day: 7,
        hour: 10,
        minute: 30,
        room: 'B12',
      );
      const second = ClassEntry(
        id: '2',
        course: 'Networks',
        day: 6,
        hour: 9,
        minute: 0,
        room: 'A1',
      );
      await service.save('student-a', first);
      await service.save('student-a', second);
      expect(service.getClasses('student-b'), isEmpty);
      expect(service.getClasses('student-a').map((e) => e.id), ['2', '1']);
      await box.close();
      box = await Hive.openBox<dynamic>('schedule_test');
      service = ScheduleService(box);
      expect(service.getClasses('student-a').last.timeLabel, '10:30');
      await service.save(
        'student-a',
        const ClassEntry(
          id: '1',
          course: 'Updated course',
          day: 7,
          hour: 11,
          minute: 0,
          room: 'C3',
        ),
      );
      expect(service.getClasses('student-a'), hasLength(2));
      expect(service.getClasses('student-a').last.course, 'Updated course');
      await service.delete('student-a', '1');
      await box.close();
      box = await Hive.openBox<dynamic>('schedule_test');
      expect(ScheduleService(box).getClasses('student-a').single.id, '2');

      service = ScheduleService(box);
      for (final day in [5, 4, 3, 2, 1, 7, 6]) {
        await service.save(
          'week-order',
          ClassEntry(
            id: 'day-$day',
            course: 'Course $day',
            day: day,
            hour: 10,
            minute: 30,
            room: 'A1',
          ),
        );
      }
      await service.save(
        'week-order',
        const ClassEntry(
          id: 'sunday-early',
          course: 'Early Sunday class',
          day: 7,
          hour: 9,
          minute: 0,
          room: 'B1',
        ),
      );
      final ordered = service.getClasses('week-order');
      expect(ordered.map((entry) => entry.day), [6, 7, 7, 1, 2, 3, 4, 5]);
      expect(ordered[1].id, 'sunday-early');
      expect(ordered[2].timeLabel, '10:30');
    } finally {
      await box.close();
      await directory.delete(recursive: true);
    }
  });
}
