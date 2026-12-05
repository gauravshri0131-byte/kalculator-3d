import 'package:flutter/material.dart';
import '../../core/theme/app_skin.dart';
import '../../core/services/preferences_service.dart';
import '../../core/services/audio_service.dart';
import 'widgets/skin_cube_preview.dart';
import '../membership/membership_screen.dart';

class SkinGalleryScreen extends StatelessWidget {
  final PreferencesService prefs;

  const SkinGalleryScreen({super.key, required this.prefs});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: prefs,
      builder: (context, child) {
        final activeSkin = prefs.currentSkin;
        final isPlus = prefs.isPlusMember;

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
              'Skin Gallery',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w700,
                fontSize: 18.0,
              ),
            ),
            centerTitle: true,
          ),
          body: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
            itemCount: AppSkins.all.length,
            separatorBuilder: (context, index) => const SizedBox(height: 16.0),
            itemBuilder: (context, index) {
              final skin = AppSkins.all[index];
              final isSelected = skin.id == activeSkin.id;
              final isLocked = skin.isPremium && !isPlus;

              return Container(
                padding: const EdgeInsets.all(16.0),
                decoration: BoxDecoration(
                  color: isSelected ? const Color(0xFF22242B) : const Color(0xFF17181D),
                  borderRadius: BorderRadius.circular(20.0),
                  border: Border.all(
                    color: isSelected
                        ? const Color(0xFF3880FF)
                        : Colors.white.withOpacity(0.06),
                    width: isSelected ? 2.0 : 1.0,
                  ),
                ),
                child: Row(
                  children: [
                    // 3D Cube Preview
                    SkinCubePreview(skin: skin, size: 64.0),
                    const SizedBox(width: 16.0),

                    // Title & Description
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                skin.name,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 17.0,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              if (isLocked) ...[
                                const SizedBox(width: 6.0),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 6.0, vertical: 2.0),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF6B21A8),
                                    borderRadius: BorderRadius.circular(6.0),
                                  ),
                                  child: const Text(
                                    'PLUS',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 10.0,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                              ] else if (skin.isPremium) ...[
                                const SizedBox(width: 6.0),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 6.0, vertical: 2.0),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF10B981),
                                    borderRadius: BorderRadius.circular(6.0),
                                  ),
                                  child: const Text(
                                    'UNLOCKED',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 10.0,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                          const SizedBox(height: 4.0),
                          Text(
                            _getSkinDescription(skin.id),
                            style: const TextStyle(
                              color: Color(0xFF8E8E96),
                              fontSize: 12.5,
                              height: 1.3,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(width: 8.0),

                    // Action button
                    if (isSelected)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 8.0),
                        decoration: BoxDecoration(
                          color: const Color(0xFF3880FF),
                          borderRadius: BorderRadius.circular(12.0),
                        ),
                        child: const Text(
                          'Active',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 13.0,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      )
                    else if (isLocked)
                      ElevatedButton(
                        onPressed: () {
                          AudioService.playKeySound();
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => MembershipScreen(prefs: prefs),
                            ),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF2E243A),
                          foregroundColor: const Color(0xFFC084FC),
                          padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 8.0),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12.0),
                          ),
                          elevation: 0,
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.lock_rounded, size: 13.0),
                            SizedBox(width: 4.0),
                            Text('Unlock', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700)),
                          ],
                        ),
                      )
                    else
                      OutlinedButton(
                        onPressed: () async {
                          AudioService.playKeySound();
                          AudioService.vibrateLight();
                          await prefs.setSkin(skin.id);
                        },
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.white,
                          side: BorderSide(color: Colors.white.withOpacity(0.2)),
                          padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 8.0),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12.0),
                          ),
                        ),
                        child: const Text('Apply', style: TextStyle(fontSize: 13.0, fontWeight: FontWeight.w600)),
                      ),
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }

  String _getSkinDescription(AppSkinId id) {
    switch (id) {
      case AppSkinId.graphite:
        return 'Charcoal canvas with pale silver extruded numerals and amber operators.';
      case AppSkinId.andy:
        return 'Vivid warm orange canvas with deep obsidian extruded digits.';
      case AppSkinId.chroma:
        return 'Deep iridescent space obsidian with spectral chromatic dispersion on beveled edges.';
      case AppSkinId.karat:
        return 'Polished 24K gold metallic extrusion on rich obsidian dark background.';
      case AppSkinId.cedar:
        return 'Deep organic forest emerald tones with pale sage face and jade accents.';
      case AppSkinId.opal:
        return 'Luminescent pearl pastel canvas with soft directional diffusion.';
      case AppSkinId.normal:
        return '3D normal-map tangent space visual with RGB gradient illumination.';
      case AppSkinId.wireframe:
        return 'Pitch black minimalism with glowing neon cyan vector wireframe contours.';
    }
  }
}
