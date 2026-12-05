import 'package:flutter/material.dart';
import '../models/conversion_unit.dart';
import '../models/conversion_category.dart';
import 'exchange_rate_service.dart';

class UnitConverter {
  static const List<ConversionCategory> categories = [
    // 1. Exchange Rate (Currency)
    ConversionCategory(
      id: 'currency',
      name: 'Exchange Rate',
      icon: Icons.currency_exchange_rounded,
      defaultFromId: 'INR',
      defaultToId: 'USD',
      units: [
        ConversionUnit(id: 'INR', name: 'Indian Rupee', symbol: '₹', categoryId: 'currency'),
        ConversionUnit(id: 'USD', name: 'US Dollar', symbol: '\$', categoryId: 'currency'),
        ConversionUnit(id: 'EUR', name: 'Euro', symbol: '€', categoryId: 'currency'),
        ConversionUnit(id: 'GBP', name: 'British Pound', symbol: '£', categoryId: 'currency'),
        ConversionUnit(id: 'JPY', name: 'Japanese Yen', symbol: '¥', categoryId: 'currency'),
        ConversionUnit(id: 'AUD', name: 'Australian Dollar', symbol: 'A\$', categoryId: 'currency'),
        ConversionUnit(id: 'CAD', name: 'Canadian Dollar', symbol: 'C\$', categoryId: 'currency'),
        ConversionUnit(id: 'CNY', name: 'Chinese Yuan', symbol: '¥', categoryId: 'currency'),
        ConversionUnit(id: 'AED', name: 'UAE Dirham', symbol: 'AED', categoryId: 'currency'),
        ConversionUnit(id: 'SAR', name: 'Saudi Riyal', symbol: 'SAR', categoryId: 'currency'),
        ConversionUnit(id: 'CHF', name: 'Swiss Franc', symbol: 'CHF', categoryId: 'currency'),
        ConversionUnit(id: 'NZD', name: 'New Zealand Dollar', symbol: 'NZ\$', categoryId: 'currency'),
        ConversionUnit(id: 'SGD', name: 'Singapore Dollar', symbol: 'S\$', categoryId: 'currency'),
        ConversionUnit(id: 'HKD', name: 'Hong Kong Dollar', symbol: 'HK\$', categoryId: 'currency'),
        ConversionUnit(id: 'KRW', name: 'South Korean Won', symbol: '₩', categoryId: 'currency'),
        ConversionUnit(id: 'BRL', name: 'Brazilian Real', symbol: 'R\$', categoryId: 'currency'),
        ConversionUnit(id: 'ZAR', name: 'South African Rand', symbol: 'R', categoryId: 'currency'),
      ],
    ),

    // 2. Length
    ConversionCategory(
      id: 'length',
      name: 'Length',
      icon: Icons.straighten_rounded,
      defaultFromId: 'km',
      defaultToId: 'mi',
      units: [
        ConversionUnit(id: 'mm', name: 'Millimetre', symbol: 'mm', categoryId: 'length', toBaseFactor: 0.001),
        ConversionUnit(id: 'cm', name: 'Centimetre', symbol: 'cm', categoryId: 'length', toBaseFactor: 0.01),
        ConversionUnit(id: 'm', name: 'Metre', symbol: 'm', categoryId: 'length', toBaseFactor: 1.0),
        ConversionUnit(id: 'km', name: 'Kilometre', symbol: 'km', categoryId: 'length', toBaseFactor: 1000.0),
        ConversionUnit(id: 'in', name: 'Inch', symbol: 'in', categoryId: 'length', toBaseFactor: 0.0254),
        ConversionUnit(id: 'ft', name: 'Foot', symbol: 'ft', categoryId: 'length', toBaseFactor: 0.3048),
        ConversionUnit(id: 'yd', name: 'Yard', symbol: 'yd', categoryId: 'length', toBaseFactor: 0.9144),
        ConversionUnit(id: 'mi', name: 'Mile', symbol: 'mi', categoryId: 'length', toBaseFactor: 1609.344),
        ConversionUnit(id: 'nmi', name: 'Nautical mile', symbol: 'nmi', categoryId: 'length', toBaseFactor: 1852.0),
        ConversionUnit(id: 'um', name: 'Micrometre', symbol: 'µm', categoryId: 'length', toBaseFactor: 1e-6),
        ConversionUnit(id: 'nm', name: 'Nanometre', symbol: 'nm', categoryId: 'length', toBaseFactor: 1e-9),
        ConversionUnit(id: 'ly', name: 'Light-year', symbol: 'ly', categoryId: 'length', toBaseFactor: 9.4607304725808e15),
      ],
    ),

    // 3. Weight / Mass
    ConversionCategory(
      id: 'weight',
      name: 'Weight / Mass',
      icon: Icons.scale_rounded,
      defaultFromId: 'kg',
      defaultToId: 'lb',
      units: [
        ConversionUnit(id: 'mg', name: 'Milligram', symbol: 'mg', categoryId: 'weight', toBaseFactor: 1e-6),
        ConversionUnit(id: 'g', name: 'Gram', symbol: 'g', categoryId: 'weight', toBaseFactor: 0.001),
        ConversionUnit(id: 'kg', name: 'Kilogram', symbol: 'kg', categoryId: 'weight', toBaseFactor: 1.0),
        ConversionUnit(id: 't', name: 'Metric tonne', symbol: 't', categoryId: 'weight', toBaseFactor: 1000.0),
        ConversionUnit(id: 'oz', name: 'Ounce', symbol: 'oz', categoryId: 'weight', toBaseFactor: 0.028349523125),
        ConversionUnit(id: 'lb', name: 'Pound', symbol: 'lb', categoryId: 'weight', toBaseFactor: 0.45359237),
        ConversionUnit(id: 'st', name: 'Stone', symbol: 'st', categoryId: 'weight', toBaseFactor: 6.35029318),
        ConversionUnit(id: 'uston', name: 'US ton', symbol: 'ton', categoryId: 'weight', toBaseFactor: 907.18474),
      ],
    ),

    // 4. Area
    ConversionCategory(
      id: 'area',
      name: 'Area',
      icon: Icons.crop_square_rounded,
      defaultFromId: 'sqm',
      defaultToId: 'sqft',
      units: [
        ConversionUnit(id: 'sqmm', name: 'Square millimetre', symbol: 'mm²', categoryId: 'area', toBaseFactor: 1e-6),
        ConversionUnit(id: 'sqcm', name: 'Square centimetre', symbol: 'cm²', categoryId: 'area', toBaseFactor: 0.0001),
        ConversionUnit(id: 'sqm', name: 'Square metre', symbol: 'm²', categoryId: 'area', toBaseFactor: 1.0),
        ConversionUnit(id: 'sqkm', name: 'Square kilometre', symbol: 'km²', categoryId: 'area', toBaseFactor: 1e6),
        ConversionUnit(id: 'ha', name: 'Hectare', symbol: 'ha', categoryId: 'area', toBaseFactor: 10000.0),
        ConversionUnit(id: 'ac', name: 'Acre', symbol: 'ac', categoryId: 'area', toBaseFactor: 4046.8564224),
        ConversionUnit(id: 'sqin', name: 'Square inch', symbol: 'in²', categoryId: 'area', toBaseFactor: 0.00064516),
        ConversionUnit(id: 'sqft', name: 'Square foot', symbol: 'ft²', categoryId: 'area', toBaseFactor: 0.09290304),
        ConversionUnit(id: 'sqyd', name: 'Square yard', symbol: 'yd²', categoryId: 'area', toBaseFactor: 0.83612736),
        ConversionUnit(id: 'sqmi', name: 'Square mile', symbol: 'mi²', categoryId: 'area', toBaseFactor: 2589988.110336),
      ],
    ),

    // 5. Volume
    ConversionCategory(
      id: 'volume',
      name: 'Volume',
      icon: Icons.water_drop_rounded,
      defaultFromId: 'L',
      defaultToId: 'mL',
      units: [
        ConversionUnit(id: 'mL', name: 'Millilitre', symbol: 'mL', categoryId: 'volume', toBaseFactor: 0.001),
        ConversionUnit(id: 'L', name: 'Litre', symbol: 'L', categoryId: 'volume', toBaseFactor: 1.0),
        ConversionUnit(id: 'cm3', name: 'Cubic centimetre', symbol: 'cm³', categoryId: 'volume', toBaseFactor: 0.001),
        ConversionUnit(id: 'm3', name: 'Cubic metre', symbol: 'm³', categoryId: 'volume', toBaseFactor: 1000.0),
        ConversionUnit(id: 'tsp', name: 'Teaspoon', symbol: 'tsp', categoryId: 'volume', toBaseFactor: 0.00492892),
        ConversionUnit(id: 'tbsp', name: 'Tablespoon', symbol: 'tbsp', categoryId: 'volume', toBaseFactor: 0.0147868),
        ConversionUnit(id: 'floz', name: 'US fluid ounce', symbol: 'fl oz', categoryId: 'volume', toBaseFactor: 0.0295735),
        ConversionUnit(id: 'gal_us', name: 'US gallon', symbol: 'gal (US)', categoryId: 'volume', toBaseFactor: 3.785411784),
        ConversionUnit(id: 'gal_uk', name: 'Imperial gallon', symbol: 'gal (UK)', categoryId: 'volume', toBaseFactor: 4.54609),
        ConversionUnit(id: 'cup', name: 'Cup', symbol: 'cup', categoryId: 'volume', toBaseFactor: 0.236588),
        ConversionUnit(id: 'pt', name: 'Pint', symbol: 'pt', categoryId: 'volume', toBaseFactor: 0.473176),
        ConversionUnit(id: 'qt', name: 'Quart', symbol: 'qt', categoryId: 'volume', toBaseFactor: 0.946353),
      ],
    ),

    // 6. Temperature
    ConversionCategory(
      id: 'temperature',
      name: 'Temperature',
      icon: Icons.thermostat_rounded,
      defaultFromId: 'C',
      defaultToId: 'F',
      units: [
        ConversionUnit(id: 'C', name: 'Celsius', symbol: '°C', categoryId: 'temperature'),
        ConversionUnit(id: 'F', name: 'Fahrenheit', symbol: '°F', categoryId: 'temperature'),
        ConversionUnit(id: 'K', name: 'Kelvin', symbol: 'K', categoryId: 'temperature'),
      ],
    ),

    // 7. Speed
    ConversionCategory(
      id: 'speed',
      name: 'Speed',
      icon: Icons.speed_rounded,
      defaultFromId: 'kmh',
      defaultToId: 'mph',
      units: [
        ConversionUnit(id: 'ms', name: 'Metre/second', symbol: 'm/s', categoryId: 'speed', toBaseFactor: 1.0),
        ConversionUnit(id: 'kmh', name: 'Kilometre/hour', symbol: 'km/h', categoryId: 'speed', toBaseFactor: 0.2777777777777778),
        ConversionUnit(id: 'mph', name: 'Mile/hour', symbol: 'mph', categoryId: 'speed', toBaseFactor: 0.44704),
        ConversionUnit(id: 'fts', name: 'Foot/second', symbol: 'ft/s', categoryId: 'speed', toBaseFactor: 0.3048),
        ConversionUnit(id: 'kn', name: 'Knot', symbol: 'kn', categoryId: 'speed', toBaseFactor: 0.5144444444444445),
      ],
    ),

    // 8. Time
    ConversionCategory(
      id: 'time',
      name: 'Time',
      icon: Icons.access_time_rounded,
      defaultFromId: 'h',
      defaultToId: 'min',
      units: [
        ConversionUnit(id: 'ms', name: 'Millisecond', symbol: 'ms', categoryId: 'time', toBaseFactor: 0.001),
        ConversionUnit(id: 's', name: 'Second', symbol: 's', categoryId: 'time', toBaseFactor: 1.0),
        ConversionUnit(id: 'min', name: 'Minute', symbol: 'min', categoryId: 'time', toBaseFactor: 60.0),
        ConversionUnit(id: 'h', name: 'Hour', symbol: 'h', categoryId: 'time', toBaseFactor: 3600.0),
        ConversionUnit(id: 'd', name: 'Day', symbol: 'd', categoryId: 'time', toBaseFactor: 86400.0),
        ConversionUnit(id: 'wk', name: 'Week', symbol: 'wk', categoryId: 'time', toBaseFactor: 604800.0),
        ConversionUnit(id: 'mo', name: 'Month', symbol: 'mo', categoryId: 'time', toBaseFactor: 2629800.0),
        ConversionUnit(id: 'yr', name: 'Year', symbol: 'yr', categoryId: 'time', toBaseFactor: 31557600.0),
      ],
    ),

    // 9. Data Storage
    ConversionCategory(
      id: 'data',
      name: 'Data Storage',
      icon: Icons.storage_rounded,
      defaultFromId: 'GB',
      defaultToId: 'MB',
      units: [
        ConversionUnit(id: 'bit', name: 'Bit', symbol: 'b', categoryId: 'data', toBaseFactor: 0.125),
        ConversionUnit(id: 'byte', name: 'Byte', symbol: 'B', categoryId: 'data', toBaseFactor: 1.0),
        ConversionUnit(id: 'KB', name: 'Kilobyte', symbol: 'KB', categoryId: 'data', toBaseFactor: 1e3),
        ConversionUnit(id: 'MB', name: 'Megabyte', symbol: 'MB', categoryId: 'data', toBaseFactor: 1e6),
        ConversionUnit(id: 'GB', name: 'Gigabyte', symbol: 'GB', categoryId: 'data', toBaseFactor: 1e9),
        ConversionUnit(id: 'TB', name: 'Terabyte', symbol: 'TB', categoryId: 'data', toBaseFactor: 1e12),
        ConversionUnit(id: 'PB', name: 'Petabyte', symbol: 'PB', categoryId: 'data', toBaseFactor: 1e15),
        ConversionUnit(id: 'KiB', name: 'Kibibyte', symbol: 'KiB', categoryId: 'data', toBaseFactor: 1024.0),
        ConversionUnit(id: 'MiB', name: 'Mebibyte', symbol: 'MiB', categoryId: 'data', toBaseFactor: 1048576.0),
        ConversionUnit(id: 'GiB', name: 'Gibibyte', symbol: 'GiB', categoryId: 'data', toBaseFactor: 1073741824.0),
      ],
    ),

    // 10. Pressure
    ConversionCategory(
      id: 'pressure',
      name: 'Pressure',
      icon: Icons.compress_rounded,
      defaultFromId: 'bar',
      defaultToId: 'psi',
      units: [
        ConversionUnit(id: 'Pa', name: 'Pascal', symbol: 'Pa', categoryId: 'pressure', toBaseFactor: 1.0),
        ConversionUnit(id: 'kPa', name: 'Kilopascal', symbol: 'kPa', categoryId: 'pressure', toBaseFactor: 1000.0),
        ConversionUnit(id: 'bar', name: 'Bar', symbol: 'bar', categoryId: 'pressure', toBaseFactor: 100000.0),
        ConversionUnit(id: 'atm', name: 'Atmosphere', symbol: 'atm', categoryId: 'pressure', toBaseFactor: 101325.0),
        ConversionUnit(id: 'psi', name: 'PSI', symbol: 'psi', categoryId: 'pressure', toBaseFactor: 6894.75729),
        ConversionUnit(id: 'mmHg', name: 'mmHg', symbol: 'mmHg', categoryId: 'pressure', toBaseFactor: 133.322387415),
      ],
    ),

    // 11. Energy
    ConversionCategory(
      id: 'energy',
      name: 'Energy',
      icon: Icons.bolt_rounded,
      defaultFromId: 'kcal',
      defaultToId: 'kJ',
      units: [
        ConversionUnit(id: 'J', name: 'Joule', symbol: 'J', categoryId: 'energy', toBaseFactor: 1.0),
        ConversionUnit(id: 'kJ', name: 'Kilojoule', symbol: 'kJ', categoryId: 'energy', toBaseFactor: 1000.0),
        ConversionUnit(id: 'cal', name: 'Calorie', symbol: 'cal', categoryId: 'energy', toBaseFactor: 4.184),
        ConversionUnit(id: 'kcal', name: 'Kilocalorie', symbol: 'kcal', categoryId: 'energy', toBaseFactor: 4184.0),
        ConversionUnit(id: 'Wh', name: 'Watt-hour', symbol: 'Wh', categoryId: 'energy', toBaseFactor: 3600.0),
        ConversionUnit(id: 'kWh', name: 'Kilowatt-hour', symbol: 'kWh', categoryId: 'energy', toBaseFactor: 3.6e6),
        ConversionUnit(id: 'eV', name: 'Electronvolt', symbol: 'eV', categoryId: 'energy', toBaseFactor: 1.602176634e-19),
        ConversionUnit(id: 'BTU', name: 'BTU', symbol: 'BTU', categoryId: 'energy', toBaseFactor: 1055.05585),
      ],
    ),

    // 12. Power
    ConversionCategory(
      id: 'power',
      name: 'Power',
      icon: Icons.offline_bolt_rounded,
      defaultFromId: 'kW',
      defaultToId: 'hp',
      units: [
        ConversionUnit(id: 'W', name: 'Watt', symbol: 'W', categoryId: 'power', toBaseFactor: 1.0),
        ConversionUnit(id: 'kW', name: 'Kilowatt', symbol: 'kW', categoryId: 'power', toBaseFactor: 1000.0),
        ConversionUnit(id: 'MW', name: 'Megawatt', symbol: 'MW', categoryId: 'power', toBaseFactor: 1e6),
        ConversionUnit(id: 'hp', name: 'Horsepower', symbol: 'hp', categoryId: 'power', toBaseFactor: 745.699872),
      ],
    ),

    // 13. Frequency
    ConversionCategory(
      id: 'frequency',
      name: 'Frequency',
      icon: Icons.waves_rounded,
      defaultFromId: 'GHz',
      defaultToId: 'MHz',
      units: [
        ConversionUnit(id: 'Hz', name: 'Hertz', symbol: 'Hz', categoryId: 'frequency', toBaseFactor: 1.0),
        ConversionUnit(id: 'kHz', name: 'Kilohertz', symbol: 'kHz', categoryId: 'frequency', toBaseFactor: 1000.0),
        ConversionUnit(id: 'MHz', name: 'Megahertz', symbol: 'MHz', categoryId: 'frequency', toBaseFactor: 1e6),
        ConversionUnit(id: 'GHz', name: 'Gigahertz', symbol: 'GHz', categoryId: 'frequency', toBaseFactor: 1e9),
      ],
    ),

    // 14. Force
    ConversionCategory(
      id: 'force',
      name: 'Force',
      icon: Icons.fitness_center_rounded,
      defaultFromId: 'N',
      defaultToId: 'lbf',
      units: [
        ConversionUnit(id: 'N', name: 'Newton', symbol: 'N', categoryId: 'force', toBaseFactor: 1.0),
        ConversionUnit(id: 'kN', name: 'Kilonewton', symbol: 'kN', categoryId: 'force', toBaseFactor: 1000.0),
        ConversionUnit(id: 'dyn', name: 'Dyne', symbol: 'dyn', categoryId: 'force', toBaseFactor: 1e-5),
        ConversionUnit(id: 'lbf', name: 'Pound-force', symbol: 'lbf', categoryId: 'force', toBaseFactor: 4.4482216152605),
      ],
    ),

    // 15. Angle
    ConversionCategory(
      id: 'angle',
      name: 'Angle',
      icon: Icons.rotate_90_degrees_cw_rounded,
      defaultFromId: 'deg',
      defaultToId: 'rad',
      units: [
        ConversionUnit(id: 'deg', name: 'Degree', symbol: '°', categoryId: 'angle', toBaseFactor: 1.0),
        ConversionUnit(id: 'rad', name: 'Radian', symbol: 'rad', categoryId: 'angle', toBaseFactor: 57.29577951308232),
        ConversionUnit(id: 'grad', name: 'Gradian', symbol: 'grad', categoryId: 'angle', toBaseFactor: 0.9),
        ConversionUnit(id: 'arcmin', name: 'Arcminute', symbol: 'arcmin', categoryId: 'angle', toBaseFactor: 0.016666666666666666),
        ConversionUnit(id: 'arcsec', name: 'Arcsecond', symbol: 'arcsec', categoryId: 'angle', toBaseFactor: 0.0002777777777777778),
      ],
    ),

    // 16. Fuel Consumption
    ConversionCategory(
      id: 'fuel',
      name: 'Fuel Consumption',
      icon: Icons.local_gas_station_rounded,
      defaultFromId: 'km_L',
      defaultToId: 'L_100km',
      units: [
        ConversionUnit(id: 'km_L', name: 'km/L', symbol: 'km/L', categoryId: 'fuel'),
        ConversionUnit(id: 'L_100km', name: 'L/100 km', symbol: 'L/100km', categoryId: 'fuel'),
        ConversionUnit(id: 'mpg_us', name: 'Miles per gallon (US)', symbol: 'mpg (US)', categoryId: 'fuel'),
        ConversionUnit(id: 'mpg_uk', name: 'Miles per gallon (UK)', symbol: 'mpg (UK)', categoryId: 'fuel'),
      ],
    ),

    // 17. Density
    ConversionCategory(
      id: 'density',
      name: 'Density',
      icon: Icons.blur_on_rounded,
      defaultFromId: 'g_cm3',
      defaultToId: 'kg_m3',
      units: [
        ConversionUnit(id: 'kg_m3', name: 'kg/m³', symbol: 'kg/m³', categoryId: 'density', toBaseFactor: 1.0),
        ConversionUnit(id: 'g_cm3', name: 'g/cm³', symbol: 'g/cm³', categoryId: 'density', toBaseFactor: 1000.0),
        ConversionUnit(id: 'g_mL', name: 'g/mL', symbol: 'g/mL', categoryId: 'density', toBaseFactor: 1000.0),
        ConversionUnit(id: 'lb_ft3', name: 'lb/ft³', symbol: 'lb/ft³', categoryId: 'density', toBaseFactor: 16.018463),
      ],
    ),

    // 18. Acceleration
    ConversionCategory(
      id: 'acceleration',
      name: 'Acceleration',
      icon: Icons.trending_up_rounded,
      defaultFromId: 'ms2',
      defaultToId: 'g',
      units: [
        ConversionUnit(id: 'ms2', name: 'm/s²', symbol: 'm/s²', categoryId: 'acceleration', toBaseFactor: 1.0),
        ConversionUnit(id: 'fts2', name: 'ft/s²', symbol: 'ft/s²', categoryId: 'acceleration', toBaseFactor: 0.3048),
        ConversionUnit(id: 'g', name: 'Standard gravity', symbol: 'g', categoryId: 'acceleration', toBaseFactor: 9.80665),
      ],
    ),

    // 19. Torque
    ConversionCategory(
      id: 'torque',
      name: 'Torque',
      icon: Icons.build_rounded,
      defaultFromId: 'Nm',
      defaultToId: 'lbft',
      units: [
        ConversionUnit(id: 'Nm', name: 'Newton metre', symbol: 'N·m', categoryId: 'torque', toBaseFactor: 1.0),
        ConversionUnit(id: 'lbft', name: 'Pound-foot', symbol: 'lb·ft', categoryId: 'torque', toBaseFactor: 1.3558179483314),
        ConversionUnit(id: 'lbin', name: 'Pound-inch', symbol: 'lb·in', categoryId: 'torque', toBaseFactor: 0.1129848290276),
      ],
    ),
  ];

