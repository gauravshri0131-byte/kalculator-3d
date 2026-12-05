import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import '../../core/theme/app_skin.dart';
import '../../core/services/audio_service.dart';
import '../../core/services/platform_bridge_service.dart';
import '../calculator/widgets/extruded_text.dart';

class WallpaperItem {
  final String title;
  final SkinDefinition skin;
  final String sampleText;

  const WallpaperItem({
    required this.title,
    required this.skin,
    required this.sampleText,
  });
}

class WallpapersScreen extends StatefulWidget {
  const WallpapersScreen({super.key});

  @override
  State<WallpapersScreen> createState() => _WallpapersScreenState();
}

class _WallpapersScreenState extends State<WallpapersScreen> {
  // Custom wallpaper state
  String _customText = '19.8';
  SkinDefinition _customSkin = AppSkins.andy;
  final TextEditingController _textController = TextEditingController(text: '19.8');

  static const List<WallpaperItem> presetWallpapers = [
    WallpaperItem(title: 'Andy 19.8', skin: AppSkins.andy, sampleText: '19.8'),
    WallpaperItem(title: 'Andy Monolith 0', skin: AppSkins.andy, sampleText: '0'),
    WallpaperItem(title: 'Graphite 42,890', skin: AppSkins.graphite, sampleText: '42,890'),
    WallpaperItem(title: 'Karat 24K Gold', skin: AppSkins.karat, sampleText: '777'),
    WallpaperItem(title: 'Chroma Iridescent', skin: AppSkins.chroma, sampleText: '99'),
    WallpaperItem(title: 'Cedar Forest', skin: AppSkins.cedar, sampleText: '3.14'),
    WallpaperItem(title: 'Opal Ceramic', skin: AppSkins.opal, sampleText: '8888'),
    WallpaperItem(title: 'Normal Map Space', skin: AppSkins.normal, sampleText: '42'),
  ];

  static const List<SkinDefinition> availableSkins = [
    AppSkins.andy,
    AppSkins.graphite,
    AppSkins.chroma,
    AppSkins.karat,
    AppSkins.cedar,
    AppSkins.opal,
    AppSkins.normal,
  ];

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  void _openWallpaperPreview(WallpaperItem item) {
    AudioService.playKeySound();
    _showPreviewModal(
      title: item.title,
      text: item.sampleText,
      skin: item.skin,
      isIdleZero: item.sampleText == '0',
    );
  }

