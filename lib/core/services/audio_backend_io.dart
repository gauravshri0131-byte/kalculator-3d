import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:audioplayers/audioplayers.dart';

final List<AudioPlayer> _playerPool = [];
int _poolIndex = 0;
bool _backendInitialized = false;
final Map<String, File> _localAudioFiles = {};

Future<void> initAudioBackend(Set<String> filenames) async {
  if (_backendInitialized) return;

  try {
    if (Platform.environment.containsKey('FLUTTER_TEST')) {
      _backendInitialized = true;
      return;
    }
  } catch (_) {}

  try {
    try {
      await AudioPlayer.global.setAudioContext(
        AudioContext(
          android: const AudioContextAndroid(
            isSpeakerphoneOn: false,
            stayAwake: false,
            contentType: AndroidContentType.music,
            usageType: AndroidUsageType.game,
            audioFocus: AndroidAudioFocus.gainTransientMayDuck,
          ),
          iOS: AudioContextIOS(
            category: AVAudioSessionCategory.playback,
            options: const {AVAudioSessionOptions.mixWithOthers},
          ),
        ),
      );
    } catch (_) {}

    await _extractAssetsToCache(filenames);

    for (int i = 0; i < 8; i++) {
      final p = AudioPlayer();
      await p.setReleaseMode(ReleaseMode.stop);
      _playerPool.add(p);
    }

    _backendInitialized = true;
  } catch (e) {
    debugPrint('AudioBackend IO initialization error: $e');
    _backendInitialized = true;
  }
}

Future<void> _extractAssetsToCache(Set<String> filenames) async {
  try {
    final cacheDir = Directory('${Directory.systemTemp.path}/piano_sfx');
    if (!await cacheDir.exists()) {
      await cacheDir.create(recursive: true);
    }

    for (final filename in filenames) {
      final targetFile = File('${cacheDir.path}/$filename');
      if (!await targetFile.exists() || await targetFile.length() == 0) {
        try {
          final byteData = await rootBundle.load('assets/audio/piano/$filename');
          await targetFile.writeAsBytes(byteData.buffer.asUint8List(), flush: true);
        } catch (_) {
          try {
            final byteData = await rootBundle.load('assets/audio/$filename');
            await targetFile.writeAsBytes(byteData.buffer.asUint8List(), flush: true);
          } catch (_) {}
        }
      }
      if (await targetFile.exists()) {
        _localAudioFiles[filename] = targetFile;
      }
    }
  } catch (e) {
    debugPrint('Error extracting audio assets: $e');
  }
}

void playAudioBackendNote(String filename, double volume) {
  try {
    if (Platform.environment.containsKey('FLUTTER_TEST')) return;
  } catch (_) {}

  if (_playerPool.isNotEmpty) {
    try {
      final player = _playerPool[_poolIndex];
      _poolIndex = (_poolIndex + 1) % _playerPool.length;

      final localFile = _localAudioFiles[filename];
      if (localFile != null && localFile.existsSync()) {
        player.stop();
        player.play(DeviceFileSource(localFile.path), volume: volume);
        return;
      } else {
        player.stop();
        player.play(AssetSource('audio/piano/$filename'), volume: volume);
        return;
      }
    } catch (e) {
      debugPrint('AudioPlayer pool playback error: $e');
    }
  }

  try {
    final oneShot = AudioPlayer();
    final localFile = _localAudioFiles[filename];
    if (localFile != null && localFile.existsSync()) {
      oneShot.play(DeviceFileSource(localFile.path), volume: volume);
    } else {
      oneShot.play(AssetSource('audio/piano/$filename'), volume: volume);
    }
  } catch (_) {}
}
