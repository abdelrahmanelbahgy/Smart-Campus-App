import 'package:flutter/material.dart';

import '../models/announcement.dart';
import '../services/app_services.dart';
import '../widgets/common.dart';

class AnnouncementsScreen extends StatefulWidget {
  final AppServices services;
  const AnnouncementsScreen({super.key, required this.services});
  @override
  State<AnnouncementsScreen> createState() => _AnnouncementsScreenState();
}

class _AnnouncementsScreenState extends State<AnnouncementsScreen> {
  late Stream<List<Announcement>> announcements;
  @override
  void initState() {
    super.initState();
    announcements = widget.services.announcements.watch();
  }

  @override
  Widget build(BuildContext context) => StreamBuilder<List<Announcement>>(
    stream: announcements,
    builder: (context, snapshot) {
      if (snapshot.hasError) {
        return SingleChildScrollView(
          child: ErrorPanel(
            error: snapshot.error!,
            retry: () => setState(
              () => announcements = widget.services.announcements.watch(),
            ),
          ),
        );
      }
      if (!snapshot.hasData) {
        return const Center(child: CircularProgressIndicator());
      }
      if (snapshot.data!.isEmpty) {
        return const Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Text('No announcements yet. Check back soon.'),
          ),
        );
      }
      return ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            widget.services.demo
                ? 'Sample campus updates'
                : 'Live campus updates',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 12),
          for (final item in snapshot.data!)
            Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.title,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    Text(item.body),
                    const SizedBox(height: 12),
                    Text(
                      item.timestamp.toLocal().toString().substring(0, 16),
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ),
        ],
      );
    },
  );
}
