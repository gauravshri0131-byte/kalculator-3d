import 'package:flutter/material.dart';
import '../../core/constants/display_metrics.dart';
import '../../core/services/preferences_service.dart';
import '../../core/services/audio_service.dart';
import '../../core/services/platform_bridge_service.dart';
import '../../core/widgets/noise_overlay.dart';
import 'logic/calculator_engine.dart';
import 'widgets/three_d_number_display.dart';
import 'widgets/expression_display.dart';
import 'widgets/keypad.dart';
import 'widgets/scientific_keypad.dart';
import 'widgets/settings_sliders_icon.dart';
import 'widgets/starburst_overlay.dart';
import '../settings/settings_sheet.dart';
import '../conversion/conversion_screen.dart';
import '../history/history_screen.dart';
import '../history/services/history_service.dart';

class CalculatorScreen extends StatefulWidget {
  final PreferencesService prefs;
  final CalculatorEngine? engine;

  const CalculatorScreen({super.key, required this.prefs, this.engine});

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  late final CalculatorEngine _engine;
  final StarburstOverlayController _starburstController = StarburstOverlayController();

  @override
  void initState() {
    super.initState();
    AudioService.init();
    HistoryService.instance.init();
    _engine = widget.engine ?? CalculatorEngine();
    _engine.addListener(_onEngineChanged);

    _engine.onStarburstTriggered = () {
      _starburstController.trigger();
    };

    _engine.onCalculationCompleted = (expression, result) {
      HistoryService.instance.addRecord(expression, result);
    };

    _engine.onPlaySound = (type, [digitVal = 0]) {
      final soundEnabled = widget.prefs.soundEnabled;
      switch (type) {
        case 'digit':
          AudioService.playDigitSound(digit: digitVal, soundEnabled: soundEnabled);
          break;
        case 'op':
          AudioService.playOpSound(soundEnabled: soundEnabled);
          break;
        case 'clear':
          AudioService.playClearSound(soundEnabled: soundEnabled);
          break;
        case 'equals':
          AudioService.playEqualsSound(soundEnabled: soundEnabled);
          break;
      }
    };
  }

  @override
  void dispose() {
    _engine.removeListener(_onEngineChanged);
    if (widget.engine == null) {
      _engine.dispose();
    }
    _starburstController.dispose();
    super.dispose();
  }

  void _onEngineChanged() {
    PlatformBridgeService.updateWidgetValue(_engine.resultText);
  }

  void _openSettings() {
    AudioService.playKeySound(soundEnabled: widget.prefs.soundEnabled);
    AudioService.vibrateLight();
    SettingsSheet.show(context, widget.prefs);
  }

