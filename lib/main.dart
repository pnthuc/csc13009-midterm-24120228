import 'package:material_ui/material_ui.dart';
import 'screens/cinema_map_screen.dart';
import 'theme/app_theme.dart';
import 'widgets/mobile_emulator_frame.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const CinemaSpatialMapApp());
}

class CinemaSpatialMapApp extends StatefulWidget {
  final AstryxPreset initialPreset;
  final ThemeMode initialMode;

  const CinemaSpatialMapApp({
    super.key,
    this.initialPreset = AstryxPreset.core,
    this.initialMode = ThemeMode.light,
  });

  @override
  State<CinemaSpatialMapApp> createState() => _CinemaSpatialMapAppState();
}

class _CinemaSpatialMapAppState extends State<CinemaSpatialMapApp> {
  late final AstryxThemeController _themeController = AstryxThemeController(
    initialPreset: widget.initialPreset,
    initialMode: widget.initialMode,
  );

  @override
  void dispose() {
    _themeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _themeController,
      builder: (context, _) {
        final preset = _themeController.preset;
        return MaterialApp(
          title: 'Cinema Spatial Map - Astryx UI',
          debugShowCheckedModeBanner: false,
          themeMode: _themeController.mode,
          theme: AppTheme.build(preset, Brightness.light),
          darkTheme: AppTheme.build(preset, Brightness.dark),
          themeAnimationDuration: const Duration(milliseconds: 175),
          themeAnimationCurve: const Cubic(0.24, 1.0, 0.4, 1.0),
          builder: (context, navigator) => MobileEmulatorFrame(
            themeController: _themeController,
            child: navigator!,
          ),
          home: CinemaMapScreen(themeController: _themeController),
        );
      },
    );
  }
}
