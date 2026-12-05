import 'package:flutter/material.dart';
import '../../../core/theme/app_skin.dart';
import '../../skins/widgets/skin_cube_preview.dart';

class SkinCarousel extends StatelessWidget {
  final AppSkinId activeSkinId;
  final bool isPlusMember;
  final ValueChanged<SkinDefinition> onSelectSkin;
  final VoidCallback onUpgradeRequired;

  const SkinCarousel({
    super.key,
    required this.activeSkinId,
    required this.isPlusMember,
    required this.onSelectSkin,
    required this.onUpgradeRequired,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 120.0,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 16.0),
        scrollDirection: Axis.horizontal,
        itemCount: AppSkins.all.length,
        separatorBuilder: (context, index) => const SizedBox(width: 12.0),
        itemBuilder: (context, index) {
          final skin = AppSkins.all[index];
          final isSelected = skin.id == activeSkinId;
          final isLocked = skin.isPremium && !isPlusMember;

          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () {
              if (isLocked) {
                // Show preview option or upgrade prompt
                onSelectSkin(skin);
              } else {
                onSelectSkin(skin);
              }
            },
            child: Container(
              width: 96.0,
              padding: const EdgeInsets.symmetric(vertical: 10.0, horizontal: 8.0),
              decoration: BoxDecoration(
                color: isSelected ? const Color(0xFF2C2D32) : const Color(0xFF1E1F24),
                borderRadius: BorderRadius.circular(16.0),
                border: Border.all(
                  color: isSelected
                      ? const Color(0xFF3880FF)
                      : Colors.white.withOpacity(0.08),
                  width: isSelected ? 2.0 : 1.0,
                ),
              ),
              child: Stack(
                children: [
                  Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SkinCubePreview(skin: skin, size: 48.0),
                      const SizedBox(height: 8.0),
                      Text(
                        skin.name,
                        style: TextStyle(
                          fontSize: 13.0,
                          fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                          color: isSelected ? Colors.white : const Color(0xFFB0B0B8),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                  if (isLocked)
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: Container(
                        padding: const EdgeInsets.all(3.0),
                        decoration: const BoxDecoration(
                          color: Color(0xCC000000),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.lock_rounded,
                          size: 11.0,
                          color: Color(0xFFE2E2E6),
                        ),
                      ),
                    )
                  else if (isSelected)
                    Positioned(
                      top: 0,
                      right: 0,
                      child: Container(
                        padding: const EdgeInsets.all(2.0),
                        decoration: const BoxDecoration(
                          color: Color(0xFF3880FF),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.check,
                          size: 11.0,
                          color: Colors.white,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