  void _showPreviewModal({
    required String title,
    required String text,
    required SkinDefinition skin,
    bool isIdleZero = false,
  }) {
    final GlobalKey repaintKey = GlobalKey();

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) {
        bool applying = false;

        return StatefulBuilder(
          builder: (modalContext, setModalState) {
            return Container(
              height: MediaQuery.of(context).size.height * 0.90,
              decoration: const BoxDecoration(
                color: Color(0xFF141519),
                borderRadius: BorderRadius.vertical(top: Radius.circular(28.0)),
              ),
              child: Column(
                children: [
                  const SizedBox(height: 12.0),
                  Container(
                    width: 40.0,
                    height: 4.0,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.3),
                      borderRadius: BorderRadius.circular(2.0),
                    ),
                  ),
                  const SizedBox(height: 14.0),
                  Text(
                    title,
                    style: const TextStyle(color: Colors.white, fontSize: 18.0, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 14.0),

                  // 3D Wallpaper Canvas (captured by RepaintBoundary)
                  Expanded(
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 20.0),
                      clipBehavior: Clip.antiAlias,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(28.0),
                        border: Border.all(color: Colors.white.withOpacity(0.12)),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.6),
                            blurRadius: 20.0,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: RepaintBoundary(
                        key: repaintKey,
                        child: Container(
                          color: skin.backgroundColor,
                          alignment: Alignment.center,
                          padding: const EdgeInsets.all(24.0),
                          child: ExtrudedText(
                            text: text,
                            fontSize: text.length > 5 ? 58.0 : (text.length > 2 ? 80.0 : 120.0),
                            skin: skin,
                            isIdleZero: isIdleZero,
                          ),
                        ),
                      ),
                    ),
                  ),

                  // Action Buttons
                  Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: ElevatedButton(
                      onPressed: applying
                          ? null
                          : () async {
                              AudioService.playKeySound();
                              _promptWallpaperDestination(ctx, repaintKey, setModalState, (isApplying) {
                                setModalState(() => applying = isApplying);
                              });
                            },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFD4950A),
                        foregroundColor: const Color(0xFF18140C),
                        minimumSize: const Size.fromHeight(52),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.0)),
                        textStyle: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16.0),
                      ),
                      child: Text(applying ? 'Applying Wallpaper...' : 'Set as Android Wallpaper'),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _promptWallpaperDestination(
    BuildContext bottomSheetContext,
    GlobalKey repaintKey,
    StateSetter setModalState,
    void Function(bool) updateApplying,
  ) {
    showDialog(
      context: context,
      builder: (dialogCtx) {
        return AlertDialog(
          backgroundColor: const Color(0xFF1C1D24),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.0)),
          title: const Text('Apply Wallpaper', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
          content: const Text(
            'Where would you like to apply this 3D Kalculator wallpaper?',
            style: TextStyle(color: Color(0xFFC7CBD1)),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogCtx);
                _executeSetWallpaper(bottomSheetContext, repaintKey, 1, updateApplying);
              },
              child: const Text('Home Screen', style: TextStyle(color: Color(0xFFD4950A), fontWeight: FontWeight.w700)),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(dialogCtx);
                _executeSetWallpaper(bottomSheetContext, repaintKey, 2, updateApplying);
              },
              child: const Text('Lock Screen', style: TextStyle(color: Color(0xFFD4950A), fontWeight: FontWeight.w700)),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(dialogCtx);
                _executeSetWallpaper(bottomSheetContext, repaintKey, 3, updateApplying);
              },
              child: const Text('Both Screens', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800)),
            ),
          ],
        );
      },
    );
  }

  Future<void> _executeSetWallpaper(
    BuildContext bottomSheetContext,
    GlobalKey repaintKey,
    int destination,
    void Function(bool) updateApplying,
  ) async {
    updateApplying(true);
    try {
      // 1. Brief pause to allow any dialog transitions to settle and layout to finish
      await Future.delayed(const Duration(milliseconds: 120));

      final boundary = repaintKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
      if (boundary == null) {
        throw Exception('Could not locate render boundary');
      }

      final ui.Image image = await boundary.toImage(pixelRatio: 2.0);
      final ByteData? byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      if (byteData == null) {
        throw Exception('Failed to convert image to bytes');
      }

      final Uint8List pngBytes = byteData.buffer.asUint8List();

      // 2. Call Native Android WallpaperManager
      final success = await PlatformBridgeService.setWallpaper(
        pngBytes: pngBytes,
        destination: destination,
      );

      if (mounted) {
        updateApplying(false);
        if (bottomSheetContext.mounted) {
          Navigator.pop(bottomSheetContext);
        }

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: success ? const Color(0xFF166534) : const Color(0xFF991B1B),
            content: Text(
              success
                  ? 'Wallpaper successfully applied to your Android device!'
                  : 'Unable to set wallpaper automatically. Permission or device limitation.',
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        updateApplying(false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: const Color(0xFF991B1B),
            content: Text('Error setting wallpaper: $e', style: const TextStyle(color: Colors.white)),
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
          '3D Wallpapers',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w700,
            fontSize: 18.0,
          ),
        ),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 12.0),
        children: [
          // CUSTOM WALLPAPER CREATOR CARD
          Container(
            padding: const EdgeInsets.all(18.0),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF1E212B), Color(0xFF151720)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(24.0),
              border: Border.all(color: const Color(0xFFD4950A).withOpacity(0.35), width: 1.5),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.4),
                  blurRadius: 14.0,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.auto_awesome_rounded, color: Color(0xFFD4950A), size: 20.0),
                    SizedBox(width: 8.0),
                    Text(
                      'CREATE CUSTOM 3D WALLPAPER',
                      style: TextStyle(
                        color: Color(0xFFD4950A),
                        fontWeight: FontWeight.w800,
                        fontSize: 12.0,
                        letterSpacing: 1.5,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12.0),
                const Text(
                  'Enter your own number, date or digits:',
                  style: TextStyle(color: Color(0xFFE2E8F0), fontSize: 13.5, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 10.0),
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14.0),
                        decoration: BoxDecoration(
                          color: const Color(0xFF0F1014),
                          borderRadius: BorderRadius.circular(14.0),
                          border: Border.all(color: Colors.white.withOpacity(0.12)),
                        ),
                        child: TextField(
                          controller: _textController,
                          style: const TextStyle(color: Colors.white, fontSize: 18.0, fontWeight: FontWeight.w700),
                          decoration: const InputDecoration(
                            hintText: 'e.g. 88, 19.8, 2026',
                            hintStyle: TextStyle(color: Color(0xFF6B7280)),
                            border: InputBorder.none,
                          ),
                          onChanged: (val) {
                            setState(() {
                              _customText = val.trim().isEmpty ? '0' : val.trim();
                            });
                          },
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14.0),
                const Text(
                  'Choose Skin Style:',
                  style: TextStyle(color: Color(0xFF94A3B8), fontSize: 12.0, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8.0),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: availableSkins.map((skin) {
                      final isSelected = skin.id == _customSkin.id;
                      return GestureDetector(
                        onTap: () {
                          AudioService.playKeySound();
                          setState(() => _customSkin = skin);
                        },
                        child: Container(
                          margin: const EdgeInsets.only(right: 8.0),
                          padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 6.0),
                          decoration: BoxDecoration(
                            color: skin.backgroundColor,
                            borderRadius: BorderRadius.circular(12.0),
                            border: Border.all(
                              color: isSelected ? Colors.white : Colors.transparent,
                              width: 2.0,
                            ),
                          ),
                          child: Text(
                            skin.name,
                            style: TextStyle(
                              color: skin.id == AppSkinId.opal ? Colors.black : Colors.white,
                              fontSize: 12.0,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 16.0),

                // Live Preview & Create Button
                Container(
                  width: double.infinity,
                  height: 110.0,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: _customSkin.backgroundColor,
                    borderRadius: BorderRadius.circular(16.0),
                  ),
                  child: ExtrudedText(
                    text: _customText,
                    fontSize: _customText.length > 5 ? 40.0 : (_customText.length > 2 ? 55.0 : 75.0),
                    skin: _customSkin,
                  ),
                ),
                const SizedBox(height: 14.0),
                ElevatedButton(
                  onPressed: () {
                    AudioService.playKeySound();
                    _showPreviewModal(
                      title: 'Custom "$_customText" (${_customSkin.name})',
                      text: _customText,
                      skin: _customSkin,
                      isIdleZero: _customText == '0',
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFD4950A),
                    foregroundColor: const Color(0xFF18140C),
                    minimumSize: const Size.fromHeight(46),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14.0)),
                    textStyle: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14.0),
                  ),
                  child: const Text('Preview & Set Wallpaper'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 28.0),

          // PRESETS HEADER
          const Text(
            'Preset 3D Wallpapers',
            style: TextStyle(color: Colors.white, fontSize: 16.0, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 12.0),

          // PRESETS GRID
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 14.0,
              mainAxisSpacing: 14.0,
              childAspectRatio: 0.68,
            ),
            itemCount: presetWallpapers.length,
            itemBuilder: (context, index) {
              final item = presetWallpapers[index];
              final isZero = item.sampleText == '0';
              return GestureDetector(
                onTap: () => _openWallpaperPreview(item),
                child: Container(
                  decoration: BoxDecoration(
                    color: item.skin.backgroundColor,
                    borderRadius: BorderRadius.circular(20.0),
                    border: Border.all(color: Colors.white.withOpacity(0.1)),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.35),
                        blurRadius: 10.0,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Stack(
                    children: [
                      Center(
                        child: ExtrudedText(
                          text: item.sampleText,
                          fontSize: item.sampleText.length > 5 ? 36.0 : (item.sampleText.length > 2 ? 50.0 : 70.0),
                          skin: item.skin,
                          isIdleZero: isZero,
                        ),
                      ),
                      Positioned(
                        bottom: 0,
                        left: 0,
                        right: 0,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 10.0),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.bottomCenter,
                              end: Alignment.topCenter,
                              colors: [
                                Colors.black.withOpacity(0.85),
                                Colors.transparent,
                              ],
                            ),
                            borderRadius: const BorderRadius.vertical(bottom: Radius.circular(20.0)),
                          ),
                          child: Text(
                            item.title,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12.0,
                              fontWeight: FontWeight.w600,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 24.0),
        ],
      ),
    );
  }
}