  void _openHistory() {
    AudioService.playKeySound(soundEnabled: widget.prefs.soundEnabled);
    AudioService.vibrateLight();
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => HistoryScreen(
          prefs: widget.prefs,
          onRestoreCalculation: (record) {
            _engine.setDisplayState(
              display: record.result,
              expression: record.expression.endsWith('=') ? record.expression : '${record.expression}=',
            );
          },
        ),
      ),
    );
  }

  void _openConversion() {
    AudioService.playKeySound(soundEnabled: widget.prefs.soundEnabled);
    AudioService.vibrateLight();
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ConversionScreen(prefs: widget.prefs),
      ),
    );
  }

  void _showModeSelector(BuildContext context, Color iconColor) {
    AudioService.playKeySound(soundEnabled: widget.prefs.soundEnabled);
    AudioService.vibrateLight();
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1E1C1A),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.0)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 20.0, horizontal: 16.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                  child: Text(
                    'CALCULATOR MODE',
                    style: TextStyle(
                      fontFamily: 'BarlowCondensed',
                      fontSize: 14.0,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 2.0,
                      color: Color(0xFFC88208),
                    ),
                  ),
                ),
                ListTile(
                  leading: const Icon(Icons.calculate_outlined, color: Color(0xFFEDE8E1)),
                  title: const Text('Basic Calculator',
                      style: TextStyle(fontFamily: 'BarlowCondensed', fontSize: 18.0, color: Color(0xFFEDE8E1))),
                  trailing: _engine.mode == CalculatorMode.basic
                      ? const Icon(Icons.check, color: Color(0xFFC88208))
                      : null,
                  onTap: () {
                    Navigator.pop(ctx);
                    _engine.setMode(CalculatorMode.basic);
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.functions_rounded, color: Color(0xFFEDE8E1)),
                  title: const Text('Scientific Calculator',
                      style: TextStyle(fontFamily: 'BarlowCondensed', fontSize: 18.0, color: Color(0xFFEDE8E1))),
                  trailing: _engine.mode == CalculatorMode.scientific
                      ? const Icon(Icons.check, color: Color(0xFFC88208))
                      : null,
                  onTap: () {
                    Navigator.pop(ctx);
                    _engine.setMode(CalculatorMode.scientific);
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.swap_horiz_rounded, color: Color(0xFFEDE8E1)),
                  title: const Text('Unit Conversion',
                      style: TextStyle(fontFamily: 'BarlowCondensed', fontSize: 18.0, color: Color(0xFFEDE8E1))),
                  trailing: _engine.mode == CalculatorMode.conversion
                      ? const Icon(Icons.check, color: Color(0xFFC88208))
                      : null,
                  onTap: () {
                    Navigator.pop(ctx);
                    _openConversion();
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([widget.prefs, _engine]),
      builder: (context, child) {
        final skin = widget.prefs.currentSkin;
        final isScientific = _engine.mode == CalculatorMode.scientific;

        return Scaffold(
          backgroundColor: skin.backgroundColor,
          body: NoiseGrainOverlay(
            opacity: 0.012, // Section 02: 1–1.5% fine monochromatic grain
            child: LayoutBuilder(
              builder: (context, constraints) {
                final W = constraints.maxWidth;
                final H = constraints.maxHeight;

                final stageTop = isScientific ? H * 0.125 : H * DisplayMetrics.mainDigitTopFraction;
                final stageHeight = isScientific ? H * 0.200 : H * DisplayMetrics.mainDigitHeightFraction;
                final scientificTop = H * 0.330;
                final scientificHeight = H * 0.235;
                final keypadTop = isScientific ? H * 0.575 : H * 0.495;
                final keypadHeight = isScientific ? H * 0.380 : H * 0.445;

                return Stack(
                  children: [
                    // Zone 1: Top Bar - Mode Selector, Live Expression & History/Settings
                    Positioned(
                      top: H * 0.075,
                      left: 0,
                      right: 0,
                      height: H * 0.055,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          // Left Mode Pill Button
                          Positioned(
                            left: W * 0.05,
                            child: GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTap: () => _showModeSelector(context, skin.settingsIconColor),
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 6.0),
                                decoration: BoxDecoration(
                                  color: skin.settingsIconColor.withOpacity(0.08),
                                  borderRadius: BorderRadius.circular(16.0),
                                  border: Border.all(
                                    color: skin.settingsIconColor.withOpacity(0.2),
                                    width: 1.0,
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      isScientific
                                          ? Icons.functions_rounded
                                          : Icons.calculate_outlined,
                                      size: 16.0,
                                      color: skin.settingsIconColor,
                                    ),
                                    const SizedBox(width: 4.0),
                                    Text(
                                      isScientific ? 'SCI' : 'BASIC',
                                      style: TextStyle(
                                        fontFamily: 'BarlowCondensed',
                                        fontSize: 13.0,
                                        fontWeight: FontWeight.w700,
                                        letterSpacing: 1.0,
                                        color: skin.settingsIconColor,
                                      ),
                                    ),
                                    const SizedBox(width: 2.0),
                                    Icon(
                                      Icons.arrow_drop_down,
                                      size: 16.0,
                                      color: skin.settingsIconColor,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),

                          // Centered live equation readout ("Show Your Work")
                          Positioned(
                            left: W * 0.32,
                            right: W * 0.28,
                            child: Center(
                              child: ExpressionDisplay(
                                expression: _engine.expression,
                                skin: skin,
                              ),
                            ),
                          ),

                          // Top-right History & Settings Buttons
                          Positioned(
                            right: W * 0.05,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                GestureDetector(
                                  behavior: HitTestBehavior.opaque,
                                  onTap: _openHistory,
                                  child: Container(
                                    padding: const EdgeInsets.all(6.0),
                                    child: Icon(
                                      Icons.history_rounded,
                                      color: skin.settingsIconColor,
                                      size: DisplayMetrics.settingsIconSize + 2,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 2.0),
                                GestureDetector(
                                  behavior: HitTestBehavior.opaque,
                                  onTap: _openSettings,
                                  child: Container(
                                    padding: const EdgeInsets.all(6.0),
                                    child: SettingsSlidersIcon(
                                      color: skin.settingsIconColor,
                                      size: DisplayMetrics.settingsIconSize,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Zone 2: 3D Interactive Number Stage (Dominates screen per Section 03 & 04)
                    AnimatedPositioned(
                      duration: const Duration(milliseconds: 250),
                      curve: Curves.easeInOut,
                      top: stageTop,
                      left: 0,
                      right: 0,
                      height: stageHeight,
                      child: Center(
                        child: ThreeDNumberDisplay(
                          formattedValue: _engine.resultText,
                          skin: skin,
                          targetHeight: stageHeight,
                          reducedMotion: widget.prefs.reducedMotion,
                          soundEnabled: widget.prefs.soundEnabled,
                          isIdleZero: _engine.isIdleZeroState,
                          starburstController: _starburstController,
                        ),
                      ),
                    ),

                    // Zone 2.5: Expandable Scientific Keypad (Feature 1)
                    if (isScientific)
                      AnimatedPositioned(
                        duration: const Duration(milliseconds: 250),
                        curve: Curves.easeInOut,
                        top: scientificTop,
                        left: W * 0.02,
                        right: W * 0.02,
                        height: scientificHeight,
                        child: ScientificKeypad(
                          engine: _engine,
                          skin: skin,
                          soundEnabled: widget.prefs.soundEnabled,
                          reducedMotion: widget.prefs.reducedMotion,
                        ),
                      ),

                    // Zone 3: Keypad Grid (Section 08: 4x5 borderless typographic grid)
                    AnimatedPositioned(
                      duration: const Duration(milliseconds: 250),
                      curve: Curves.easeInOut,
                      top: keypadTop,
                      left: W * 0.02,
                      right: W * 0.02,
                      height: keypadHeight,
                      child: Keypad(
                        engine: _engine,
                        skin: skin,
                        soundEnabled: widget.prefs.soundEnabled,
                        reducedMotion: widget.prefs.reducedMotion,
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        );
      },
    );
  }
}