  /// Core Conversion Logic
  static double convert(
    double value,
    ConversionUnit from,
    ConversionUnit to, {
    ExchangeRateService? exchangeService,
  }) {
    if (from.id == to.id) return value;

    // A. Currency conversion
    if (from.categoryId == 'currency' || to.categoryId == 'currency') {
      final service = exchangeService ?? ExchangeRateService.instance;
      return service.convert(value, from.id, to.id);
    }

    // B. Temperature conversion
    if (from.categoryId == 'temperature') {
      return _convertTemperature(value, from.id, to.id);
    }

    // C. Fuel consumption conversion
    if (from.categoryId == 'fuel') {
      return _convertFuel(value, from.id, to.id);
    }

    // D. Linear conversions
    final inBase = value * from.toBaseFactor;
    return inBase / to.toBaseFactor;
  }

  static double _convertTemperature(double val, String fromId, String toId) {
    if (fromId == toId) return val;

    // Convert from -> Celsius
    double c;
    switch (fromId) {
      case 'C':
        c = val;
        break;
      case 'F':
        c = (val - 32.0) * (5.0 / 9.0);
        break;
      case 'K':
        c = val - 273.15;
        break;
      default:
        c = val;
    }

    // Convert Celsius -> to
    switch (toId) {
      case 'C':
        return c;
      case 'F':
        return (c * (9.0 / 5.0)) + 32.0;
      case 'K':
        return c + 273.15;
      default:
        return c;
    }
  }

