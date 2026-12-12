import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/weather.dart';

class WeatherService {
  final http.Client client;
  WeatherService({http.Client? client}) : client = client ?? http.Client();

  // Change these coordinates and the location label for your campus.
  static const location = 'Alexandria';
  static const latitude = 31.20176;
  static const longitude = 29.91582;

  Future<Weather> fetch() async {
    final uri = Uri.https('api.open-meteo.com', '/v1/forecast', {
      'latitude': '$latitude',
      'longitude': '$longitude',
      'current': 'temperature_2m,weather_code,wind_speed_10m',
      'timezone': 'auto',
    });
    try {
      final response = await client
          .get(uri)
          .timeout(const Duration(seconds: 15));
      if (response.statusCode != 200) {
        throw Exception('Weather service is unavailable. Please retry.');
      }
      return Weather.fromJson(
        jsonDecode(response.body) as Map<String, dynamic>,
      );
    } on TimeoutException {
      throw Exception(
        'The request took too long. Check your connection and retry.',
      );
    } on http.ClientException {
      throw Exception(
        'Cannot connect. Check your internet connection and retry.',
      );
    } on FormatException {
      throw Exception('The weather response could not be read. Please retry.');
    } on TypeError {
      throw Exception(
        'The weather service returned unexpected data. Please retry.',
      );
    }
  }

  void close() => client.close();
}
