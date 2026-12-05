import 'package:flutter/material.dart';
import 'package:numera/core/theme/app_skin.dart';

/// Top Secondary Display Readout
/// Aligned vertically with the top-right settings icon
/// Using the same condensed font (font-size: 28px, color: rgba(26, 17, 5, 0.55))
class ExpressionDisplay extends StatelessWidget {
  final String expression;
  final SkinDefinition skin;

  const ExpressionDisplay({
    super.key,
    required this.expression,
    required this.skin,
  });

  TextStyle _getBaseStyle() {
    final baseColor = skin.expressionColor;
    return TextStyle(
      fontFamily: 'BebasNeue',
      fontSize: 28.0,
      color: baseColor,
      fontWeight: FontWeight.w400,
      letterSpacing: 1.5,
      fontFamilyFallback: const ['BarlowCondensed', 'SixCaps', 'sans-serif-condensed'],
    );
  }

  List<TextSpan> _buildTokenSpans(TextStyle baseStyle) {
    final spans = <TextSpan>[];
    final regex = RegExp(r'(\d[\d,.]*|\+|\−|-|×|\*|÷|/|%|=|\(|\))');
    final matches = regex.allMatches(expression);

    if (matches.isEmpty) {
      return [
        TextSpan(
          text: expression,
          style: baseStyle,
        ),
      ];
    }

    for (final match in matches) {
      final token = match.group(0)!;
      final isEquals = token == '=';

      Color tokenColor;
      if (isEquals) {
        tokenColor = skin.equationEqualsColor;
      } else {
        tokenColor = skin.expressionColor;
      }

      spans.add(
        TextSpan(
          text: token,
          style: baseStyle.copyWith(color: tokenColor),
        ),
      );
    }

    return spans;
  }

  @override
  Widget build(BuildContext context) {
    if (expression.isEmpty) {
      return const SizedBox(height: 32.0);
    }

    final baseStyle = _getBaseStyle();

    return Container(
      height: 36.0,
      alignment: Alignment.center,
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Transform(
        alignment: Alignment.center,
        transform: Matrix4.diagonal3Values(1.0, 1.35, 1.0),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          reverse: true,
          physics: const BouncingScrollPhysics(),
          child: RichText(
            text: TextSpan(children: _buildTokenSpans(baseStyle)),
            maxLines: 1,
            softWrap: false,
          ),
        ),
      ),
    );
  }
}