  static double _convertFuel(double val, String fromId, String toId) {
    if (val <= 0.0) return 0.0;
    if (fromId == toId) return val;

    // Convert from -> km/L
    double kmPerL;
    switch (fromId) {
      case 'km_L':
        kmPerL = val;
        break;
      case 'L_100km':
        kmPerL = 100.0 / val;
        break;
      case 'mpg_us':
        kmPerL = val * 0.4251437;
        break;
      case 'mpg_uk':
        kmPerL = val * 0.354006;
        break;
      default:
        kmPerL = val;
    }

    // Convert km/L -> to
    switch (toId) {
      case 'km_L':
        return kmPerL;
      case 'L_100km':
        return 100.0 / kmPerL;
      case 'mpg_us':
        return kmPerL * 2.35214583;
      case 'mpg_uk':
        return kmPerL * 2.82480936;
      default:
        return kmPerL;
    }
  }

  /// Global search across ALL categories and units
  static List<UnitSearchResult> searchAllUnits(String query) {
    final clean = query.trim().toLowerCase();
    if (clean.isEmpty) return [];

    final results = <UnitSearchResult>[];
    for (final cat in categories) {
      for (final unit in cat.units) {
        final matchId = unit.id.toLowerCase().contains(clean);
        final matchName = unit.name.toLowerCase().contains(clean);
        final matchSymbol = unit.symbol.toLowerCase() == clean || unit.symbol.toLowerCase().startsWith(clean);
        final matchCategory = cat.name.toLowerCase().contains(clean);

        if (matchId || matchName || matchSymbol || matchCategory) {
          results.add(UnitSearchResult(
            unit: unit,
            categoryId: cat.id,
            categoryName: cat.name,
          ));
        }
      }
    }
    return results;
  }

  /// Format converted value cleanly (stripping trailing zeros, scientific notation for extremes)
  static String formatConvertedValue(double val) {
    if (val.isNaN) return '0';
    if (val.isInfinite) return 'Overflow';
    if (val == 0.0) return '0';

    final absVal = val.abs();
    if (absVal >= 1e12 || (absVal < 1e-6 && absVal > 0)) {
      return val.toStringAsExponential(6);
    }

    // For human readability: up to 6 decimal places, remove trailing zeros
    String formatted = val.toStringAsFixed(6);
    if (formatted.contains('.')) {
      formatted = formatted.replaceAll(RegExp(r'0+$'), '');
      formatted = formatted.replaceAll(RegExp(r'\.$'), '');
    }
    return formatted;
  }
}
