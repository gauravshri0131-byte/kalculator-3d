import 'package:flutter_test/flutter_test.dart';
import 'package:numera/core/services/audio_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('AudioService key mappings test', () async {
    // Test that all calculator keys can be played without error
    final keys = [
      '0', '1', '2', '3', '4', '5', '6', '7', '8', '9',
      '.', '+/-', '+', '-', '−', '×', '÷', '%', 'C', '⌫', '=',
      'sin', 'cos', 'tan', 'sin⁻¹', 'cos⁻¹', 'tan⁻¹', 'sqrt', 'cbrt',
      'log', 'ln', 'π', 'e', '²', '³', '^', '!', '1/x', 'abs', 'exp',
      'DEG', 'RAD', 'INV', 'MC', 'MR', 'M+', 'M−'
    ];

    for (final key in keys) {
      expect(() => AudioService.playPianoNote(key, soundEnabled: true), returnsNormally);
    }
  });
}
