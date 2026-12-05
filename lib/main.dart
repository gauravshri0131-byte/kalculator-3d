import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'core/services/preferences_service.dart';
import 'core/services/audio_service.dart';
import 'core/geometry/glyph_3d_loader.dart';
import 'features/intro/intro_screen.dart';
import 'features/calculator/calculator_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Set system UI styling for full-screen immersive edge-to-edge immersion (Section 09)
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );

  final prefs = PreferencesService();
  await prefs.init();
  await Glyph3DLoader.init();
  await AudioService.init();

  runApp(NumeraApp(prefs: prefs));
}

class NumeraApp extends StatefulWidget {
  final PreferencesService prefs;

  const NumeraApp({super.key, required this.prefs});

  @override
  State<NumeraApp> createState() => _NumeraAppState();
}

class _NumeraAppState extends State<NumeraApp> {
  late bool _showIntro;

  @override
  void initState() {
    super.initState();
    // Show intro on first launch
    _showIntro = !widget.prefs.hasSeenIntro;
  }

  void _finishIntro() {
    widget.prefs.setHasSeenIntro(true);
    setState(() {
      _showIntro = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Kalculator 3D',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: Colors.black,
        fontFamily: 'sans-serif',
      ),
      home: AnimatedSwitcher(
        duration: const Duration(milliseconds: 450),
        switchInCurve: Curves.easeOutCubic,
        switchOutCurve: Curves.easeInCubic,
        child: _showIntro
            ? IntroScreen(
                key: const ValueKey('intro_screen'),
                onStart: _finishIntro,
              )
            : CalculatorScreen(
                key: const ValueKey('calculator_screen'),
                prefs: widget.prefs,
              ),
      ),
    );
  }
}
