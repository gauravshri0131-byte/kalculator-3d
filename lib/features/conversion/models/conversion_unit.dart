/// Represents an individual unit of measurement within a category
class ConversionUnit {
  final String id;
  final String name;
  final String symbol;
  final String categoryId;
  /// Multiplier to convert 1 unit of this to base unit (for linear conversions)
  final double toBaseFactor;

  const ConversionUnit({
    required this.id,
    required this.name,
    required this.symbol,
    required this.categoryId,
    this.toBaseFactor = 1.0,
  });

  @override
  String toString() => '$name ($symbol)';
}

/// Search result item when searching across all units
class UnitSearchResult {
  final ConversionUnit unit;
  final String categoryId;
  final String categoryName;

  const UnitSearchResult({
    required this.unit,
    required this.categoryId,
    required this.categoryName,
  });
}
