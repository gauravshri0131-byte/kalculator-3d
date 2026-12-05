import 'package:flutter/material.dart';
import '../../core/theme/app_skin.dart';
import '../../core/services/audio_service.dart';
import '../../core/services/platform_bridge_service.dart';
import '../calculator/widgets/extruded_text.dart';

class WidgetsGalleryScreen extends StatefulWidget {
  const WidgetsGalleryScreen({super.key});

  @override
  State<WidgetsGalleryScreen> createState() => _WidgetsGalleryScreenState();
}

class _WidgetsGalleryScreenState extends State<WidgetsGalleryScreen> {
  String _widgetValue = '19.8';
  bool _pinning = false;

  void _onWidgetAction(String action) {
    AudioService.playKeySound();
    AudioService.vibrateLight();
    setState(() {
      if (action == 'C') {
        _widgetValue = '0';
      } else if (action == '÷') {
        _widgetValue = '25';
      } else if (action == '×') {
        _widgetValue = '99';
      } else if (action == '=') {
        _widgetValue = '42,890';
      } else if (action == 'digit') {
        if (_widgetValue == '0') {
          _widgetValue = '7';
        } else if (_widgetValue.length < 5) {
          _widgetValue += '7';
        } else {
          _widgetValue = '7';
        }
      }
    });
  }

  Future<void> _pinWidgetToHomeScreen() async {
    AudioService.playKeySound();
    AudioService.vibrateMedium();
    setState(() => _pinning = true);

    final success = await PlatformBridgeService.pinWidget();
    setState(() => _pinning = false);

    if (mounted) {
      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            backgroundColor: Color(0xFF1E293B),
            content: Text(
              'Widget pinned! Check your Android home screen.',
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
            ),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            backgroundColor: Color(0xFF1E293B),
            content: Text(
              'Follow the manual steps below: Long-press your Home Screen and select "Widgets" -> "Kalculator 3D".',
              style: TextStyle(color: Colors.white),
            ),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF101114),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 18.0),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Widgets',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w700,
            fontSize: 18.0,
          ),
        ),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
        children: [
          // Banner
          Container(
            padding: const EdgeInsets.all(14.0),
            decoration: BoxDecoration(
              color: const Color(0xFF1E1F26),
              borderRadius: BorderRadius.circular(16.0),
              border: Border.all(color: Colors.white.withOpacity(0.08)),
            ),
            child: const Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.widgets_rounded, color: Color(0xFFD4950A), size: 22.0),
                SizedBox(width: 12.0),
                Expanded(
                  child: Text(
                    'Interactive 3D Home Screen Widgets. Pin directly to your Android launcher or add via the home screen widget picker.',
                    style: TextStyle(
                      color: Color(0xFFC7CBD1),
                      fontSize: 12.5,
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24.0),

          // Widget 1: Interactive 4x2 Quick Calculator
          const Text(
            '4×2 Interactive 3D Calculator Widget',
            style: TextStyle(color: Colors.white, fontSize: 16.0, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 10.0),
          Container(
            padding: const EdgeInsets.all(18.0),
            decoration: BoxDecoration(
              color: const Color(0xFF16171B),
              borderRadius: BorderRadius.circular(24.0),
              border: Border.all(color: Colors.white.withOpacity(0.12)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.5),
                  blurRadius: 16.0,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('KALCULATOR 3D', style: TextStyle(color: Color(0xFFD4950A), fontSize: 11.0, letterSpacing: 2.0, fontWeight: FontWeight.w800)),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 3.0),
                      decoration: BoxDecoration(
                        color: const Color(0xFF272930),
                        borderRadius: BorderRadius.circular(8.0),
                      ),
                      child: const Text('READY', style: TextStyle(color: Color(0xFFD1D5DB), fontSize: 10.0, fontWeight: FontWeight.w700)),
                    ),
                  ],
                ),
                const SizedBox(height: 12.0),
                GestureDetector(
                  onTap: () => _onWidgetAction('digit'),
                  child: Center(
                    child: ExtrudedText(
                      text: _widgetValue,
                      fontSize: 52.0,
                      skin: AppSkins.graphite,
                    ),
                  ),
                ),
                const SizedBox(height: 12.0),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildInteractiveBtn('C', () => _onWidgetAction('C')),
                    _buildInteractiveBtn('÷', () => _onWidgetAction('÷')),
                    _buildInteractiveBtn('×', () => _onWidgetAction('×')),
                    _buildInteractiveBtn('=', () => _onWidgetAction('=')),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16.0),

          // Pin Button
          ElevatedButton.icon(
            onPressed: _pinning ? null : _pinWidgetToHomeScreen,
            icon: const Icon(Icons.add_to_home_screen_rounded, size: 20.0),
            label: Text(_pinning ? 'Pinning...' : 'Pin Widget to Home Screen'),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFD4950A),
              foregroundColor: const Color(0xFF18140C),
              minimumSize: const Size.fromHeight(50),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.0)),
              textStyle: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15.0),
            ),
          ),
          const SizedBox(height: 28.0),

          // Widget 2: Andy 2x2 Minimalist
          const Text(
            '2×2 Andy Monolith Widget',
            style: TextStyle(color: Colors.white, fontSize: 16.0, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 10.0),
          Container(
            width: double.infinity,
            height: 150.0,
            padding: const EdgeInsets.all(16.0),
            decoration: BoxDecoration(
              color: AppSkins.andy.backgroundColor,
              borderRadius: BorderRadius.circular(24.0),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.3),
                  blurRadius: 12.0,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: const Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ExtrudedText(
                  text: '0',
                  fontSize: 74.0,
                  skin: AppSkins.andy,
                  isIdleZero: true,
                ),
                SizedBox(height: 4.0),
                Text(
                  'TAP TO LAUNCH',
                  style: TextStyle(
                    color: Color(0xFF5A2A00),
                    fontSize: 10.0,
                    letterSpacing: 2.0,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 28.0),

          // Manual Instructions
          const Text(
            'How to add widgets manually',
            style: TextStyle(color: Colors.white, fontSize: 15.0, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 10.0),
          _buildStep(1, 'Long-press any empty space on your Android home screen.'),
          _buildStep(2, 'Tap "Widgets" from the popup menu.'),
          _buildStep(3, 'Scroll to "Kalculator 3D" and drag the widget to your home screen.'),
          const SizedBox(height: 20.0),
        ],
      ),
    );
  }

  Widget _buildInteractiveBtn(String label, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 54.0,
        height: 38.0,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: const Color(0xFF262832),
          borderRadius: BorderRadius.circular(12.0),
          border: Border.all(color: Colors.white.withOpacity(0.08)),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: label == '='
                ? const Color(0xFFD92323)
                : (label == '÷' || label == '×' ? const Color(0xFFDF9B1A) : Colors.white),
            fontSize: 17.0,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }

  static Widget _buildStep(int num, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 20.0,
            height: 20.0,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Text(
              '$num',
              style: const TextStyle(color: Colors.white, fontSize: 11.0, fontWeight: FontWeight.w700),
            ),
          ),
          const SizedBox(width: 10.0),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(color: Color(0xFF9E9EA6), fontSize: 13.0, height: 1.3),
            ),
          ),
        ],
      ),
    );
  }
}
