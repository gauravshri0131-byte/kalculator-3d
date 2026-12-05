import 'dart:io';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:audioplayers/audioplayers.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Verify writing audio files to systemTemp and loading DeviceFileSource', () async {
    final data = await rootBundle.load('assets/audio/piano/C4.mp3');
    final tempDir = Directory.systemTemp;
    final file = File('${tempDir.path}/test_C4.mp3');
    await file.writeAsBytes(data.buffer.asUint8List(), flush: true);

    expect(await file.exists(), true);
    expect(await file.length() > 0, true);

    final source = DeviceFileSource(file.path);
    expect(source.path, file.path);
  });
}
