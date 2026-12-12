import 'package:firebase_database/firebase_database.dart';
import 'package:firebase_core/firebase_core.dart';

import '../models/announcement.dart';

class AnnouncementService {
  final bool demo;
  AnnouncementService({required this.demo});

  Stream<List<Announcement>> watch() {
    if (demo) {
      return Stream.value([
        Announcement(
          title: 'Welcome to Smart Campus',
          body: 'These are sample announcements. Connect Firebase to see live updates.',
          timestamp: DateTime(2026, 10, 1, 9),
        ),
        Announcement(
          title: 'Library opening hours',
          body: 'Sample: The library is open from 9 AM to 5 PM.',
          timestamp: DateTime(2026, 10, 1, 8),
        ),
      ]);
    }
    const databaseUrl = String.fromEnvironment('FIREBASE_DATABASE_URL');
    final database = databaseUrl.isEmpty
        ? FirebaseDatabase.instance
        : FirebaseDatabase.instanceFor(
            app: Firebase.app(),
            databaseURL: databaseUrl,
          );
    return database.ref('announcements').orderByChild('timestamp').onValue.map((
      event,
    ) {
      final items = event.snapshot.children
          .where((child) => child.value is Map)
          .map((child) => Announcement.fromMap(child.value as Map))
          .toList();
      items.sort((a, b) => b.timestamp.compareTo(a.timestamp));
      return items;
    });
  }
}
