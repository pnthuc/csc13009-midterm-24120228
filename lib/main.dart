import 'package:flutter/material.dart';
import 'screens/cinema_map_screen.dart';
import 'widgets/mobile_emulator_frame.dart';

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
        brightness: Brightness.light,
        colorSchemeSeed: const Color(0xFF2563EB),
        scaffoldBackgroundColor: const Color(0xFFF8FAFC),
      ),
      home: const MobileEmulatorFrame(
        child: CinemaMapScreen(),
      ),
    );
  }
}
