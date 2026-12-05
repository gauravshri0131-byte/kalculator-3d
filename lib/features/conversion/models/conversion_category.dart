import 'package:flutter/material.dart';
import 'conversion_unit.dart';

class ConversionCategory {
  final String id;
  final String name;
  final IconData icon;
  final List<ConversionUnit> units;
  final String defaultFromId;
  final String defaultToId;

  const ConversionCategory({
    required this.id,
    required this.name,
    required this.icon,
    required this.units,
    required this.defaultFromId,
    required this.defaultToId,
  });

  ConversionUnit get defaultFromUnit =>
      units.firstWhere((u) => u.id == defaultFromId, orElse: () => units.first);

  ConversionUnit get defaultToUnit =>
      units.firstWhere((u) => u.id == defaultToId, orElse: () => units.length > 1 ? units[1] : units.first);
}
