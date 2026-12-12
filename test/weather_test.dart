import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:smart_campus/services/weather_service.dart';

void main() {
  test(
    'Weather request parses API JSON and sends the selected coordinates',
    () async {
      final service = WeatherService(
        client: MockClient((request) async {
          expect(request.url.queryParameters['latitude'], '31.20176');
          expect(request.url.queryParameters['longitude'], '29.91582');
          expect(
            request.url.queryParameters['current'],
            contains('temperature_2m'),
          );
          return http.Response(
            jsonEncode({
              'current': {
                'temperature_2m': 24,
                'wind_speed_10m': 8.5,
                'weather_code': 0,
                'time': '2026-12-11T12:00',
              },
            }),
            200,
          );
        }),
      );
      addTearDown(service.close);
      final weather = await service.fetch();
      expect(weather.temperature, 24.0);
      expect(weather.windSpeed, 8.5);
      expect(weather.description, 'Clear sky');
    },
  );

  test('An unavailable API produces a readable error', () async {
    final service = WeatherService(
      client: MockClient((_) async => http.Response('', 503)),
    );
    addTearDown(service.close);
    await expectLater(
      service.fetch(),
      throwsA(predicate((e) => e.toString().contains('unavailable'))),
    );
  });

  test('An offline request produces a connection error', () async {
    final service = WeatherService(
      client: MockClient((_) async => throw http.ClientException('offline')),
    );
    addTearDown(service.close);
    await expectLater(
      service.fetch(),
      throwsA(predicate((e) => e.toString().contains('internet connection'))),
    );
  });

  test('Unexpected JSON produces a readable error', () async {
    final service = WeatherService(
      client: MockClient((_) async => http.Response('{}', 200)),
    );
    addTearDown(service.close);
    await expectLater(
      service.fetch(),
      throwsA(predicate((e) => e.toString().contains('unexpected data'))),
    );
  });
}
