import 'package:flutter/material.dart';

class ShopScreen extends StatelessWidget {
  final bool isDiscountFocus;

  const ShopScreen({super.key, this.isDiscountFocus = false});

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
        title: Text(
          isDiscountFocus ? 'Member Discounts' : 'Numera Shop',
          style: const TextStyle(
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
            padding: const EdgeInsets.all(16.0),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF2E1065), Color(0xFF4C1D95)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20.0),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10.0),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.12),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.percent_rounded, color: Color(0xFFC084FC), size: 24.0),
                ),
                const SizedBox(width: 14.0),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Member Perk: 40% OFF',
                        style: TextStyle(color: Colors.white, fontSize: 16.0, fontWeight: FontWeight.w700),
                      ),
                      SizedBox(height: 2.0),
                      Text(
                        'Use code KALCULATOR3D on physical merchandise & prints.',
                        style: TextStyle(color: Color(0xFFD8B4FE), fontSize: 12.5),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20.0),

          // Honest Notice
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
                Icon(Icons.storefront_outlined, color: Color(0xFFFBBF24), size: 20.0),
                SizedBox(width: 12.0),
                Expanded(
                  child: Text(
                    'Honest Integration: The web store checkout requires merchant Shopify/Stripe API endpoints. Below are preview catalog items and discounts.',
                    style: TextStyle(color: Color(0xFFC7CBD1), fontSize: 12.5, height: 1.4),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24.0),

          // Products
          _buildProductCard(
            title: 'PLAY WITH NUMBERS Studio Poster',
            price: '\$24.00 (with discount \$14.40)',
            description: 'Museum-quality archival matte print of the 3D typography intro composition.',
            icon: Icons.image_outlined,
            context: context,
          ),
          const SizedBox(height: 14.0),
          _buildProductCard(
            title: 'Graphite Edition Keycap',
            price: '\$18.00 (with discount \$10.80)',
            description: 'Custom molded mechanical keyboard novelty keycap with Numera 3D numeral.',
            icon: Icons.keyboard_outlined,
            context: context,
          ),
          const SizedBox(height: 14.0),
          _buildProductCard(
            title: 'Andy Orange Desk Mat',
            price: '\$29.00 (with discount \$17.40)',
            description: 'Stitched-edge water-resistant desk mat featuring the saturated Andy visual scheme.',
            icon: Icons.layers_outlined,
            context: context,
          ),
        ],
      ),
    );
  }

  Widget _buildProductCard({
    required String title,
    required String price,
    required String description,
    required IconData icon,
    required BuildContext context,
  }) {
    return Container(
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: const Color(0xFF18191E),
        borderRadius: BorderRadius.circular(20.0),
        border: Border.all(color: Colors.white.withOpacity(0.06)),
      ),
      child: Row(
        children: [
          Container(
            width: 52.0,
            height: 52.0,
            decoration: BoxDecoration(
              color: const Color(0xFF24262E),
              borderRadius: BorderRadius.circular(16.0),
            ),
            child: Icon(icon, color: Colors.white, size: 26.0),
          ),
          const SizedBox(width: 14.0),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(color: Colors.white, fontSize: 14.5, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 3.0),
                Text(
                  price,
                  style: const TextStyle(color: Color(0xFF34D399), fontSize: 13.0, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 4.0),
                Text(
                  description,
                  style: const TextStyle(color: Color(0xFF8E8E96), fontSize: 12.0, height: 1.3),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
