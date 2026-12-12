import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:smart_campus/screens/campus_info_screen.dart';
import 'package:smart_campus/services/weather_service.dart';

void main() {
  testWidgets('Weather shows loading on initial fetch, refresh and retry', (
    tester,
  ) async {
    final requests = <Completer<http.Response>>[];
    final service = WeatherService(
      client: MockClient((_) {
        final response = Completer<http.Response>();
        requests.add(response);
        return response.future;
      }),
    );
    addTearDown(service.close);

    http.Response success(double temperature) => http.Response(
      jsonEncode({
        'current': {
          'temperature_2m': temperature,
          'wind_speed_10m': 8,
          'weather_code': 0,
          'time': '2026-12-11T12:00',
        },
      }),
      200,
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: CampusInfoScreen(service: service)),
      ),
    );
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(requests, hasLength(1));
    requests[0].complete(success(22.5));
    await tester.pumpAndSettle();
    expect(find.text('22.5 °C'), findsOneWidget);

    await tester.tap(find.text('Refresh weather'));
    await tester.pump();
    expect(requests, hasLength(2));
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('22.5 °C'), findsNothing);
    requests[1].complete(http.Response('', 503));
    await tester.pumpAndSettle();
    expect(find.text('Retry'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);

    await tester.tap(find.text('Retry'));
    await tester.pump();
    expect(requests, hasLength(3));
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('Retry'), findsNothing);
    requests[2].complete(success(24.5));
    await tester.pumpAndSettle();
    expect(find.text('24.5 °C'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
  });
}
