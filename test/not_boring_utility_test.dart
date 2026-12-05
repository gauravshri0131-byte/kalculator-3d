import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numera/features/not_boring_kinetic/not_boring_utility_screen.dart';
import 'package:numera/features/not_boring_kinetic/widgets/kinetic_totem_viewport.dart';
import 'package:numera/features/not_boring_kinetic/widgets/typographic_overlay.dart';
import 'package:numera/features/not_boring_kinetic/services/tactile_juice_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    // Load Bebas Neue font for pixel-perfect typography
    try {
      final bebasFile = File('K:/assets/fonts/BebasNeue-Regular.ttf');
      if (bebasFile.existsSync()) {
        final bebasData = bebasFile.readAsBytesSync();
        final loader = FontLoader('BebasNeue')
          ..addFont(Future.value(ByteData.view(bebasData.buffer)));
        await loader.load();
      }
    } catch (_) {}

    // Load Material Icons font for tactile action icons
    try {
      final iconsFile = File('D:/src/flutter/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf');
      if (iconsFile.existsSync()) {
        final iconData = iconsFile.readAsBytesSync();
        final loader = FontLoader('MaterialIcons')
          ..addFont(Future.value(ByteData.view(iconData.buffer)));
        await loader.load();
      }
    } catch (_) {}
  });

  group('Step 1: Asset Pipeline & GLB Specification Tests', () {
    test('3D glTF 2.0 binary asset exists with valid 12-byte header', () {
      final glbFile = File('K:/assets/models/kinetic_totem.glb');
      expect(glbFile.existsSync(), isTrue, reason: 'assets/models/kinetic_totem.glb must exist');
      
      final bytes = glbFile.readAsBytesSync();
      expect(bytes.length, greaterThan(1000));

      // Verify glTF 2.0 Magic bytes ('glTF' = 0x46546C67)
      final magic = String.fromCharCodes(bytes.sublist(0, 4));
      expect(magic, equals('glTF'), reason: 'GLB must start with glTF magic identifier');

      final byteData = ByteData.sublistView(bytes);
      final version = byteData.getUint32(4, Endian.little);
      expect(version, equals(2), reason: 'GLB must be glTF version 2');

      final totalLength = byteData.getUint32(8, Endian.little);
      expect(totalLength, equals(bytes.length), reason: 'GLB header length must match file size');
    });

    test('Synthesized acoustic micro-audio click cues exist in assets/audio/', () {
      final audioDir = Directory('K:/assets/audio');
      expect(audioDir.existsSync(), isTrue);

      final expectedCues = [
        'click_mechanical_1.wav',
        'click_mechanical_2.wav',
        'click_mechanical_3.wav',
        'dial_tick.wav',
        'punch_thud.wav',
      ];

      for (final cue in expectedCues) {
        final f = File('K:/assets/audio/$cue');
        expect(f.existsSync(), isTrue, reason: '$cue must exist');
        expect(f.lengthSync(), greaterThan(100));
      }
    });

    test('Blender Python script tools/blender_export_kinetic_totem.py exists', () {
      final pyScript = File('K:/tools/blender_export_kinetic_totem.py');
      expect(pyScript.existsSync(), isTrue);
      final content = pyScript.readAsStringSync();
      expect(content, contains('bpy.ops.export_scene.gltf'));
      expect(content, contains('export_animations=True'));
    });
  });

  group('Step 2 & 4: Tactile Juice Service Tests', () {
    test('Juice service initializes and handles punches and ticks safely', () async {
      final juice = TactileJuiceService();
      await juice.init();

      // Trigger punches and dial ticks
      await expectLater(juice.triggerActionPunch(intensity: 1.0), completes);
      await expectLater(juice.triggerActionPunch(intensity: 0.5), completes);
      await expectLater(juice.triggerDialTick(), completes);

      juice.dispose();
    });
  });

  group('Step 3 & 4: UI Assembly & Interaction Verification', () {
    Future<void> saveScreenshot(GlobalKey key, String filename) async {
      final boundary = key.currentContext!.findRenderObject() as RenderRepaintBoundary;
      final image = await boundary.toImage(pixelRatio: 1.0);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      final bytes = byteData!.buffer.asUint8List();

      final artifactPath = 'C:\\Users\\khatr\\.gemini\\antigravity\\brain\\909ebb19-145c-49a3-9248-14e740135621\\$filename';
      File(artifactPath).writeAsBytesSync(bytes);
      File('K:\\$filename').writeAsBytesSync(bytes);
    }

    testWidgets('UI Assembly: Stack with 3D Viewport & 2D Typographic Overlay', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.625;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final screenKey = GlobalKey();

      await tester.pumpWidget(
        MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: ThemeData.dark(),
          home: RepaintBoundary(
            key: screenKey,
            child: const NotBoringUtilityScreen(),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));

      // Verify 3D Viewport is present
      expect(find.byType(KineticTotemViewport), findsOneWidget);

      // Verify 2D Typographic Overlay elements
      expect(find.byType(TypographicOverlay), findsOneWidget);
      expect(find.text('25:00'), findsOneWidget);
      expect(find.text('FOCUS TOTEM'), findsOneWidget);
      expect(find.text('START PUNCH'), findsOneWidget);

      // Capture 1: Focus Mode Idle
      await tester.runAsync(() async {
        await saveScreenshot(screenKey, 'screenshot_not_boring_focus_idle.png');
      });

      // Juice Action: Tap START PUNCH
      await tester.tap(find.text('START PUNCH'));
      await tester.pump(const Duration(milliseconds: 150));

      // Verify state changed to PAUSE
      expect(find.text('PAUSE'), findsOneWidget);

      // Capture 2: Kinetic Active State
      await tester.runAsync(() async {
        await saveScreenshot(screenKey, 'screenshot_not_boring_kinetic_active.png');
      });

      // Cycle Mode: Tap on mode badge
      await tester.tap(find.text('FOCUS TOTEM'));
      await tester.pump(const Duration(milliseconds: 150));

      // Should now be Kinetic Rest (05:00)
      expect(find.text('05:00'), findsOneWidget);
      expect(find.text('KINETIC REST'), findsOneWidget);

      // Cycle Mode again: Flow mode (45:00)
      await tester.tap(find.text('KINETIC REST'));
      await tester.pump(const Duration(milliseconds: 150));

      expect(find.text('45:00'), findsOneWidget);
      expect(find.text('DEEP FLOW'), findsOneWidget);

      // Capture 3: Flow Mode
      await tester.runAsync(() async {
        await saveScreenshot(screenKey, 'screenshot_not_boring_flow_mode.png');
      });

      // Test Reset button
      await tester.tap(find.byIcon(Icons.refresh_rounded));
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.text('45:00'), findsOneWidget);
      expect(find.text('START PUNCH'), findsOneWidget);

      // Clean unmount
      await tester.pumpWidget(const SizedBox());
    });
  });
}
