import 'package:flutter/material.dart';
import '../../core/services/preferences_service.dart';
import '../../core/services/audio_service.dart';
import 'widgets/plus_banner.dart';
import 'widgets/skin_carousel.dart';
import 'widgets/setting_tile.dart';
import '../skins/skin_gallery_screen.dart';
import '../membership/membership_screen.dart';
import '../widgets_gallery/widgets_gallery_screen.dart';
import '../wallpapers/wallpapers_screen.dart';
import '../shop/shop_screen.dart';
import '../support/support_screen.dart';
import '../support/quick_guide_screen.dart';
import '../legal/terms_privacy_screen.dart';

class SettingsSheet extends StatelessWidget {
  final PreferencesService prefs;

  const SettingsSheet({super.key, required this.prefs});

  static void show(BuildContext context, PreferencesService prefs) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => SettingsSheet(prefs: prefs),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: prefs,
      builder: (context, child) {
        final activeSkin = prefs.currentSkin;
        final isPlus = prefs.isPlusMember;

        return Container(
          height: MediaQuery.of(context).size.height * 0.92,
          decoration: const BoxDecoration(
            color: Color(0xFF141416),
            borderRadius: BorderRadius.vertical(top: Radius.circular(28.0)),
          ),
          child: Column(
            children: [
              // Top Drag Handle & Header
              const SizedBox(height: 12.0),
              Container(
                width: 36.0,
                height: 4.0,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(2.0),
                ),
              ),
              const SizedBox(height: 8.0),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 8.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const SizedBox(width: 32.0), // Spacer
                    const Text(
                      '!Calculator',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18.0,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.2,
                      ),
                    ),
                    IconButton(
                      icon: Container(
                        padding: const EdgeInsets.all(4.0),
                        decoration: const BoxDecoration(
                          color: Color(0xFF26262A),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.close_rounded,
                          color: Color(0xFFC7CBD1),
                          size: 18.0,
                        ),
                      ),
                      onPressed: () {
                        AudioService.playKeySound();
                        Navigator.pop(context);
                      },
                    ),
                  ],
                ),
              ),

              // Scrollable content
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.only(bottom: 40.0),
                  children: [
                    const SizedBox(height: 8.0),

                    // PLUS Banner
                    PlusBanner(
                      isPlusMember: isPlus,
                      onTap: () {
                        AudioService.playKeySound();
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => MembershipScreen(prefs: prefs),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 24.0),

                    // SKINS Section
                    _buildSectionHeader(
                      title: 'SKINS',
                      trailing: GestureDetector(
                        onTap: () {
                          AudioService.playKeySound();
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => SkinGalleryScreen(prefs: prefs),
                            ),
                          );
                        },
                        child: const Text(
                          'View All',
                          style: TextStyle(
                            color: Color(0xFF38BDF8),
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8.0),
                    SkinCarousel(
                      activeSkinId: activeSkin.id,
                      isPlusMember: isPlus,
                      onSelectSkin: (skin) async {
                        AudioService.playKeySound();
                        AudioService.vibrateLight();
                        if (skin.isPremium && !isPlus) {
                          // Open upgrade modal
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => MembershipScreen(prefs: prefs),
                            ),
                          );
                        } else {
                          await prefs.setSkin(skin.id);
                        }
                      },
                      onUpgradeRequired: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => MembershipScreen(prefs: prefs),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 24.0),

                    // SETTINGS Section
                    _buildSectionHeader(title: 'SETTINGS'),
                    const SizedBox(height: 8.0),
                    _buildGroupedCard([
                      SettingTile(
                        leadingIcon: const Icon(Icons.volume_up_rounded, color: Color(0xFF60A5FA), size: 20.0),
                        title: 'Sound & Music',
                        trailing: Switch(
                          value: prefs.soundEnabled,
                          activeColor: const Color(0xFFFFA000),
                          activeTrackColor: const Color(0xFF78350F),
                          inactiveThumbColor: const Color(0xFF8E8E93),
                          inactiveTrackColor: const Color(0xFF2C2D32),
                          onChanged: (val) {
                            AudioService.playKeySound();
                            prefs.setSoundEnabled(val);
                          },
                        ),
                      ),
                      SettingTile(
                        leadingIcon: const Icon(Icons.menu_book_rounded, color: Color(0xFFF472B6), size: 20.0),
                        title: 'Quick Guide',
                        showDivider: false,
                        onTap: () {
                          AudioService.playKeySound();
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => const QuickGuideScreen()),
                          );
                        },
                      ),
                    ]),
                    const SizedBox(height: 24.0),

                    // MEMBERS Section
                    _buildSectionHeader(
                      title: 'MEMBERS',
                      badge: Container(
                        padding: const EdgeInsets.all(2.0),
                        decoration: const BoxDecoration(
                          color: Color(0xFF9333EA),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.add, size: 12.0, color: Colors.white),
                      ),
                    ),
                    const SizedBox(height: 8.0),
                    _buildGroupedCard([
                      SettingTile(
                        leadingIcon: const Icon(Icons.grid_view_rounded, color: Color(0xFFFB923C), size: 20.0),
                        title: 'Widgets',
                        onTap: () {
                          AudioService.playKeySound();
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => const WidgetsGalleryScreen()),
                          );
                        },
                      ),
                      SettingTile(
                        leadingIcon: const Icon(Icons.palette_rounded, color: Color(0xFFEC4899), size: 20.0),
                        title: 'Wallpapers',
                        onTap: () {
                          AudioService.playKeySound();
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => const WallpapersScreen()),
                          );
                        },
                      ),
                      SettingTile(
                        leadingIcon: const Icon(Icons.percent_rounded, color: Color(0xFFF43F5E), size: 20.0),
                        title: 'Shop Discount',
                        showDivider: false,
                        onTap: () {
                          AudioService.playKeySound();
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => const ShopScreen(isDiscountFocus: true)),
                          );
                        },
                      ),
                    ]),
                    const SizedBox(height: 24.0),

                    // SUPPORT Section
                    _buildSectionHeader(title: 'SUPPORT'),
                    const SizedBox(height: 8.0),
                    _buildGroupedCard([
                      SettingTile(
                        leadingIcon: const Icon(Icons.help_rounded, color: Color(0xFF9CA3AF), size: 20.0),
                        title: 'Support',
                        onTap: () {
                          AudioService.playKeySound();
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => const SupportScreen()),
                          );
                        },
                      ),
                      SettingTile(
                        leadingIcon: const Icon(Icons.shopping_bag_rounded, color: Color(0xFF9CA3AF), size: 20.0),
                        title: 'Shop',
                        onTap: () {
                          AudioService.playKeySound();
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => const ShopScreen()),
                          );
                        },
                      ),
                      SettingTile(
                        leadingIcon: const Icon(Icons.mail_rounded, color: Color(0xFF9CA3AF), size: 20.0),
                        title: 'Get Newsletter',
                        onTap: () => _showNewsletterDialog(context),
                      ),
                      SettingTile(
                        leadingIcon: const Icon(Icons.shield_rounded, color: Color(0xFF9CA3AF), size: 20.0),
                        title: 'Terms & Privacy',
                        onTap: () {
                          AudioService.playKeySound();
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => const TermsPrivacyScreen()),
                          );
                        },
                      ),
                      SettingTile(
                        leadingIcon: const Icon(Icons.open_in_new_rounded, color: Color(0xFF9CA3AF), size: 20.0),
                        title: 'Visit Website',
                        showDivider: false,
                        onTap: () {
                          AudioService.playKeySound();
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              backgroundColor: Color(0xFF22242A),
                              content: Text(
                                'Kalculator 3D Website: https://kalculator.app',
                                style: TextStyle(color: Colors.white),
                              ),
                            ),
                          );
                        },
                      ),
                    ]),
                    const SizedBox(height: 28.0),

                    // !BORING APPS Section (Reference Page 9)
                    _buildSectionHeader(title: '!BORING APPS'),
                    const SizedBox(height: 12.0),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          _buildBoringAppIcon(
                            context: context,
                            icon: Icons.wb_sunny_rounded,
                            name: '!Weather',
                            color: const Color(0xFFFFA000),
                          ),
                          _buildBoringAppIcon(
                            context: context,
                            icon: Icons.camera_alt_rounded,
                            name: '!Camera',
                            color: const Color(0xFF9CA3AF),
                          ),
                          _buildBoringAppIcon(
                            context: context,
                            icon: Icons.check_circle_rounded,
                            name: '!Habits',
                            color: const Color(0xFF34D399),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  static Widget _buildSectionHeader({
    required String title,
    Widget? badge,
    Widget? trailing,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: Color(0xFF6E6E77),
                  fontSize: 12.0,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.5,
                ),
              ),
              if (badge != null) ...[
                const SizedBox(width: 6.0),
                badge,
              ],
            ],
          ),
          if (trailing != null) trailing,
        ],
      ),
    );
  }

  static Widget _buildGroupedCard(List<Widget> children) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16.0),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1F24),
        borderRadius: BorderRadius.circular(18.0),
      ),
      child: Column(children: children),
    );
  }

  static Widget _buildBoringAppIcon({
    required BuildContext context,
    required IconData icon,
    required String name,
    required Color color,
  }) {
    return GestureDetector(
      onTap: () {
        AudioService.playKeySound();
        showDialog(
          context: context,
          builder: (ctx) => AlertDialog(
            backgroundColor: const Color(0xFF1A1B20),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.0)),
            title: Text(name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
            content: Text(
              '$name is an upcoming sibling application in the !Boring suite, sharing the same craftsmanship and tactile design aesthetic.',
              style: const TextStyle(color: Color(0xFF9E9EA6), fontSize: 13.5, height: 1.4),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Got it', style: TextStyle(color: Colors.white)),
              ),
            ],
          ),
        );
      },
      child: Column(
        children: [
          Container(
            width: 60.0,
            height: 60.0,
            decoration: BoxDecoration(
              color: const Color(0xFF22242B),
              borderRadius: BorderRadius.circular(18.0),
              border: Border.all(color: Colors.white.withOpacity(0.08)),
            ),
            child: Icon(icon, color: color, size: 28.0),
          ),
          const SizedBox(height: 6.0),
          Text(
            name,
            style: const TextStyle(
              color: Color(0xFFCCCCCC),
              fontSize: 12.0,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  static void _showNewsletterDialog(BuildContext context) {
    AudioService.playKeySound();
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1A1B20),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.0)),
        title: const Text('Get Newsletter', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Stay tuned for updates on new 3D skins, experimental physical hardware, and app updates.',
              style: TextStyle(color: Color(0xFF9E9EA6), fontSize: 13.0, height: 1.4),
            ),
            const SizedBox(height: 14.0),
            TextField(
              controller: controller,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: 'Enter your email',
                hintStyle: const TextStyle(color: Color(0xFF66666E)),
                filled: true,
                fillColor: const Color(0xFF24252C),
                contentPadding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 12.0),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12.0),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel', style: TextStyle(color: Color(0xFF8E8E93))),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  backgroundColor: Color(0xFF22242A),
                  content: Text(
                    'Honest limitation: Remote newsletter backend is not connected. Thank you for your interest!',
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: Colors.black,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.0)),
            ),
            child: const Text('Subscribe'),
          ),
        ],
      ),
    );
  }
}
