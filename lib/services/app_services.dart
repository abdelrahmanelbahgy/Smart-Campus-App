import 'package:hive/hive.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'announcement_service.dart';
import 'auth_service.dart';
import 'profile_service.dart';
import 'schedule_service.dart';
import 'settings_service.dart';
import 'weather_service.dart';

class AppServices {
  final bool demo;
  late final AuthService auth;
  late final ProfileService profiles;
  late final ScheduleService schedule;
  late final SettingsService settings;
  late final AnnouncementService announcements;
  final WeatherService weather;

  AppServices(
    Box<dynamic> box,
    SharedPreferences preferences, {
    required this.demo,
    WeatherService? weather,
  }) : weather = weather ?? WeatherService() {
    auth = AuthService(preferences, demo: demo);
    profiles = ProfileService(box, demo: demo);
    schedule = ScheduleService(box);
    settings = SettingsService(preferences);
    announcements = AnnouncementService(demo: demo);
  }

  void dispose() {
    auth.dispose();
    settings.dispose();
    weather.close();
  }
}
