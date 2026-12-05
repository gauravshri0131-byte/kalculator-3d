import 'package:flutter/material.dart';
import '../../core/services/audio_service.dart';

class SupportScreen extends StatelessWidget {
  const SupportScreen({super.key});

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
          'Support & FAQ',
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
                Icon(Icons.help_outline_rounded, color: Color(0xFF38BDF8), size: 20.0),
                SizedBox(width: 12.0),
                Expanded(
                  child: Text(
                    'Have questions or need assistance? Browse common topics below or get in touch with our team.',
                    style: TextStyle(color: Color(0xFFC7CBD1), fontSize: 12.5, height: 1.4),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20.0),

          _buildFaqItem(
            question: 'Does Kalculator 3D work completely offline?',
            answer:
                'Yes. All arithmetic calculations, formatting, 3D typography rendering, and skin engines run 100% locally on your device without any external network dependencies.',
          ),
          _buildFaqItem(
            question: 'How do I switch skins?',
            answer:
                'Tap the settings toggle icon at the top-right of the calculator screen, and select any skin from the horizontal SKINS carousel, or visit the full Skin Gallery.',
          ),
          _buildFaqItem(
            question: 'Can I disable the digit rolling animation?',
            answer:
                'Yes. In the Settings overlay, enable "Reduced Motion" to switch to instantaneous numeral updates.',
          ),
          _buildFaqItem(
            question: 'How does repeated equals work?',
            answer:
                'If you calculate an operation like 5 + 2 = 7, tapping "=" again will repeat +2 to yield 9, and again to yield 11.',
          ),

          const SizedBox(height: 20.0),
          ElevatedButton.icon(
            onPressed: () {
              AudioService.playKeySound();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  backgroundColor: Color(0xFF22242A),
                  content: Text(
                    'Support contact: team@numera.app. Copied to clipboard!',
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              );
            },
            icon: const Icon(Icons.mail_outline_rounded, size: 18.0),
            label: const Text('Contact Support (team@numera.app)'),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF24262E),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14.0),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14.0)),
              elevation: 0,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFaqItem({required String question, required String answer}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12.0),
      decoration: BoxDecoration(
        color: const Color(0xFF17181D),
        borderRadius: BorderRadius.circular(16.0),
        border: Border.all(color: Colors.white.withOpacity(0.06)),
      ),
      child: Theme(
        data: ThemeData.dark().copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          iconColor: Colors.white,
          collapsedIconColor: const Color(0xFF8E8E93),
          title: Text(
            question,
            style: const TextStyle(color: Colors.white, fontSize: 14.5, fontWeight: FontWeight.w600),
          ),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16.0, 0.0, 16.0, 16.0),
              child: Text(
                answer,
                style: const TextStyle(color: Color(0xFF9E9EA6), fontSize: 13.0, height: 1.4),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
