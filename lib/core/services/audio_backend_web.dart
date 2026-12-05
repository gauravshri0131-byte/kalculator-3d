import 'dart:js_interop';
import 'package:flutter/services.dart';
import 'package:web/web.dart' as web;

web.AudioContext? _audioCtx;
final Map<String, web.AudioBuffer> _decodedBuffers = {};
final Set<String> _decoding = {};
bool _backendInitialized = false;

web.AudioContext _ensureContext() {
  return _audioCtx ??= web.AudioContext();
}

Future<void> initAudioBackend(Set<String> filenames) async {
  if (_backendInitialized) return;
  _backendInitialized = true;

  try {
    _ensureContext();
    // Preload and decode all piano assets into WebAudio buffers
    await Future.wait(filenames.map(_decodeAsset));
  } catch (_) {}
}

Future<web.AudioBuffer?> _decodeAsset(String filename) async {
  final existing = _decodedBuffers[filename];
  if (existing != null) return existing;
  if (_decoding.contains(filename)) return null;
  _decoding.add(filename);

  try {
    ByteData? byteData;
    try {
      byteData = await rootBundle.load('assets/audio/piano/$filename');
    } catch (_) {
      try {
        byteData = await rootBundle.load('assets/audio/$filename');
      } catch (_) {}
    }
    if (byteData == null) return null;

    final ctx = _ensureContext();
    final bytes = Uint8List.fromList(
      byteData.buffer.asUint8List(byteData.offsetInBytes, byteData.lengthInBytes),
    );
    final buffer = await ctx.decodeAudioData(bytes.buffer.toJS).toDart;
    _decodedBuffers[filename] = buffer;
    return buffer;
  } catch (_) {
    return null;
  } finally {
    _decoding.remove(filename);
  }
}

void playAudioBackendNote(String filename, double volume) {
  try {
    final ctx = _ensureContext();
    if (ctx.state == 'suspended') {
      ctx.resume();
    }

    final buf = _decodedBuffers[filename];
    if (buf != null) {
      final src = ctx.createBufferSource();
      src.buffer = buf;
      final gain = ctx.createGain();
      gain.gain.value = volume;
      src.connect(gain);
      gain.connect(ctx.destination);
      src.start();
    } else {
      _decodeAsset(filename).then((decoded) {
        if (decoded != null) {
          final src = ctx.createBufferSource();
          src.buffer = decoded;
          final gain = ctx.createGain();
          gain.gain.value = volume;
          src.connect(gain);
          gain.connect(ctx.destination);
          src.start();
        }
      });
    }
  } catch (_) {}
}
