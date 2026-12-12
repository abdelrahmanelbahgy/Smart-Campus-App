import 'package:flutter/material.dart';

import '../models/weather.dart';
import '../services/weather_service.dart';
import '../widgets/common.dart';

class CampusInfoScreen extends StatefulWidget {
  final WeatherService service;
  const CampusInfoScreen({super.key, required this.service});
  @override
  State<CampusInfoScreen> createState() => _CampusInfoScreenState();
}

class _CampusInfoScreenState extends State<CampusInfoScreen> {
  late Future<Weather> weather;
  @override
  void initState() {
    super.initState();
    weather = widget.service.fetch();
  }

  void refresh() => setState(() {
    weather = widget.service.fetch();
  });

  @override
  Widget build(BuildContext context) => FutureBuilder<Weather>(
    future: weather,
    builder: (context, snapshot) {
      if (snapshot.connectionState != ConnectionState.done) {
        return const Center(child: CircularProgressIndicator());
      }
      if (snapshot.hasError) {
        return SingleChildScrollView(
          child: ErrorPanel(error: snapshot.error!, retry: refresh),
        );
      }
      if (!snapshot.hasData) {
        return const Center(child: CircularProgressIndicator());
      }
      final current = snapshot.data!;
      return ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            WeatherService.location,
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 8),
          const Text('Current weather for the selected campus area.'),
          const SizedBox(height: 24),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.cloud_outlined,
                    size: 48,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    '${current.temperature.toStringAsFixed(1)} °C',
                    style: Theme.of(context).textTheme.headlineLarge,
                  ),
                  const SizedBox(height: 8),
                  Text(current.description),
                  const SizedBox(height: 12),
                  Text('Wind: ${current.windSpeed.toStringAsFixed(1)} km/h'),
                  Text(
                    'Observation: ${current.time.replaceFirst('T', ' ')} (local)',
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: refresh,
            icon: const Icon(Icons.refresh),
            label: const Text('Refresh weather'),
          ),
          const SizedBox(height: 16),
          const SelectableText(
            'Weather data: Open-Meteo.com\nhttps://open-meteo.com/',
          ),
        ],
      );
    },
  );
}
