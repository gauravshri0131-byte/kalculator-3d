import 'package:flutter/services.dart';

class PlatformBridgeService {
  static const MethodChannel _wallpaperChannel = MethodChannel('com.numera.calculator/wallpaper');
  static const MethodChannel _widgetChannel = MethodChannel('com.numera.calculator/widget');

  /// Set device wallpaper:
  /// destination: 1 = Home Screen, 2 = Lock Screen, 3 = Both
  static Future<bool> setWallpaper({
    required Uint8List pngBytes,
    int destination = 3,
  }) async {
    try {
      final res = await _wallpaperChannel.invokeMethod<bool>('setWallpaper', {
        'imageBytes': pngBytes,
        'destination': destination,
      });
      return res ?? false;
    } catch (_) {
      return false;
    }
  }

  /// Request pin AppWidget to Android Home Screen
  static Future<bool> pinWidget() async {
    try {
      final res = await _widgetChannel.invokeMethod<bool>('pinWidget');
      return res ?? false;
    } catch (_) {
      return false;
    }
  }

  /// Check if device launcher supports direct widget pinning
  static Future<bool> isPinWidgetSupported() async {
    try {
      final res = await _widgetChannel.invokeMethod<bool>('isPinSupported');
      return res ?? false;
    } catch (_) {
      return false;
    }
  }

  /// Live sync of calculator value to Android Home Screen AppWidget
  static Future<bool> updateWidgetValue(String value) async {
    try {
      final res = await _widgetChannel.invokeMethod<bool>('updateWidgetValue', {
        'value': value,
      });
      return res ?? false;
    } catch (_) {
      return false;
    }
  }
}
