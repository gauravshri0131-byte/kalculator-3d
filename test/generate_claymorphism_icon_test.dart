// ignore_for_file: avoid_print, prefer_const_constructors
import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Generate Claymorphism 3D App Icon across all Android densities', () async {
    const double size = 512.0;
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder, const Rect.fromLTWH(0, 0, size, size));

    // ==============================================================
    // 1. CLAY SQUIRCLE APP FOUNDATION
    // ==============================================================
    final outerRect = RRect.fromRectAndRadius(
      const Rect.fromLTWH(24, 24, 464, 464),
      const Radius.circular(105),
    );

    // Deep diffused outer clay drop shadow
    final shadowPaint = Paint()
      ..color = const Color(0x66000000)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 28);
    canvas.drawRRect(
      outerRect.shift(const Offset(0, 20)),
      shadowPaint,
    );

    // Warm clay base gradient
    final baseGradient = const LinearGradient(
      begin: Alignment(-0.8, -0.9),
      end: Alignment(0.8, 0.9),
      colors: [
        Color(0xFFEBB148), // Sunlit warm clay
        Color(0xFFC98424), // Medium terracotta ochre
        Color(0xFFA15E12), // Deep clay shadow
      ],
      stops: [0.0, 0.55, 1.0],
    ).createShader(const Rect.fromLTWH(24, 24, 464, 464));

    final basePaint = Paint()
      ..shader = baseGradient
      ..style = PaintingStyle.fill;
    canvas.drawRRect(outerRect, basePaint);

    // Claymorphic Top-Left Rim Highlight (soft, thick, rounded)
    final highlightPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 9.0
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Color(0x80FFFFFF),
          Color(0x30FFFFFF),
          Colors.transparent,
        ],
        stops: [0.0, 0.35, 0.7],
      ).createShader(const Rect.fromLTWH(24, 24, 464, 464));
    canvas.drawRRect(outerRect, highlightPaint);

    // Claymorphic Bottom-Right Occlusion Shadow
    final occlusionPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 9.0
      ..shader = const LinearGradient(
        begin: Alignment.bottomRight,
        end: Alignment.topLeft,
        colors: [
          Color(0x55000000),
          Color(0x20000000),
          Colors.transparent,
        ],
        stops: [0.0, 0.35, 0.7],
      ).createShader(const Rect.fromLTWH(24, 24, 464, 464));
    canvas.drawRRect(outerRect, occlusionPaint);

    // ==============================================================
    // 2. RECESSED CLAY DISPLAY SCREEN
    // ==============================================================
    final screenRRect = RRect.fromRectAndRadius(
      const Rect.fromLTWH(68, 68, 376, 126),
      const Radius.circular(38),
    );

    // Inner shadow cutout effect
    final screenShadowPaint = Paint()
      ..color = const Color(0x77000000)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12);
    canvas.drawRRect(screenRRect.shift(const Offset(0, 5)), screenShadowPaint);

    // Screen cavity fill
    final screenPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Color(0xFF140D04),
          Color(0xFF221607),
        ],
      ).createShader(screenRRect.outerRect);
    canvas.drawRRect(screenRRect, screenPaint);

    // Screen top rim reflection
    final screenRimPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.5
      ..color = const Color(0x30FFFFFF);
    canvas.drawRRect(screenRRect, screenRimPaint);

    // 3D Extruded Clay Display Readout: "3D"
    final textPainter = TextPainter(
      text: const TextSpan(
        text: '3D',
        style: TextStyle(
          fontFamily: 'BarlowCondensed',
          fontSize: 78,
          fontWeight: FontWeight.w800,
          letterSpacing: 4.0,
          color: Color(0xFFF7C86A),
          shadows: [
            Shadow(
              offset: Offset(-3, 6),
              blurRadius: 10,
              color: Color(0xAA000000),
            ),
          ],
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    textPainter.layout();
    textPainter.paint(
      canvas,
      Offset(
        screenRRect.left + (screenRRect.width - textPainter.width) / 2,
        screenRRect.top + (screenRRect.height - textPainter.height) / 2 - 3,
      ),
    );

    // ==============================================================
    // 3. CHUNKY CLAY BUTTONS (2x2 GRID)
    // ==============================================================
    void drawClayButton({
      required Rect rect,
      required String symbol,
      required bool isSpecial,
    }) {
      final btnRRect = RRect.fromRectAndRadius(rect, const Radius.circular(28));

      // 1. Soft clay button drop shadow
      canvas.drawRRect(
        btnRRect.shift(const Offset(0, 9)),
        Paint()
          ..color = const Color(0x4D000000)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12),
      );

      // 2. Clay button gradient fill
      final btnGradient = isSpecial
          ? const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color(0xFFEB4432), // Vibrant coral clay
                Color(0xFFBA2212), // Deep red clay
              ],
            ).createShader(rect)
          : const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color(0xFFFAF6EE), // Puffy marshmallow white clay
                Color(0xFFE2D8C7), // Warm soft cream clay
              ],
            ).createShader(rect);

      canvas.drawRRect(
        btnRRect,
        Paint()
          ..shader = btnGradient
          ..style = PaintingStyle.fill,
      );

      // 3. Top-Left soft specular clay highlight
      canvas.drawRRect(
        btnRRect,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 4.5
          ..shader = LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: isSpecial
                ? [const Color(0x80FFAAA0), Colors.transparent]
                : [const Color(0x99FFFFFF), Colors.transparent],
          ).createShader(rect),
      );

      // 4. Embossed symbol
      final symPainter = TextPainter(
        text: TextSpan(
          text: symbol,
          style: TextStyle(
            fontSize: symbol == '=' ? 46 : (symbol == '×' ? 40 : 44),
            fontWeight: FontWeight.w700,
            color: isSpecial ? const Color(0xFFFFFFFF) : const Color(0xFF261908),
            shadows: isSpecial
                ? [
                    const Shadow(
                      offset: Offset(0, 2),
                      blurRadius: 4,
                      color: Color(0x55000000),
                    ),
                  ]
                : [
                    const Shadow(
                      offset: Offset(0, 1),
                      blurRadius: 2,
                      color: Color(0x33000000),
                    ),
                  ],
          ),
        ),
        textDirection: TextDirection.ltr,
      );
      symPainter.layout();
      symPainter.paint(
        canvas,
        Offset(
          rect.left + (rect.width - symPainter.width) / 2,
          rect.top + (rect.height - symPainter.height) / 2 - (symbol == '−' ? 4 : 2),
        ),
      );
    }

    // Grid coordinates
    const btnW = 168.0;
    const btnH = 100.0;
    const leftCol = 74.0;
    const rightCol = 270.0;
    const topRow = 224.0;
    const btmRow = 348.0;

    // Button 1: Plus (+)
    drawClayButton(
      rect: const Rect.fromLTWH(leftCol, topRow, btnW, btnH),
      symbol: '+',
      isSpecial: false,
    );

    // Button 2: Minus (−)
    drawClayButton(
      rect: const Rect.fromLTWH(rightCol, topRow, btnW, btnH),
      symbol: '−',
      isSpecial: false,
    );

    // Button 3: Multiply (×)
    drawClayButton(
      rect: const Rect.fromLTWH(leftCol, btmRow, btnW, btnH),
      symbol: '×',
      isSpecial: false,
    );

    // Button 4: Equals (=) - Deep Coral Red Clay
    drawClayButton(
      rect: const Rect.fromLTWH(rightCol, btmRow, btnW, btnH),
      symbol: '=',
      isSpecial: true,
    );

    final picture = recorder.endRecording();
    final masterImage = await picture.toImage(size.toInt(), size.toInt());
    final masterBytes = await masterImage.toByteData(format: ui.ImageByteFormat.png);

    // Save master 512x512 icon
    final masterFile = File('K:/assets/icon/app_icon_claymorphism.png');
    masterFile.parent.createSync(recursive: true);
    masterFile.writeAsBytesSync(masterBytes!.buffer.asUint8List());

    final artifactFile = File('C:/Users/khatr/.gemini/antigravity/brain/909ebb19-145c-49a3-9248-14e740135621/app_icon_claymorphism.png');
    artifactFile.writeAsBytesSync(masterBytes.buffer.asUint8List());
    print('Saved master 512x512 icon to ${masterFile.path}');

    // Generate all Android mipmap densities using Canvas resize
    final mipmaps = {
      'mipmap-mdpi': 48,
      'mipmap-hdpi': 72,
      'mipmap-xhdpi': 96,
      'mipmap-xxhdpi': 144,
      'mipmap-xxxhdpi': 192,
    };

    for (final entry in mipmaps.entries) {
      final s = entry.value;
      final subRecorder = ui.PictureRecorder();
      final subCanvas = Canvas(subRecorder, Rect.fromLTWH(0, 0, s.toDouble(), s.toDouble()));

      subCanvas.drawImageRect(
        masterImage,
        Rect.fromLTWH(0, 0, size, size),
        Rect.fromLTWH(0, 0, s.toDouble(), s.toDouble()),
        Paint()..filterQuality = FilterQuality.high,
      );

      final subPic = subRecorder.endRecording();
      final subImg = await subPic.toImage(s, s);
      final subBytes = await subImg.toByteData(format: ui.ImageByteFormat.png);

      final outPath = 'K:/android/app/src/main/res/${entry.key}/ic_launcher.png';
      File(outPath).writeAsBytesSync(subBytes!.buffer.asUint8List());
      print('Saved ${entry.key}/ic_launcher.png (${s}x$s)');
    }
  });
}
