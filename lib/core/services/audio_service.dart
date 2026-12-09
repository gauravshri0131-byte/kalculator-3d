import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'audio_backend_stub.dart'
    if (dart.library.io) 'audio_backend_io.dart'
    if (dart.library.js_interop) 'audio_backend_web.dart';

/// Koi Mil Gaya Computer Tune SFX Service mapped to every calculator key & gesture.
/// Digit presses step sequentially through the iconic spaceship computer call ("au -> au -> o").
class AudioService {
  static bool _initialized = false;

  /// Sequential 6-note Koi Mil Gaya computer motif:
  /// Step 1: kmg_1 ("au") -> Step 2: kmg_2 ("au") -> Step 3: kmg_3 ("o")
  /// Step 4: kmg_4 ("au") -> Step 5: kmg_5 ("au") -> Step 6: kmg_6 ("o")
  static const List<String> _kmgDigitSequence = [
    'kmg_1.mp3',
    'kmg_2.mp3',
    'kmg_3.mp3',
    'kmg_4.mp3',
    'kmg_5.mp3',
    'kmg_6.mp3',
  ];

  static const Set<String> _digitKeys = {
    '0',
    '1',
    '2',
    '3',
    '4',
    '5',
    '6',
    '7',
    '8',
    '9',
    '.',
    'π',
    'e',
  };

  static const Set<String> _clearKeys = {
    'C',
    'AC',
    '⌫',
    'backspace',
  };

  static const String _equalsClip = 'kmg_equals.mp3';
  static const String _opClip = 'kmg_op.mp3';
  static const String _clearClip = 'kmg_clear.mp3';

  static int _sequenceIndex = 0;

  static Set<String> get _allClips => {
        ..._kmgDigitSequence,
        _equalsClip,
        _opClip,
        _clearClip,
      };

  /// Exposes current sequence step for deterministic unit testing.
  @visibleForTesting
  static int get sequenceIndex => _sequenceIndex;

  /// Resets melody step index back to beginning ("au").
  @visibleForTesting
  static void resetSequence() {
    _sequenceIndex = 0;
  }

  /// Resolves which Koi Mil Gaya SFX clip should play for [key] and advances sequence on digits.
  @visibleForTesting
  static String resolveClipForKey(String key) {
    if (key == '=' || key == 'equals') {
      _sequenceIndex = 0;
      return _equalsClip;
    }

    if (_clearKeys.contains(key)) {
      if (key == 'C' || key == 'AC') {
        _sequenceIndex = 0;
      }
      return _clearClip;
    }

    if (_digitKeys.contains(key)) {
      final clip = _kmgDigitSequence[_sequenceIndex % _kmgDigitSequence.length];
      _sequenceIndex = (_sequenceIndex + 1) % _kmgDigitSequence.length;
      return clip;
    }

    return _opClip;
  }

  /// Initializes the platform audio backend and preloads all Koi Mil Gaya SFX samples.
  static Future<void> init() async {
    if (_initialized) return;
    try {
      await initAudioBackend(_allClips);
    } catch (e) {
      debugPrint('AudioService init error: $e');
    } finally {
      _initialized = true;
    }
  }

  /// Triggers instant Koi Mil Gaya SFX playback and tactile system click feedback.
  static void playPianoNote(String key, {bool soundEnabled = true}) {
    if (!soundEnabled) return;

    try {
      SystemSound.play(SystemSoundType.click);
    } catch (_) {}

    final filename = resolveClipForKey(key);
    final double vol = (key == '=' || key == '!' || key == 'equals') ? 1.0 : 0.95;
    playAudioBackendNote(filename, vol);
  }

  /// Button tap sound helper
  static void playKeySound({String key = '1', bool soundEnabled = true}) {
    playPianoNote(key, soundEnabled: soundEnabled);
  }

  /// Triggered when tapping directly on the 3D digits display stage
  static void playDigitTapSound({bool soundEnabled = true}) {
    if (soundEnabled) {
      playPianoNote('1', soundEnabled: soundEnabled);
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
