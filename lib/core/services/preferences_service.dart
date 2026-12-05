import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../theme/app_skin.dart';

class PreferencesService extends ChangeNotifier {
  static const String _keySkin = 'numera_skin';
  static const String _keySound = 'numera_sound';
  static const String _keyReducedMotion = 'numera_reduced_motion';
  static const String _keyIsPlusMember = 'numera_plus_member';
  static const String _keyHasSeenIntro = 'numera_has_seen_intro';

  AppSkinId _currentSkinId = AppSkinId.andy;
  bool _soundEnabled = true;
  bool _reducedMotion = false;
  bool _isPlusMember = false;
  bool _hasSeenIntro = false;
  bool _isInitialized = false;

  AppSkinId get currentSkinId => _currentSkinId;
  SkinDefinition get currentSkin => AppSkins.getById(_currentSkinId);
  bool get soundEnabled => _soundEnabled;
  bool get reducedMotion => _reducedMotion;
  bool get isPlusMember => _isPlusMember;
  bool get hasSeenIntro => _hasSeenIntro;
  bool get isInitialized => _isInitialized;

  Future<void> init() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      
      final skinStr = prefs.getString(_keySkin);
      if (skinStr != null) {
        _currentSkinId = AppSkinId.values.firstWhere(
          (e) => e.name == skinStr,
          orElse: () => AppSkinId.andy,
        );
      }
      
      _soundEnabled = prefs.getBool(_keySound) ?? true;
      _reducedMotion = prefs.getBool(_keyReducedMotion) ?? false;
      _isPlusMember = prefs.getBool(_keyIsPlusMember) ?? false;
      _hasSeenIntro = prefs.getBool(_keyHasSeenIntro) ?? false;
    } catch (e) {
      debugPrint('Preferences load error: $e');
    } finally {
      _isInitialized = true;
      notifyListeners();
    }
  }

  Future<void> setSkin(AppSkinId skinId) async {
    if (_currentSkinId == skinId) return;
    _currentSkinId = skinId;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_keySkin, skinId.name);
    } catch (e) {
      debugPrint('Error saving skin preference: $e');
    }
  }

  Future<void> setSoundEnabled(bool enabled) async {
    if (_soundEnabled == enabled) return;
    _soundEnabled = enabled;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_keySound, enabled);
    } catch (e) {
      debugPrint('Error saving sound preference: $e');
    }
  }

  Future<void> setReducedMotion(bool enabled) async {
    if (_reducedMotion == enabled) return;
    _reducedMotion = enabled;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_keyReducedMotion, enabled);
    } catch (e) {
      debugPrint('Error saving reduced motion preference: $e');
    }
  }

  Future<void> setPlusMember(bool isMember) async {
    _isPlusMember = isMember;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_keyIsPlusMember, isMember);
    } catch (e) {
      debugPrint('Error saving plus status: $e');
    }
  }

  Future<void> setHasSeenIntro(bool seen) async {
    _hasSeenIntro = seen;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_keyHasSeenIntro, seen);
    } catch (e) {
      debugPrint('Error saving intro seen flag: $e');
    }
  }
}
