import 'package:flutter/material.dart';

void main() {
  runApp(const CinemaSpatialMapApp());
}

class CinemaSpatialMapApp extends StatelessWidget {
  const CinemaSpatialMapApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Cinema Spatial Map',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark(useMaterial3: true),
      home: const Scaffold(
        body: Center(
          child: Text('Cinema Spatial Map - Initializing...'),
        ),
      ),
    );
  }
}
