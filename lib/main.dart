import 'package:flutter/material.dart';

import 'pages/dashboard_page.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ChampionshipApp());
}

class ChampionshipApp extends StatelessWidget {
  const ChampionshipApp({super.key});

  @override
  Widget build(BuildContext context) {
    const violet = Color(0xFFADA5FF);
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Championship',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
            seedColor: violet, brightness: Brightness.dark),
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFF0C1020),
        appBarTheme: const AppBarTheme(
          backgroundColor: const Color(0xFF0C1020),
          foregroundColor: Colors.white,
          centerTitle: false,
        ),
        cardTheme: CardThemeData(
          color: const Color(0xFF1B2338),
          elevation: 1,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
      home: const DashboardPage(),
    );
  }
}
