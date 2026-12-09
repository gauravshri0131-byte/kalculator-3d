import 'package:flutter_test/flutter_test.dart';
import 'package:numera/core/services/audio_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('AudioService Koi Mil Gaya au-au-o sequence and key mappings test', () {
    AudioService.resetSequence();

    // Sequential digit presses follow kmg_1 ("au") -> kmg_2 ("au") -> kmg_3 ("o") -> ...
    expect(AudioService.resolveClipForKey('2'), 'kmg_1.mp3');
    expect(AudioService.resolveClipForKey('5'), 'kmg_2.mp3');
    expect(AudioService.resolveClipForKey('8'), 'kmg_3.mp3');

    // Operator plays kmg_op.mp3 without disrupting digit sequence position
    expect(AudioService.resolveClipForKey('+'), 'kmg_op.mp3');

    expect(AudioService.resolveClipForKey('4'), 'kmg_4.mp3');
    expect(AudioService.resolveClipForKey('1'), 'kmg_5.mp3');
    expect(AudioService.resolveClipForKey('9'), 'kmg_6.mp3');

    // Wraps cleanly back to step 1
    expect(AudioService.resolveClipForKey('0'), 'kmg_1.mp3');

    // Equals plays resolving chime and resets sequence back to start
    expect(AudioService.resolveClipForKey('='), 'kmg_equals.mp3');
    expect(AudioService.sequenceIndex, 0);
    expect(AudioService.resolveClipForKey('7'), 'kmg_1.mp3');

    // Clear resets sequence
    expect(AudioService.resolveClipForKey('C'), 'kmg_clear.mp3');
    expect(AudioService.sequenceIndex, 0);

    // Ensure all calculator & scientific keys play cleanly without throwing
    final allKeys = [
      '0', '1', '2', '3', '4', '5', '6', '7', '8', '9',
      '.', '+/-', '+', '-', '−', '×', '÷', '%', 'C', '⌫', '=',
      'sin', 'cos', 'tan', 'sin⁻¹', 'cos⁻¹', 'tan⁻¹', 'sqrt', 'cbrt',
      'log', 'ln', 'π', 'e', '²', '³', '^', '!', '1/x', 'abs', 'exp',
      'DEG', 'RAD', 'INV', 'MC', 'MR', 'M+', 'M−',
    ];
    for (final key in allKeys) {
      expect(() => AudioService.playPianoNote(key, soundEnabled: true), returnsNormally);
    }
  });
}
