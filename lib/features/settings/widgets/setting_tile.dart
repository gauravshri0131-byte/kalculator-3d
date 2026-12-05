import 'package:flutter/material.dart';

class SettingTile extends StatelessWidget {
  final Widget leadingIcon;
  final String title;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool showDivider;

  const SettingTile({
    super.key,
    required this.leadingIcon,
    required this.title,
    this.trailing,
    this.onTap,
    this.showDivider = true,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12.0),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 14.0),
            child: Row(
              children: [
                SizedBox(
                  width: 28.0,
                  height: 28.0,
                  child: Center(child: leadingIcon),
                ),
                const SizedBox(width: 14.0),
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontSize: 15.0,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFFEEEEEE),
                    ),
                  ),
                ),
                if (trailing != null)
                  trailing!
                else
                  const Icon(
                    Icons.arrow_forward_ios_rounded,
                    size: 13.0,
                    color: Color(0xFF6B6E77),
                  ),
              ],
            ),
          ),
        ),
        if (showDivider)
          Padding(
            padding: const EdgeInsets.only(left: 58.0, right: 16.0),
            child: Divider(
              height: 1.0,
              thickness: 0.6,
              color: Colors.white.withOpacity(0.06),
            ),
          ),
      ],
    );
  }
}
