import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:numera/core/services/preferences_service.dart';
import 'package:numera/core/geometry/glyph_3d_loader.dart';
import 'package:numera/features/calculator/logic/calculator_engine.dart';
import 'package:numera/features/calculator/calculator_screen.dart';
import 'package:numera/core/theme/app_skin.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    GoogleFonts.config.allowRuntimeFetching = false;
    SharedPreferences.setMockInitialValues({});
    await Glyph3DLoader.init();

    // Load fonts for tests
    for (final fontName in ['BebasNeue', 'SixCaps', 'BarlowCondensed']) {
      try {
        final fontFile = File('K:/assets/fonts/$fontName-Regular.ttf');
        if (fontFile.existsSync()) {
          final fontData = fontFile.readAsBytesSync();
          final loader = FontLoader(fontName)
            ..addFont(Future.value(ByteData.view(fontData.buffer)));
          await loader.load();
        }
      } catch (_) {}
    }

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

  group('Visual Redesign Verification Suite', () {
    Future<void> captureScreen(GlobalKey key, String filename) async {
      final boundary = key.currentContext!.findRenderObject() as RenderRepaintBoundary;
      final image = await boundary.toImage(pixelRatio: 1.0);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      final bytes = byteData!.buffer.asUint8List();

      final artifactPath = 'C:\\Users\\khatr\\.gemini\\antigravity\\brain\\909ebb19-145c-49a3-9248-14e740135621\\$filename';
      File(artifactPath).writeAsBytesSync(bytes);
      File('K:\\$filename').writeAsBytesSync(bytes);
      // ignore: avoid_print
      print('Saved: $filename (${bytes.length} bytes)');
    }

    testWidgets('Test Required Number Values & Skin Verifications', (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.625;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final prefs = PreferencesService();
      await prefs.init();
      prefs.setHasSeenIntro(true); // Skip intro to show calculator directly

      final rootKey = GlobalKey();
      final engine = CalculatorEngine();

      await tester.pumpWidget(
        MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: ThemeData.dark(),
          home: RepaintBoundary(
            key: rootKey,
            child: CalculatorScreen(prefs: prefs, engine: engine),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Helper to enter a sequence of keys
      Future<void> enterKeys(String keys) async {
        // Clear first
        await tester.tap(find.text('C'));
        await tester.pump(const Duration(milliseconds: 50));

        for (int i = 0; i < keys.length; i++) {
          final k = keys[i];
          final finder = find.text(k);
          if (finder.evaluate().isNotEmpty) {
            await tester.tap(finder.first);
            await tester.pump(const Duration(milliseconds: 50));
          }
        }
        await tester.pump(const Duration(milliseconds: 100));
      }

      // 1. Test value: 5 (Single digit)
      await enterKeys('5');
      await tester.runAsync(() async {
        await captureScreen(rootKey, 'screen_test_value_5.png');
      });

      // 2. Test value: 99
      await enterKeys('99');
      await tester.runAsync(() async {
        await captureScreen(rootKey, 'screen_test_value_99.png');
      });

      // 3. Test value: 999
      await enterKeys('999');
      await tester.runAsync(() async {
        await captureScreen(rootKey, 'screen_test_value_999.png');
      });

      // 4. Test value: 1234
      await enterKeys('1234');
      await tester.runAsync(() async {
        await captureScreen(rootKey, 'screen_test_value_1234.png');
      });

      // 5. Test value: 55694 -> formatted 55,694
      await enterKeys('55694');
      await tester.runAsync(() async {
        await captureScreen(rootKey, 'screen_test_value_55694.png');
      });

      // 6. Test value: 123456789
      await enterKeys('123456789');
      await tester.runAsync(() async {
        await captureScreen(rootKey, 'screen_test_value_123456789.png');
      });

      // 7. Reference match: 25% with expression 12+25%×4,512 on Graphite Skin (exact match to ref_crop_digits.png)
      await prefs.setSkin(AppSkinId.graphite);
      engine.setDisplayState(display: '25%', expression: '12+25%×4,512');
      await tester.pumpAndSettle();

      await tester.runAsync(() async {
        await captureScreen(rootKey, 'screen_reference_match_25percent.png');
      });

      // 8. Andy Skin on Warm Golden Orange Background
      await prefs.setSkin(AppSkinId.andy);
      await tester.pumpAndSettle();

      await enterKeys('8888');
      await tester.runAsync(() async {
        await captureScreen(rootKey, 'screen_reference_andy_8888.png');
      });

      // 9. Andy Single Digit: 0 (Frame 8 in brief_page_0.png)
      await enterKeys('0');
      await tester.runAsync(() async {
        await captureScreen(rootKey, 'screen_reference_andy_0.png');
      });

      // 10. Long 12-digit Indian Formatted Number: 2,22,22,22,22,222
      engine.setDisplayState(display: '2,22,22,22,22,222', expression: '222222222222+');
      await tester.pumpAndSettle();
      await tester.runAsync(() async {
        await captureScreen(rootKey, 'screen_test_12digit_indian_scale.png');
      });

      // 11. Chroma Skin with Iridescent Rainbow Chamfers
      await prefs.setSkin(AppSkinId.chroma);
      engine.setDisplayState(display: '55,694', expression: '1,024×54=');
      await tester.pumpAndSettle();
      await tester.runAsync(() async {
        await captureScreen(rootKey, 'screen_chroma_iridescent_skin.png');
      });

      // 12. Equals Starburst Animation & Tilt Demonstration
      engine.equals();
      await tester.pump(const Duration(milliseconds: 120));
      await tester.runAsync(() async {
        await captureScreen(rootKey, 'screen_starburst_equals_animation.png');
      });

      // ==============================================================
      // EXACT 4-PANEL USER REFERENCE IMAGE VERIFICATION (media_1793781461339_4ee8c8dd.jpg)
      // ==============================================================
      await prefs.setSkin(AppSkinId.andy);

      // Panel 1: 99÷5= 19.8
      engine.setDisplayState(display: '19.8', expression: '99÷5=');
      await tester.pumpAndSettle();
      await tester.runAsync(() async {
        await captureScreen(rootKey, 'screen_ref_panel1_19_8.png');
      });

      // Panel 2: 0 (Idle Zero State)
      engine.clear();
      await tester.pumpAndSettle();
      await tester.runAsync(() async {
        await captureScreen(rootKey, 'screen_ref_panel2_idle_0.png');
      });

      // Panel 3: 55+22= 77
      engine.setDisplayState(display: '77', expression: '55+22=');
      await tester.pumpAndSettle();
      await tester.runAsync(() async {
        await captureScreen(rootKey, 'screen_ref_panel3_77.png');
      });

      // Panel 4: 99 (Large dominating double nines)
      engine.setDisplayState(display: '99', expression: '99');
      await tester.pumpAndSettle();
      await tester.runAsync(() async {
        await captureScreen(rootKey, 'screen_ref_panel4_99.png');
      });

      // ==============================================================
      // OTHER SKINS 3D VISUAL QUALITY CHECKS (Issue 1)
      // ==============================================================
      // Karat 24K Gold
      await prefs.setSkin(AppSkinId.karat);
      engine.setDisplayState(display: '777', expression: '259×3=');
      await tester.pumpAndSettle();
      await tester.runAsync(() async {
        await captureScreen(rootKey, 'screen_skin_karat_777.png');
      });

      // Cedar Forest
      await prefs.setSkin(AppSkinId.cedar);
      engine.setDisplayState(display: '3.14', expression: '22÷7=');
      await tester.pumpAndSettle();
      await tester.runAsync(() async {
        await captureScreen(rootKey, 'screen_skin_cedar_pi.png');
      });

      // Opal Ceramic
      await prefs.setSkin(AppSkinId.opal);
      engine.setDisplayState(display: '8,888', expression: '1,111×8=');
      await tester.pumpAndSettle();
      await tester.runAsync(() async {
        await captureScreen(rootKey, 'screen_skin_opal_8888.png');
      });

      // Normal Map
      await prefs.setSkin(AppSkinId.normal);
      engine.setDisplayState(display: '42', expression: '6×7=');
      await tester.pumpAndSettle();
      await tester.runAsync(() async {
        await captureScreen(rootKey, 'screen_skin_normal_42.png');
      });
    });

    testWidgets('Master Reference Resolution 692x1536 Verification (Section 01 & 03)', (tester) async {
      tester.view.physicalSize = const Size(692, 1536);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final prefs = PreferencesService();
      await prefs.init();
      await prefs.setSkin(AppSkinId.andy);
      prefs.setHasSeenIntro(true);

      final rootKey = GlobalKey();
      final engine = CalculatorEngine();

      await tester.pumpWidget(
        MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: ThemeData.dark(),
          home: RepaintBoundary(
            key: rootKey,
            child: CalculatorScreen(prefs: prefs, engine: engine),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Master Panel 4: 99
      engine.setDisplayState(display: '99', expression: '99');
      await tester.pumpAndSettle();
      await tester.runAsync(() async {
        await captureScreen(rootKey, 'screen_ref_master_692x1536_99.png');
      });

      // Master Panel 2: Idle 0
      engine.clear();
      await tester.pumpAndSettle();
      await tester.runAsync(() async {
        await captureScreen(rootKey, 'screen_ref_master_692x1536_0.png');
      });

      // Master Panel 3: 77
      engine.setDisplayState(display: '77', expression: '55+22=');
      await tester.pumpAndSettle();
      await tester.runAsync(() async {
        await captureScreen(rootKey, 'screen_ref_master_692x1536_77.png');
      });

      // Master Panel 1: 19.8
      engine.setDisplayState(display: '19.8', expression: '99÷5=');
      await tester.pumpAndSettle();
      await tester.runAsync(() async {
        await captureScreen(rootKey, 'screen_ref_master_692x1536_19_8.png');
      });
    });
  });
}
