import 'package:flutter/material.dart';

class QuickGuideScreen extends StatelessWidget {
  const QuickGuideScreen({super.key});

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
          'Quick Guide',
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
          _buildGuideSection(
            icon: Icons.layers_outlined,
            title: '3D Extruded Numerals',
            content:
                'Kalculator 3D uses a multi-layered isometric extrusion engine with progressive shading and directional cast shadows. The numerals automatically resize to fill the display canvas gracefully as digits increase.',
          ),
          _buildGuideSection(
            icon: Icons.swap_vert_rounded,
            title: 'Vertical Rolling Flip Animation',
            content:
                'When numbers change, individual modified digits roll vertically into position while unchanged numbers stay completely stable. If you prefer instant transitions, you can enable "Reduced Motion" in Settings.',
          ),
          _buildGuideSection(
            icon: Icons.calculate_outlined,
            title: 'Calculator Operations',
            content:
                '• C: Clears the display and resets current equation.\n• ⌫: Deletes the last entered digit.\n• +/−: Inverts positive/negative signs.\n• %: Computes instant percentages.\n• =: Repeatedly pressing equals repeats the last operation.\n• Chained calculations: Type continuous operations naturally.',
          ),
          _buildGuideSection(
            icon: Icons.palette_outlined,
            title: 'Themes & Skins',
            content:
                'Switch between Graphite (charcoal & silver) and Andy (vivid orange & obsidian), or explore premium 3D materials like Karat 24K Gold, Cedar Emerald, Normal Map, Wireframe, and Opal.',
          ),
          _buildGuideSection(
            icon: Icons.volume_up_outlined,
            title: 'Haptics & Acoustic Feedback',
            content:
                'Every touch delivers tactile haptic pulses and subtle acoustic clicks designed to feel like high-end mechanical instruments.',
          ),
        ],
      ),
    );
  }

  Widget _buildGuideSection({
    required IconData icon,
    required String title,
    required String content,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16.0),
      padding: const EdgeInsets.all(18.0),
      decoration: BoxDecoration(
        color: const Color(0xFF17181D),
        borderRadius: BorderRadius.circular(20.0),
        border: Border.all(color: Colors.white.withOpacity(0.06)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8.0),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(10.0),
                ),
                child: Icon(icon, color: Colors.white, size: 20.0),
              ),
              const SizedBox(width: 12.0),
              Text(
                title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16.0,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12.0),
          Text(
            content,
            style: const TextStyle(
              color: Color(0xFF9E9EA6),
              fontSize: 13.5,
              height: 1.45,
            ),
          ),
        ],
      ),
    );
  }
}
