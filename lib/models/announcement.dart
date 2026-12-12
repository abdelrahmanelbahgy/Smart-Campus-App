class Announcement {
  final String title;
  final String body;
  final DateTime timestamp;
  const Announcement({
    required this.title,
    required this.body,
    required this.timestamp,
  });

  factory Announcement.fromMap(Map<dynamic, dynamic> data) => Announcement(
    title: data['title'] as String? ?? 'Campus announcement',
    body: data['body'] as String? ?? '',
    timestamp: DateTime.fromMillisecondsSinceEpoch(
      (data['timestamp'] as num?)?.toInt() ?? 0,
    ),
  );
}
