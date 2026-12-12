import 'package:flutter/material.dart';

class HomeScreen extends StatelessWidget {
  final ValueChanged<int> onNavigate;
  const HomeScreen({super.key, required this.onNavigate});

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(20),
    children: [
      Text(
        'Welcome to campus',
        style: Theme.of(context).textTheme.headlineSmall,
      ),
      const SizedBox(height: 8),
      const Text(
        'Keep your classes, campus updates and profile close at hand.',
      ),
      const SizedBox(height: 24),
      _card(
        context,
        Icons.calendar_month_outlined,
        'My schedule',
        'Add and manage classes, even offline.',
        1,
      ),
      _card(
        context,
        Icons.campaign_outlined,
        'Announcements',
        'Follow the latest campus updates.',
        2,
      ),
      _card(
        context,
        Icons.cloud_outlined,
        'Campus weather',
        'Check current weather before heading out.',
        3,
      ),
      _card(
        context,
        Icons.person_outline,
        'My profile',
        'Edit your name, photo and app theme.',
        4,
      ),
      const SizedBox(height: 16),
      const Text(
        'Tip: Your class schedule is stored on this device and works without an internet connection.',
      ),
    ],
  );

  Widget _card(
    BuildContext context,
    IconData icon,
    String title,
    String body,
    int index,
  ) => Card(
    margin: const EdgeInsets.only(bottom: 12),
    child: InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () => onNavigate(index),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: Theme.of(context).colorScheme.primary, size: 30),
            const SizedBox(height: 10),
            Text(title, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 4),
            Text(body),
          ],
        ),
      ),
    ),
  );
}
