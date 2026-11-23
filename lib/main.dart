import 'package:flutter/material.dart';
import 'screens/cinema_map_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const CinemaSpatialMapApp());
}

class CinemaSpatialMapApp extends StatelessWidget {
  const CinemaSpatialMapApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Cinema Spatial Map - CSC13009',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        colorSchemeSeed: const Color(0xFF0284C7),
        scaffoldBackgroundColor: const Color(0xFF060B14),
      ),
      home: const CinemaMapScreen(),
    );
  }
}
