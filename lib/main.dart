import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'firebase_options.dart';
import 'services/app_services.dart';

const demoMode = bool.fromEnvironment('DEMO_MODE', defaultValue: true);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Hive.initFlutter();
    final box = await Hive.openBox<dynamic>('smart_campus');
    final preferences = await SharedPreferences.getInstance();
    if (!demoMode) {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
    }
    runApp(
      SmartCampusApp(services: AppServices(box, preferences, demo: demoMode)),
    );
  } catch (error) {
    runApp(
      MaterialApp(
        home: Scaffold(
          appBar: AppBar(title: const Text('Setup needed')),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: SelectableText(
              'Smart Campus could not start.\n\nFor a preview, use DEMO_MODE=true.\n'
              'For Firebase, follow docs/SETUP_AR.md first.\n\n$error',
            ),
          ),
        ),
      ),
    );
  }
}
