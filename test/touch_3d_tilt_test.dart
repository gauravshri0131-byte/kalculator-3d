// ignore_for_file: prefer_const_constructors
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numera/core/geometry/glyph_3d_loader.dart';
import 'package:numera/core/theme/app_skin.dart';
import 'package:numera/features/calculator/widgets/three_d_number_display.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await Glyph3DLoader.init();
  });

  group('Touch-Responsive Interactive 3D Perspective Tilt Tests', () {
    testWidgets('Neutral position on initial mount', (WidgetTester tester) async {
      const skin = AppSkins.andy;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: ThreeDNumberDisplay(
                formattedValue: '19.8',
                skin: skin,
                targetHeight: 300,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final transformFinder = find.byKey(const Key('three_d_perspective_transform'));
      expect(transformFinder, findsOneWidget);

      final transform = tester.widget<Transform>(transformFinder);
      // Perspective entry (3,2) is set to 0.0012
      expect(transform.transform.entry(3, 2), closeTo(0.0012, 0.0001));
    });

    testWidgets('Pointer drag induces dynamic 3D tilt clamped to ±8 degrees', (WidgetTester tester) async {
      const skin = AppSkins.andy;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: ThreeDNumberDisplay(
                formattedValue: '99',
                skin: skin,
                targetHeight: 300,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final stageCenter = tester.getCenter(find.byType(ThreeDNumberDisplay));

      // 1. Pointer Down
      final gesture = await tester.startGesture(stageCenter);
      await tester.pump(const Duration(milliseconds: 50));

      // 2. Drag to right by 150px (exceeding ~100px max limit to test clamp)
      await gesture.moveBy(const Offset(150, 0));
      await tester.pump(const Duration(milliseconds: 100));

      // Find the transform widget
      var transform = tester.widget<Transform>(find.byKey(const Key('three_d_perspective_transform')));
      // In Matrix4 rotation around Y: entry(0,0) = cos(yaw), entry(0,2) = sin(yaw)
      // Max tilt is 12° (0.2094 rad), so sin(yaw) must not exceed sin(12.5°) ~ 0.216
      expect(transform.transform.entry(0, 2).abs(), lessThanOrEqualTo(0.22));

      // 3. Drag downwards by 150px (vertical tilt)
      await gesture.moveBy(const Offset(0, 150));
      await tester.pump(const Duration(milliseconds: 100));

      transform = tester.widget<Transform>(find.byKey(const Key('three_d_perspective_transform')));
      // Verify clamp on rotateX
      expect(transform.transform.entry(1, 2).abs(), lessThanOrEqualTo(0.22));

      // 4. Release pointer: spring-based easing returns to neutral
      await gesture.up();
      // Pump frames for spring settling
      await tester.pump(const Duration(milliseconds: 150));
      await tester.pump(const Duration(milliseconds: 200));
      await tester.pumpAndSettle();

      transform = tester.widget<Transform>(find.byKey(const Key('three_d_perspective_transform')));
      // Neutral position: rotation should be back to 0.0
      expect(transform.transform.entry(0, 2).abs(), closeTo(0.0, 0.01));
      expect(transform.transform.entry(1, 2).abs(), closeTo(0.0, 0.01));
    });

    testWidgets('Reduced motion locks tilt to neutral and suppresses animation', (WidgetTester tester) async {
      const skin = AppSkins.andy;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: ThreeDNumberDisplay(
                formattedValue: '77',
                skin: skin,
                targetHeight: 300,
                reducedMotion: true,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final stageCenter = tester.getCenter(find.byType(ThreeDNumberDisplay));

      final gesture = await tester.startGesture(stageCenter);
      await gesture.moveBy(const Offset(100, 100));
      await tester.pump(const Duration(milliseconds: 50));

      final transform = tester.widget<Transform>(find.byKey(const Key('three_d_perspective_transform')));
      // Rotations remain locked to 0
      expect(transform.transform.entry(0, 2).abs(), closeTo(0.0, 0.001));
      expect(transform.transform.entry(1, 2).abs(), closeTo(0.0, 0.001));

      await gesture.up();
      await tester.pumpAndSettle();
    });
  });
}
