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

Future<ByteData?> _loadAssetAnyPath(String filename) async {
  for (final prefix in const ['assets/audio/kmg/', 'assets/audio/piano/', 'assets/audio/']) {
    try {
      return await rootBundle.load('$prefix$filename');
    } catch (_) {}
  }
  return null;
}

Future<void> _extractAssetsToCache(Set<String> filenames) async {
  try {
    final cacheDir = Directory('${Directory.systemTemp.path}/kmg_sfx');
    if (!await cacheDir.exists()) {
      await cacheDir.create(recursive: true);
    }

    for (final filename in filenames) {
      final targetFile = File('${cacheDir.path}/$filename');
      final byteData = await _loadAssetAnyPath(filename);
      if (byteData != null) {
        final bytes = byteData.buffer.asUint8List(byteData.offsetInBytes, byteData.lengthInBytes);
        if (!await targetFile.exists() || await targetFile.length() != bytes.length) {
          await targetFile.writeAsBytes(bytes, flush: true);
        }
        if (await targetFile.exists()) {
          _localAudioFiles[filename] = targetFile;
        }
      }
    }
  } catch (e) {
    debugPrint('Error extracting audio assets: $e');
  }
}

Future<void> _playPoolPlayer(AudioPlayer player, String filename, double volume) async {
  try {
    if (player.state == PlayerState.playing || player.state == PlayerState.paused) {
      await player.stop();
    }
    final localFile = _localAudioFiles[filename];
    if (localFile != null && localFile.existsSync()) {
      await player.play(DeviceFileSource(localFile.path), volume: volume);
    } else {
      final assetRel = filename.startsWith('kmg_') ? 'audio/kmg/$filename' : 'audio/piano/$filename';
      await player.play(AssetSource(assetRel), volume: volume);
    }
  } catch (e) {
    debugPrint('AudioPlayer pool playback error: $e');
  }
}

void playAudioBackendNote(String filename, double volume) {
  try {
    if (Platform.environment.containsKey('FLUTTER_TEST')) return;
  } catch (_) {}

  if (_playerPool.isNotEmpty) {
    final player = _playerPool[_poolIndex];
    _poolIndex = (_poolIndex + 1) % _playerPool.length;
    _playPoolPlayer(player, filename, volume);
    return;
  }

  try {
    final oneShot = AudioPlayer();
    final localFile = _localAudioFiles[filename];
    if (localFile != null && localFile.existsSync()) {
      oneShot.play(DeviceFileSource(localFile.path), volume: volume);
    } else {
      final assetRel = filename.startsWith('kmg_') ? 'audio/kmg/$filename' : 'audio/piano/$filename';
      oneShot.play(AssetSource(assetRel), volume: volume);
    }
  } catch (_) {}
}
