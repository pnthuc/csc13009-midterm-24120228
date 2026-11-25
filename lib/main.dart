import 'package:material_ui/material_ui.dart';
import 'screens/cinema_map_screen.dart';
import 'theme/app_theme.dart';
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
      title: 'Sơ đồ phòng chiếu Rạp VGC',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.build(),
      builder: (context, navigator) => MobileEmulatorFrame(
        child: navigator!,
      ),
      home: const CinemaMapScreen(),
    );
  }
}
