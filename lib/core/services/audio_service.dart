import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'audio_backend_stub.dart'
    if (dart.library.io) 'audio_backend_io.dart'
    if (dart.library.js_interop) 'audio_backend_web.dart';

/// Authentic Grand Piano Audio & SFX Service mapped to every calculator key & gesture.
/// Uses soundfont notes from Benjamin Gleitz's FatBoy acoustic grand piano collection.
class AudioService {
  static bool _initialized = false;

  static const Map<String, String> _pianoKeyMap = {
    '0': 'C4.mp3',
    '1': 'D4.mp3',
    '2': 'E4.mp3',
    '3': 'F4.mp3',
    '4': 'G4.mp3',
    '5': 'A4.mp3',
    '6': 'B4.mp3',
    '7': 'C5.mp3',
    '8': 'D5.mp3',
    '9': 'E5.mp3',
    '.': 'F5.mp3',
    '+/-': 'Eb4.mp3',
    '+': 'G3.mp3',
    '-': 'F3.mp3',
    '−': 'F3.mp3',
    '×': 'A3.mp3',
    '*': 'A3.mp3',
    '÷': 'D3.mp3',
    '/': 'D3.mp3',
    '%': 'G5.mp3',
    'C': 'C3.mp3',
    'AC': 'C3.mp3',
    '⌫': 'Bb3.mp3',
    'backspace': 'Bb3.mp3',
    '=': 'C6.mp3',
    // Scientific functions mappings
    'sin': 'E4.mp3',
    'cos': 'F4.mp3',
    'tan': 'G4.mp3',
    'sin⁻¹': 'A4.mp3',
    'cos⁻¹': 'B4.mp3',
    'tan⁻¹': 'C5.mp3',
    'sqrt': 'D5.mp3',
    'cbrt': 'E5.mp3',
    'log': 'F5.mp3',
    'ln': 'G5.mp3',
    'π': 'C4.mp3',
    'e': 'D4.mp3',
    '²': 'A3.mp3',
    '³': 'Bb3.mp3',
    '^': 'G3.mp3',
    '!': 'C6.mp3',
    '1/x': 'Eb4.mp3',
    'abs': 'E4.mp3',
    'exp': 'G5.mp3',
    'DEG': 'C5.mp3',
    'RAD': 'D5.mp3',
    'INV': 'Eb4.mp3',
    'MC': 'C3.mp3',
    'MR': 'E4.mp3',
    'M+': 'G4.mp3',
    'M−': 'F3.mp3',
  };

  static const List<String> _scaleFallback = [
    'C4.mp3',
    'D4.mp3',
    'E4.mp3',
    'F4.mp3',
    'G4.mp3',
    'A4.mp3',
    'B4.mp3',
    'C5.mp3',
    'D5.mp3',
    'E5.mp3',
    'F5.mp3',
    'G5.mp3',
  ];

  static int _scaleIndex = 0;

  /// Initializes the platform audio backend and preloads piano SFX samples.
  static Future<void> init() async {
    if (_initialized) return;
    try {
      await initAudioBackend(_pianoKeyMap.values.toSet());
    } catch (e) {
      debugPrint('AudioService init error: $e');
    } finally {
      _initialized = true;
    }
  }

  /// Triggers instant piano playback with polyphonic mixing and tactile haptic response.
  static void playPianoNote(String key, {bool soundEnabled = true}) {
    if (!soundEnabled) return;

    try {
      SystemSound.play(SystemSoundType.click);
    } catch (_) {}

    String? filename = _pianoKeyMap[key];
    if (filename == null) {
      filename = _scaleFallback[_scaleIndex % _scaleFallback.length];
      _scaleIndex++;
    }

    final double vol = (key == '=' || key == '!') ? 1.0 : 0.95;
    playAudioBackendNote(filename, vol);
  }

  /// Button tap sound helper
  static void playKeySound({String key = '1', bool soundEnabled = true}) {
    playPianoNote(key, soundEnabled: soundEnabled);
  }

  /// Triggered when tapping directly on the 3D digits display stage
  static void playDigitTapSound({bool soundEnabled = true}) {
    if (soundEnabled) {
      playPianoNote('=', soundEnabled: soundEnabled);
    }
    vibrateCalculation();
  }

  static void playDigitSound({int digit = 0, bool soundEnabled = true}) {
    playPianoNote(digit.toString(), soundEnabled: soundEnabled);
    vibrateButtonTap();
  }

  static void playOpSound({String op = '+', bool soundEnabled = true}) {
    playPianoNote(op, soundEnabled: soundEnabled);
    vibrateButtonTap();
  }

  static void playClearSound({bool soundEnabled = true}) {
    playPianoNote('C', soundEnabled: soundEnabled);
    vibrateButtonTap();
  }

  static void playEqualsSound({bool soundEnabled = true}) {
    playPianoNote('=', soundEnabled: soundEnabled);
    vibrateCalculation();
  }

  /// Top-tier tactile haptic feedback for every button tap
  static void vibrateButtonTap() {
    try {
      HapticFeedback.mediumImpact();
    } catch (_) {}
  }

  /// Stronger, amplified haptic feedback during calculations and equals
  static void vibrateCalculation() {
    try {
      HapticFeedback.heavyImpact();
      Future.delayed(const Duration(milliseconds: 55), () {
        try {
          HapticFeedback.heavyImpact();
        } catch (_) {}
      });
    } catch (_) {}
  }

  static void vibrateLight() {
    try {
      HapticFeedback.lightImpact();
    } catch (_) {}
  }

  static void vibrateMedium() {
    try {
      HapticFeedback.mediumImpact();
    } catch (_) {}
  }

  static void vibrateHeavy() {
    try {
      HapticFeedback.heavyImpact();
    } catch (_) {}
  }

  static void vibrateSelection() {
    try {
      HapticFeedback.selectionClick();
    } catch (_) {}
  }
}
