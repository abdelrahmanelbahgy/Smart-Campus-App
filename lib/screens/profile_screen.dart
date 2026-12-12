import 'package:flutter/material.dart';

import '../models/user_profile.dart';
import '../services/app_services.dart';
import '../widgets/common.dart';

class ProfileScreen extends StatefulWidget {
  final AppServices services;
  const ProfileScreen({super.key, required this.services});
  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final formKey = GlobalKey<FormState>();
  final name = TextEditingController();
  final photo = TextEditingController();
  late Future<UserProfile> profile;
  bool busy = false;

  @override
  void initState() {
    super.initState();
    profile = load();
  }

  Future<UserProfile> load() async {
    final value = await widget.services.profiles.load(
      widget.services.auth.uid!,
    );
    if (mounted) {
      name.text = value.name;
      photo.text = value.photoUrl;
    }
    return value;
  }

  Future<void> save(UserProfile current) async {
    if (!formKey.currentState!.validate()) return;
    setState(() => busy = true);
    try {
      final updated = UserProfile(
        name: name.text.trim(),
        email: current.email,
        photoUrl: photo.text.trim(),
      );
      await widget.services.profiles.update(widget.services.auth.uid!, updated);
      if (!mounted) return;
      setState(() {
        profile = Future.value(updated);
      });
      showMessage(context, 'Profile saved.');
    } catch (error) {
      if (mounted) showMessage(context, friendlyError(error));
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  void dispose() {
    name.dispose();
    photo.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<UserProfile>(
    future: profile,
    builder: (context, snapshot) {
      if (snapshot.hasError) {
        return SingleChildScrollView(
          child: ErrorPanel(
            error: snapshot.error!,
            retry: () => setState(() {
              profile = load();
            }),
          ),
        );
      }
      if (!snapshot.hasData) {
        return const Center(child: CircularProgressIndicator());
      }
      final current = snapshot.data!;
      final fallback = ColoredBox(
        color: Theme.of(context).colorScheme.primaryContainer,
        child: Center(
          child: Text(
            current.initials,
            style: Theme.of(context).textTheme.headlineMedium,
          ),
        ),
      );
      return ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Center(
            child: ClipOval(
              child: SizedBox(
                width: 96,
                height: 96,
                child: current.photoUrl.isEmpty
                    ? fallback
                    : Image.network(
                        current.photoUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (_, error, stack) => fallback,
                      ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(current.email, textAlign: TextAlign.center),
          const SizedBox(height: 24),
          Form(
            key: formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextFormField(
                  controller: name,
                  decoration: const InputDecoration(labelText: 'Full name'),
                  validator: requiredText,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: photo,
                  keyboardType: TextInputType.url,
                  decoration: const InputDecoration(
                    labelText: 'Photo URL (optional)',
                    hintText: 'https://example.com/photo.jpg',
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) return null;
                    final uri = Uri.tryParse(value.trim());
                    return uri != null &&
                            uri.scheme == 'https' &&
                            uri.host.isNotEmpty
                        ? null
                        : 'Enter a valid HTTPS image URL, or leave it empty.';
                  },
                ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: busy ? null : () => save(current),
                  child: Text(busy ? 'Saving...' : 'Save profile'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          const Divider(),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Dark mode'),
            subtitle: const Text('Saved on this device'),
            value: widget.services.settings.darkMode,
            onChanged: (value) async {
              try {
                await widget.services.settings.setDarkMode(value);
              } catch (e) {
                if (context.mounted) showMessage(context, friendlyError(e));
              }
            },
          ),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: busy
                ? null
                : () async {
                    try {
                      await widget.services.auth.logout();
                    } catch (e) {
                      if (context.mounted) {
                        showMessage(context, friendlyError(e));
                      }
                    }
                  },
            icon: const Icon(Icons.logout),
            label: const Text('Log out'),
          ),
        ],
      );
    },
  );
}
