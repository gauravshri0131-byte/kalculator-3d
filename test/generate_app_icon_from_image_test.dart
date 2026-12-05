// ignore_for_file: avoid_print
import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Generate app icon from user uploaded image for all Android mipmap densities', () async {
    const inputPath = 'C:/Users/khatr/.gemini/antigravity/brain/909ebb19-145c-49a3-9248-14e740135621/.user_uploaded/media_1794508939366_365b57e1.jpg';
    final inputFile = File(inputPath);
    expect(inputFile.existsSync(), isTrue, reason: 'Uploaded image must exist');

    final rawBytes = inputFile.readAsBytesSync();

    // 1. Decode to master 512x512
    final codec512 = await ui.instantiateImageCodec(rawBytes, targetWidth: 512, targetHeight: 512);
    final frame512 = await codec512.getNextFrame();
    final img512 = frame512.image;
    final byteData512 = await img512.toByteData(format: ui.ImageByteFormat.png);
    final png512 = byteData512!.buffer.asUint8List();

    // Save master icons
    final masterAsset = File('K:/assets/icon/app_icon.png');
    masterAsset.parent.createSync(recursive: true);
    masterAsset.writeAsBytesSync(png512);

    final masterClay = File('K:/assets/icon/app_icon_claymorphism.png');
    masterClay.writeAsBytesSync(png512);

    final artifactFile = File('C:/Users/khatr/.gemini/antigravity/brain/909ebb19-145c-49a3-9248-14e740135621/app_icon.png');
    artifactFile.writeAsBytesSync(png512);

    print('Master 512x512 PNG created (${png512.length} bytes)');

    // 2. Generate all Android launcher mipmap densities
    final mipmaps = {
      'mipmap-mdpi': 48,
      'mipmap-hdpi': 72,
      'mipmap-xhdpi': 96,
      'mipmap-xxhdpi': 144,
      'mipmap-xxxhdpi': 192,
    };

    for (final entry in mipmaps.entries) {
      final s = entry.value;
      final codec = await ui.instantiateImageCodec(rawBytes, targetWidth: s, targetHeight: s);
      final frame = await codec.getNextFrame();
      final img = frame.image;
      final byteData = await img.toByteData(format: ui.ImageByteFormat.png);
      final bytes = byteData!.buffer.asUint8List();

      final outPath = 'K:/android/app/src/main/res/${entry.key}/ic_launcher.png';
      File(outPath).writeAsBytesSync(bytes);
      print('Saved ${entry.key}/ic_launcher.png (${s}x$s, ${bytes.length} bytes)');
    }
  });
}
