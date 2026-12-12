import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:smart_campus/app.dart';
import 'package:smart_campus/services/app_services.dart';
import 'package:smart_campus/services/settings_service.dart';
import 'package:smart_campus/services/weather_service.dart';

void main() {
  late Box<dynamic> box;
  late AppServices services;
  late SharedPreferences preferences;

  setUp(() async {
    box = MemoryBox();
    SharedPreferences.setMockInitialValues({});
    preferences = await SharedPreferences.getInstance();
    services = AppServices(
      box,
      preferences,
      demo: true,
      weather: WeatherService(
        client: MockClient(
          (_) async => http.Response(
            '{"current":{"temperature_2m":22.5,"wind_speed_10m":8,"weather_code":0,"time":"2026-12-11T12:00"}}',
            200,
          ),
        ),
      ),
    );
  });

  tearDown(() async {
    services.dispose();
    await box.close();
  });

  Future<void> openDemo(WidgetTester tester) async {
    await tester.pumpWidget(SmartCampusApp(services: services));
    await tester.tap(find.text('Open demo'));
    await tester.pumpAndSettle();
  }

  Future<void> navigate(WidgetTester tester, String title) async {
    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.widgetWithText(ListTile, title),
      100,
      scrollable: find
          .descendant(
            of: find.byType(Drawer),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.ensureVisible(find.widgetWithText(ListTile, title));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ListTile, title));
    await tester.pumpAndSettle();
    expect(
      find.descendant(of: find.byType(AppBar), matching: find.text(title)),
      findsOneWidget,
    );
  }

  testWidgets(
    'Demo navigation, schedule CRUD, profile, theme and logout work',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await openDemo(tester);
      expect(find.text('Welcome to campus'), findsOneWidget);
      await navigate(tester, 'My schedule');
      await tester.tap(find.text('Add class'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byType(TextFormField).at(0),
        'Mobile Computing',
      );
      await tester.enterText(find.byType(TextFormField).at(1), 'B12');
      await tester.tap(find.text('Save class'));
      await tester.pumpAndSettle();
      expect(find.text('Mobile Computing'), findsOneWidget);
      await tester.tap(find.text('Edit'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextFormField).at(0), 'Mobile Lab');
      await tester.tap(find.text('Save class'));
      await tester.pumpAndSettle();
      expect(find.text('Mobile Lab'), findsOneWidget);
      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
      await tester.pumpAndSettle();
      expect(services.schedule.getClasses('demo-student'), isEmpty);
      await navigate(tester, 'Announcements');
      expect(find.text('Welcome to Smart Campus'), findsOneWidget);
      await navigate(tester, 'Campus weather');
      expect(find.text('22.5 °C'), findsOneWidget);
      await navigate(tester, 'My profile');
      await tester.enterText(
        find.byType(TextFormField).at(0),
        'Campus Student',
      );
      await tester.tap(find.text('Save profile'));
      await tester.pumpAndSettle();
      expect(
        (await services.profiles.load('demo-student')).name,
        'Campus Student',
      );
      await tester.tap(find.byType(Switch));
      await tester.pumpAndSettle();
      expect(SettingsService(preferences).darkMode, isTrue);
      await tester.ensureVisible(find.text('Log out'));
      await tester.tap(find.text('Log out'));
      await tester.pumpAndSettle();
      expect(find.text('Open demo'), findsOneWidget);
      expect(preferences.getBool('demo_signed_in'), isFalse);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets('Screens support large text on a narrow phone', (tester) async {
    tester.view.physicalSize = const Size(320, 740);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await services.auth.enterDemo();
    await tester.pumpWidget(SmartCampusApp(services: services));
    await tester.pumpAndSettle();
    for (final title in [
      'My schedule',
      'Announcements',
      'Campus weather',
      'My profile',
    ]) {
      await navigate(tester, title);
      expect(tester.takeException(), isNull, reason: title);
    }
    await tester.pumpWidget(const SizedBox());
  });
}

// Widget tests use memory; schedule_test.dart verifies real disk persistence.
class MemoryBox extends Fake implements Box<dynamic> {
  final Map<dynamic, dynamic> data = {};
  final events = StreamController<BoxEvent>.broadcast();

  @override
  dynamic get(dynamic key, {dynamic defaultValue}) => data[key] ?? defaultValue;

  @override
  Future<void> put(dynamic key, dynamic value) async {
    data[key] = value;
    events.add(BoxEvent(key, value, false));
  }

  @override
  Stream<BoxEvent> watch({dynamic key}) =>
      events.stream.where((event) => key == null || event.key == key);

  @override
  Future<void> close() async {
    await events.close();
  }
}
