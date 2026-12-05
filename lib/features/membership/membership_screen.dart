import 'package:flutter/material.dart';
import '../../core/services/preferences_service.dart';
import '../../core/services/audio_service.dart';

class MembershipScreen extends StatelessWidget {
  final PreferencesService prefs;

  const MembershipScreen({super.key, required this.prefs});

  @override
  Widget build(BuildContext context) {
    final isPlus = prefs.isPlusMember;

    return Scaffold(
      backgroundColor: const Color(0xFF121214),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close_rounded, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Kalculator PLUS',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w700,
            fontSize: 18.0,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 12.0),
          children: [
            // Hero Icon
            Center(
              child: Container(
                width: 80.0,
                height: 80.0,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF8B5CF6), Color(0xFFEC4899)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(24.0),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF8B5CF6).withOpacity(0.35),
                      blurRadius: 20.0,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.auto_awesome,
                  size: 40.0,
                  color: Colors.white,
                ),
              ),
            ),
            const SizedBox(height: 20.0),

            // Title & Subtitle
            const Center(
              child: Text(
                'Unlock Everything',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 26.0,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.5,
                ),
              ),
            ),
            const SizedBox(height: 8.0),
            const Center(
              child: Text(
                'Experience full 3D skins, widgets, and exclusive perks while supporting independent craftsmanship.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Color(0xFF9E9EA6),
                  fontSize: 14.5,
                  height: 1.4,
                ),
              ),
            ),
            const SizedBox(height: 28.0),

            // Feature List
            _buildFeatureRow(
              icon: Icons.palette_outlined,
              title: 'All Premium 3D Skins',
              subtitle: 'Unlock Karat 24K Gold, Cedar Emerald, Normal Map, Wireframe & Opal.',
            ),
            _buildFeatureRow(
              icon: Icons.widgets_outlined,
              title: 'Home Screen 3D Widgets',
              subtitle: 'Place real-time responsive 3D calculator widgets on your home screen.',
            ),
            _buildFeatureRow(
              icon: Icons.wallpaper_rounded,
              title: 'Ultra-HD 3D Wallpapers',
              subtitle: 'Exclusive downloadable handcrafted 3D numeral wallpaper renders.',
            ),
            _buildFeatureRow(
              icon: Icons.star_border_rounded,
              title: 'Early Feature Access',
              subtitle: 'Get all future experimental skins, gestures and tools first.',
            ),
            const SizedBox(height: 24.0),

            // Honest billing note banner
            Container(
              padding: const EdgeInsets.all(14.0),
              decoration: BoxDecoration(
                color: const Color(0xFF1E1F24),
                borderRadius: BorderRadius.circular(14.0),
                border: Border.all(color: Colors.white.withOpacity(0.08)),
              ),
              child: const Row(
                children: [
                  Icon(Icons.info_outline_rounded, color: Color(0xFFA5B4FC), size: 20.0),
                  SizedBox(width: 12.0),
                  Expanded(
                    child: Text(
                      'Honest Integration: Google Play Billing product credentials are not bundled in this build. You can activate Demo Mode below to unlock all features instantly for evaluation.',
                      style: TextStyle(
                        color: Color(0xFFC7CBD1),
                        fontSize: 12.5,
                        height: 1.35,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24.0),

            // Primary Action Button
            ElevatedButton(
              onPressed: () async {
                AudioService.playKeySound();
                AudioService.vibrateMedium();
                final newState = !isPlus;
                await prefs.setPlusMember(newState);
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      backgroundColor: const Color(0xFF22242A),
                      content: Text(
                        newState
                            ? 'Demo Mode: PLUS features unlocked! Enjoy all skins & widgets.'
                            : 'PLUS membership deactivated.',
                        style: const TextStyle(color: Colors.white),
                      ),
                    ),
                  );
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: isPlus ? const Color(0xFF2A2B32) : Colors.white,
                foregroundColor: isPlus ? Colors.white : Colors.black,
                padding: const EdgeInsets.symmetric(vertical: 16.0),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16.0),
                ),
                elevation: 0,
              ),
              child: Text(
                isPlus ? 'Deactivate PLUS (Demo)' : 'Activate PLUS (Demo Mode)',
                style: const TextStyle(
                  fontSize: 16.0,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(height: 12.0),

            // Restore Purchases
            Center(
              child: TextButton(
                onPressed: () {
                  AudioService.playKeySound();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      backgroundColor: const Color(0xFF22242A),
                      content: Text(
                        isPlus
                            ? 'Local status restored: PLUS is Active.'
                            : 'No prior purchases found in local session.',
                        style: const TextStyle(color: Colors.white),
                      ),
                    ),
                  );
                },
                child: const Text(
                  'Restore Purchases',
                  style: TextStyle(
                    color: Color(0xFF8E8E93),
                    fontSize: 13.0,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFeatureRow({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8.0),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.06),
              borderRadius: BorderRadius.circular(10.0),
            ),
            child: Icon(icon, size: 20.0, color: const Color(0xFFE2E4E9)),
          ),
          const SizedBox(width: 14.0),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 15.0,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2.0),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: Color(0xFF8E8E96),
                    fontSize: 13.0,
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
