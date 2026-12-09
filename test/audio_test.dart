import 'dart:io';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:audioplayers/audioplayers.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Verify all Koi Mil Gaya SFX assets exist and load from rootBundle', () async {
    final kmgFiles = [
      'kmg_1.mp3',
      'kmg_2.mp3',
      'kmg_3.mp3',
      'kmg_4.mp3',
      'kmg_5.mp3',
      'kmg_6.mp3',
      'kmg_op.mp3',
      'kmg_clear.mp3',
      'kmg_equals.mp3',
    ];

    final tempDir = Directory.systemTemp;
    for (final clip in kmgFiles) {
      final data = await rootBundle.load('assets/audio/kmg/$clip');
      expect(data.lengthInBytes > 1000, true, reason: 'Failed for $clip');

      final file = File('${tempDir.path}/test_$clip');
      await file.writeAsBytes(data.buffer.asUint8List(), flush: true);
      expect(await file.exists(), true);

      final source = DeviceFileSource(file.path);
      expect(source.path, file.path);
    }
  });
}
