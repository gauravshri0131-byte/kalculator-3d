class NumberFormatter {
  /// Formats a raw number string or double into grouped format.
  /// Supports Indian format when length > 5 or standard format.
  static String format(String raw) {
    if (raw.isEmpty) return '0';
    if (raw == 'Error' || raw == 'Cannot divide by 0') return raw;

    final isNegative = raw.startsWith('-');
    var clean = isNegative ? raw.substring(1) : raw;

    // Check if there is an exponential notation (e.g. 1.2e+15)
    if (clean.contains('e') || clean.contains('E')) {
      return raw;
    }

    // Split integer and decimal parts
    final parts = clean.split('.');
    final integerPart = parts[0];
    final hasDecimal = parts.length > 1;
    final decimalPart = hasDecimal ? parts[1] : '';

    final formattedInteger = formatIntegerWithCommas(integerPart);

    final buffer = StringBuffer();
    if (isNegative) buffer.write('-');
    buffer.write(formattedInteger);
    if (hasDecimal) {
      buffer.write('.');
      buffer.write(decimalPart);
    } else if (raw.endsWith('.')) {
      buffer.write('.');
    }

    return buffer.toString();
  }

  /// Groups digits with commas.
  /// If digits > 5 and follows Indian numbering (seen in reference screenshot page 6: 9,87,56,42,312),
  /// or international (8,888 on page 7).
  static String formatIntegerWithCommas(String intStr) {
    if (intStr.length <= 3) return intStr;

    // Last 3 digits
    final last3 = intStr.substring(intStr.length - 3);
    var remaining = intStr.substring(0, intStr.length - 3);

    // If remaining is long (e.g. > 2 digits), Indian grouping formats by 2s:
    // e.g. 9875642312 -> 9,87,56,42,312
    final chunks = <String>[];
    while (remaining.length > 2) {
      chunks.insert(0, remaining.substring(remaining.length - 2));
      remaining = remaining.substring(0, remaining.length - 2);
    }
    if (remaining.isNotEmpty) {
      chunks.insert(0, remaining);
    }
    chunks.add(last3);

    return chunks.join(',');
  }

  /// Standard double to clean string without IEEE 754 precision artifacts.
  /// e.g. 0.1 + 0.2 -> 0.3
  static String cleanDouble(double value) {
    if (value.isInfinite || value.isNaN) return 'Error';
    
    // Round to 10 decimal places to eliminate floating point artifacts
    final fixed = value.toStringAsFixed(10);
    var trimmed = fixed;
    if (trimmed.contains('.')) {
      while (trimmed.endsWith('0')) {
        trimmed = trimmed.substring(0, trimmed.length - 1);
      }
      if (trimmed.endsWith('.')) {
        trimmed = trimmed.substring(0, trimmed.length - 1);
      }
    }
    if (trimmed == '-0') trimmed = '0';
    return trimmed;
  }
}
