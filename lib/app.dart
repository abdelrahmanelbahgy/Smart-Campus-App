import 'package:flutter/material.dart';

import 'screens/auth_screen.dart';
import 'screens/home_screen.dart';
import 'screens/schedule_screen.dart';
import 'screens/announcements_screen.dart';
import 'screens/campus_info_screen.dart';
import 'screens/profile_screen.dart';
import 'services/app_services.dart';
import 'widgets/common.dart';

class SmartCampusApp extends StatelessWidget {
  final AppServices services;
  const SmartCampusApp({super.key, required this.services});

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: services.settings,
    builder: (context, _) => MaterialApp(
      title: 'Smart Campus',
      debugShowCheckedModeBanner: false,
      theme: _theme(Brightness.light),
      darkTheme: _theme(Brightness.dark),
      themeMode: services.settings.darkMode ? ThemeMode.dark : ThemeMode.light,
      home: AnimatedBuilder(
        animation: services.auth,
        builder: (context, _) => services.auth.uid == null
            ? AuthScreen(services: services)
            : CampusShell(key: ValueKey(services.auth.uid), services: services),
      ),
    ),
  );

  ThemeData _theme(Brightness brightness) => ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: const Color(0xFF245B78),
      brightness: brightness,
    ),
    inputDecorationTheme: const InputDecorationTheme(
      border: OutlineInputBorder(),
    ),
    appBarTheme: const AppBarTheme(centerTitle: false),
  );
}

class CampusShell extends StatefulWidget {
  final AppServices services;
  const CampusShell({super.key, required this.services});
  @override
  State<CampusShell> createState() => _CampusShellState();
}

class _CampusShellState extends State<CampusShell> {
  int index = 0;
  static const titles = [
    'Home',
    'My schedule',
    'Announcements',
    'Campus weather',
    'My profile',
  ];

  @override
  Widget build(BuildContext context) {
    final services = widget.services;
    final pages = <Widget>[
      HomeScreen(onNavigate: (value) => setState(() => index = value)),
      ScheduleScreen(services: services),
      AnnouncementsScreen(services: services),
      CampusInfoScreen(service: services.weather),
      ProfileScreen(services: services),
    ];
    return Scaffold(
      appBar: AppBar(title: Text(titles[index])),
      drawer: Drawer(
        child: SafeArea(
          child: ListView(
            children: [
              const Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'Smart Campus',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
              ),
              for (var i = 0; i < titles.length; i++)
                ListTile(
                  selected: index == i,
                  title: Text(titles[i]),
                  leading: Icon(
                    [
                      Icons.home_outlined,
                      Icons.calendar_month_outlined,
                      Icons.campaign_outlined,
                      Icons.cloud_outlined,
                      Icons.person_outline,
                    ][i],
                  ),
                  onTap: () {
                    setState(() => index = i);
                    Navigator.pop(context);
                  },
                ),
            ],
          ),
        ),
      ),
      body: Column(
        children: [
          if (services.demo) const DemoNotice(),
          Expanded(
            child: IndexedStack(index: index, children: pages),
          ),
        ],
      ),
    );
  }
}
