class ClassEntry {
  final String id;
  final String course;
  final int day;
  final int hour;
  final int minute;
  final String room;

  const ClassEntry({
    required this.id,
    required this.course,
    required this.day,
    required this.hour,
    required this.minute,
    required this.room,
  });

  static const days = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];

  // Keep stored weekday numbers unchanged; display the week from Saturday.
  static const dayOrder = [6, 7, 1, 2, 3, 4, 5];

  factory ClassEntry.fromMap(Map<dynamic, dynamic> data) => ClassEntry(
    id: data['id'] as String,
    course: data['course'] as String,
    day: data['day'] as int,
    hour: data['hour'] as int,
    minute: data['minute'] as int,
    room: data['room'] as String,
  );

  Map<String, dynamic> toMap() => {
    'id': id,
    'course': course,
    'day': day,
    'hour': hour,
    'minute': minute,
    'room': room,
  };

  String get timeLabel =>
      '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';
}
