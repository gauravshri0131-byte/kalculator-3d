import 'dart:math';
import 'package:flutter/services.dart';
import 'package:audioplayers/audioplayers.dart';
import '../../../core/services/platform_env_stub.dart'
    if (dart.library.io) '../../../core/services/platform_env_io.dart';

/// The Juice Phase Service:
/// Delivers coordinated tactile punches, randomized acoustic micro-clicks,
/// and physical detent feedback for the Not Boring aesthetic.
class TactileJuiceService {
  static final TactileJuiceService _instance = TactileJuiceService._internal();
  factory TactileJuiceService() => _instance;
  TactileJuiceService._internal();

  AudioPlayer? _audioPlayer;
  final Random _random = Random();

  final List<String> _clickCues = [
    'audio/click_mechanical_1.wav',
    'audio/click_mechanical_2.wav',
    'audio/click_mechanical_3.wav',
  ];

  bool _isAudioReady = false;

  Future<void> init() async {
    // Avoid initializing native audio channels during flutter_test runner
    if (isFlutterTestEnvironment) {
      _isAudioReady = false;
      return;
    }

    try {
      _audioPlayer = AudioPlayer();
      await _audioPlayer!.setReleaseMode(ReleaseMode.stop);
      _isAudioReady = true;
    } catch (_) {
      _isAudioReady = false;
      _audioPlayer = null;
    }
  }

  /// Triggers a simultaneous "Juice Punch":
  /// 1. Physical heavy haptic impact
  /// 2. Randomized acoustic micro-audio click with pitch modulation
  Future<void> triggerActionPunch({double intensity = 1.0}) async {
    try {
      // 1. Physical Haptics Punch
      if (intensity > 0.7) {
        HapticFeedback.heavyImpact();
        // Secondary micro-click 35ms later simulates spring release
        Future.delayed(const Duration(milliseconds: 35), () {
          try {
            HapticFeedback.lightImpact();
          } catch (_) {}
        });
      } else {
        HapticFeedback.mediumImpact();
      }
    } catch (_) {}

    // 2. Randomized Micro-Audio Click
    await _playRandomClick(thud: intensity > 0.8);
  }

  /// Triggers a subtle tactile dial tick (used for scrubbing / dragging / wheel rotation)
  Future<void> triggerDialTick() async {
    try {
      HapticFeedback.selectionClick();
    } catch (_) {}

    if (_isAudioReady && _audioPlayer != null) {
      try {
        final pitchVar = 0.94 + (_random.nextDouble() * 0.12);
        await _audioPlayer!.setPlaybackRate(pitchVar);
        await _audioPlayer!.play(AssetSource('audio/dial_tick.wav'), volume: 0.55);
      } catch (_) {
        try {
          SystemSound.play(SystemSoundType.click);
        } catch (_) {}
      }
    } else {
      try {
        SystemSound.play(SystemSoundType.click);
      } catch (_) {}
    }
  }

  /// Plays a randomized acoustic mechanical click with subtle pitch variance (0.92x - 1.08x)
  Future<void> _playRandomClick({bool thud = false}) async {
    if (!_isAudioReady || _audioPlayer == null) {
      try {
        SystemSound.play(SystemSoundType.click);
      } catch (_) {}
      return;
    }

    try {
      final cue = thud && _random.nextBool()
          ? 'audio/punch_thud.wav'
          : _clickCues[_random.nextInt(_clickCues.length)];

      // Subtle pitch variation prevents acoustic fatigue and feels physical
      final pitchModulation = 0.92 + (_random.nextDouble() * 0.16);
      await _audioPlayer!.setPlaybackRate(pitchModulation);
      await _audioPlayer!.play(AssetSource(cue), volume: 0.85);
    } catch (_) {
      try {
        SystemSound.play(SystemSoundType.click);
      } catch (_) {}
    }
  }

  void dispose() {
    try {
      _audioPlayer?.dispose();
    } catch (_) {}
    _audioPlayer = null;
    _isAudioReady = false;
  }
}
