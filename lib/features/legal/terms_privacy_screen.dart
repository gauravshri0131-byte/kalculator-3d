import 'package:flutter/material.dart';

class TermsPrivacyScreen extends StatelessWidget {
  const TermsPrivacyScreen({super.key});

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
          'Terms & Privacy',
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
        children: const [
          Text(
            'Privacy Policy',
            style: TextStyle(color: Colors.white, fontSize: 18.0, fontWeight: FontWeight.w700),
          ),
          SizedBox(height: 10.0),
          Text(
            'Kalculator 3D operates with strict privacy-first principles. We do not collect, transmit, store, or sell any personal data, mathematical inputs, calculations, or device identifiers.\n\nAll arithmetic processing, user preferences, and theme selections remain entirely on your local device.',
            style: TextStyle(color: Color(0xFF9E9EA6), fontSize: 13.5, height: 1.5),
          ),
          SizedBox(height: 24.0),
          Text(
            'Terms of Service',
            style: TextStyle(color: Colors.white, fontSize: 18.0, fontWeight: FontWeight.w700),
          ),
          SizedBox(height: 10.0),
          Text(
            '1. License: Kalculator 3D grants you a personal, revocable, non-exclusive license to use the application.\n2. Accurate Calculations: While Kalculator 3D is engineered for high arithmetic fidelity, results are provided "as-is" without warranty for critical financial or life-critical applications.\n3. Intellectual Property: The visual design, 3D numeral shaders, isometric cube renderings, and typography layout are protected intellectual property.',
            style: TextStyle(color: Color(0xFF9E9EA6), fontSize: 13.5, height: 1.5),
          ),
          SizedBox(height: 28.0),
          Text(
            'Version 1.0.0 (Build 2026.10)\nCrafted with Flutter & Dart',
            style: TextStyle(color: Color(0xFF55555C), fontSize: 12.0, height: 1.4),
          ),
        ],
      ),
    );
  }
}
