import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:numera/main.dart';
import 'package:numera/core/services/preferences_service.dart';
import 'package:numera/features/calculator/widgets/settings_sliders_icon.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('Capture all required NUMERA 3D verification screenshots', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    // Load TrueType fonts so text renders crisp letterforms instead of test boxes
    await tester.runAsync(() async {
      try {
        for (final fontName in ['BebasNeue', 'SixCaps', 'BarlowCondensed']) {
          final fontFile = File('K:/assets/fonts/$fontName-Regular.ttf');
          if (fontFile.existsSync()) {
            final fontData = fontFile.readAsBytesSync();
            final loader = FontLoader(fontName)..addFont(Future.value(ByteData.view(fontData.buffer)));
            await loader.load();
          }
        }

        final arialFile = File('C:/Windows/Fonts/arial.ttf');
        if (arialFile.existsSync()) {
          final arialData = arialFile.readAsBytesSync();
          final sansLoader = FontLoader('sans-serif')..addFont(Future.value(ByteData.view(arialData.buffer)));
          await sansLoader.load();

          final robotoLoader = FontLoader('Roboto')..addFont(Future.value(ByteData.view(arialData.buffer)));
          await robotoLoader.load();
        }
      } catch (e) {
        // font fallback
      }
    });

    final prefs = PreferencesService();
    await prefs.init();

    final rootKey = GlobalKey();

    Future<void> captureScreen(String filename) async {
      await tester.runAsync(() async {
        final boundary = rootKey.currentContext!.findRenderObject() as RenderRepaintBoundary;
        final image = await boundary.toImage(pixelRatio: 1.0);
        final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
        final bytes = byteData!.buffer.asUint8List();

        final artifactPath = 'C:\\Users\\khatr\\.gemini\\antigravity\\brain\\909ebb19-145c-49a3-9248-14e740135621\\$filename';
        File(artifactPath).writeAsBytesSync(bytes);
        File('K:\\$filename').writeAsBytesSync(bytes);
      });
    }

    // 1. Intro Screen
    await prefs.setHasSeenIntro(false);
    await tester.pumpWidget(
      RepaintBoundary(
        key: rootKey,
        child: NumeraApp(prefs: prefs),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));
    await captureScreen('screenshot_intro_screen.png');

    // Tap START to transition to Calculator Screen
    await tester.tap(find.text('START'));
    await tester.pumpAndSettle();

    // 2. Graphite Theme (Initial Zero Display)
    await captureScreen('screenshot_graphite_initial.png');

    // 3. Mathematical Precedence: 2 + 3 * 4 = 14
    await tester.tap(find.text('2'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('+'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('3'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('×'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('4'));
    await tester.pumpAndSettle();
    await captureScreen('screenshot_precedence_expression.png');

    await tester.tap(find.text('='));
    await tester.pumpAndSettle();
    await captureScreen('screenshot_precedence_result_14.png');

    // 4. Parentheses: (2 + 3) * 4 = 20
    await tester.tap(find.text('C'));
    await tester.pumpAndSettle();
    await tester.longPress(find.text('+/−'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('2'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('+'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('3'));
    await tester.pumpAndSettle();
    await tester.longPress(find.text('+/−'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('×'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('4'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('='));
    await tester.pumpAndSettle();
    await captureScreen('screenshot_parentheses_result_20.png');

    // 5. Decimal Precision: 0.1 + 0.2 = 0.3
    await tester.tap(find.text('C'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('0').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('.'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('1'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('+'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('0').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('.'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('2'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('='));
    await tester.pumpAndSettle();
    await captureScreen('screenshot_decimal_precision_03.png');

    // 6. Extreme Number Display (Advance Spacing & Dynamic Sizing)
    await tester.tap(find.text('C'));
    await tester.pumpAndSettle();
    for (final d in ['9', '8', '7', '5', '6', '4', '2', '3', '1', '2']) {
      await tester.tap(find.text(d));
      await tester.pumpAndSettle();
    }
    await captureScreen('screenshot_long_number_spacing.png');

    // 7. Settings Sheet & 3D Skin Cubes
    await tester.tap(find.byType(SettingsSlidersIcon));
    await tester.pumpAndSettle();
    await captureScreen('screenshot_settings_sheet.png');

    // 8. Andy Skin 3D Numerals
    await tester.tap(find.text('Andy'));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.close_rounded));
    await tester.pumpAndSettle();
    await captureScreen('screenshot_andy_skin.png');
  });
}
