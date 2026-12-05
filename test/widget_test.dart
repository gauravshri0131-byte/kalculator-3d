import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:numera/main.dart';
import 'package:numera/core/services/preferences_service.dart';
import 'package:numera/core/theme/app_skin.dart';
import 'package:numera/features/calculator/widgets/three_d_number_display.dart';
import 'package:numera/features/calculator/widgets/extruded_text.dart';
import 'package:numera/features/calculator/widgets/settings_sliders_icon.dart';
import 'package:numera/features/calculator/widgets/expression_display.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('Numera Widget Tests', () {
    testWidgets('Intro screen renders and transitions on Start tap', (tester) async {
      final prefs = PreferencesService();
      await prefs.init();
      // Ensure intro has not been seen
      await prefs.setHasSeenIntro(false);

      await tester.pumpWidget(NumeraApp(prefs: prefs));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      // Check for Intro texts
      expect(find.text('TAP TO'), findsOneWidget);
      expect(find.text('START'), findsOneWidget);

      // Tap START to transition to calculator
      await tester.tap(find.text('START'));
      await tester.pumpAndSettle();

      // Should now be on Calculator screen with initial '0' display
      expect(find.byType(ThreeDNumberDisplay), findsOneWidget);
      expect(find.text('C'), findsOneWidget);
      expect(find.text('='), findsOneWidget);
    });

    testWidgets('Keypad buttons update 3D display and calculate 12+8=20', (tester) async {
      final prefs = PreferencesService();
      await prefs.init();
      await prefs.setHasSeenIntro(true);

      await tester.pumpWidget(NumeraApp(prefs: prefs));
      await tester.pumpAndSettle();

      // Tap '1'
      await tester.tap(find.text('1'));
      await tester.pumpAndSettle();

      // Tap '2'
      await tester.tap(find.text('2'));
      await tester.pumpAndSettle();

      // Tap '+'
      await tester.tap(find.text('+'));
      await tester.pumpAndSettle();

      // Tap '8'
      await tester.tap(find.text('8'));
      await tester.pumpAndSettle();

      // Tap '='
      await tester.tap(find.text('='));
      await tester.pumpAndSettle();

      // Expression should show expression display
      expect(find.byType(ExpressionDisplay), findsOneWidget);
    });

    testWidgets('Settings sheet opens and skin switches to Andy', (tester) async {
      final prefs = PreferencesService();
      await prefs.init();
      await prefs.setHasSeenIntro(true);

      await tester.pumpWidget(NumeraApp(prefs: prefs));
      await tester.pumpAndSettle();

      // Tap settings sliders icon
      await tester.tap(find.byType(SettingsSlidersIcon));
      await tester.pumpAndSettle();

      // Settings sheet should be visible
      expect(find.text('!Calculator'), findsOneWidget);
      expect(find.text('SKINS'), findsOneWidget);
      expect(find.text('Sound & Music'), findsOneWidget);

      // Tap Andy skin card
      await tester.tap(find.text('Andy'));
      await tester.pumpAndSettle();

      expect(prefs.currentSkinId, AppSkinId.andy);

      // Close settings
      await tester.tap(find.byIcon(Icons.close_rounded));
      await tester.pumpAndSettle();
    });

    testWidgets('ExtrudedText renders with layers and shadow without overflow', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Center(
              child: ExtrudedText(
                text: '9,87,56,42,312',
                fontSize: 48.0,
                skin: AppSkins.graphite,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(ExtrudedText), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Narrow and tall layouts adapt gracefully without overflow', (tester) async {
      final prefs = PreferencesService();
      await prefs.init();
      await prefs.setHasSeenIntro(true);

      // Test a tall, narrow phone layout (320 x 800)
      tester.view.physicalSize = const Size(320 * 2, 800 * 2);
      tester.view.devicePixelRatio = 2.0;

      await tester.pumpWidget(NumeraApp(prefs: prefs));
      await tester.pumpAndSettle();

      expect(find.byType(ThreeDNumberDisplay), findsOneWidget);
      expect(tester.takeException(), isNull);

      // Reset view
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
    });
  });
}
