import 'package:flutter_test/flutter_test.dart';
import 'package:numera/features/conversion/services/unit_converter.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('UnitConverter Testing Checklist Suite', () {
    test('Test 100 km to miles', () {
      final lengthCat = UnitConverter.categories.firstWhere((c) => c.id == 'length');
      final km = lengthCat.units.firstWhere((u) => u.id == 'km');
      final mi = lengthCat.units.firstWhere((u) => u.id == 'mi');

      final miles = UnitConverter.convert(100.0, km, mi);
      expect((miles - 62.1371).abs() < 0.001, true);
    });

    test('Test 1 kg to pounds', () {
      final weightCat = UnitConverter.categories.firstWhere((c) => c.id == 'weight');
      final kg = weightCat.units.firstWhere((u) => u.id == 'kg');
      final lb = weightCat.units.firstWhere((u) => u.id == 'lb');

      final pounds = UnitConverter.convert(1.0, kg, lb);
      expect((pounds - 2.20462).abs() < 0.001, true);
    });

    test('Test 100°C to Fahrenheit', () {
      final tempCat = UnitConverter.categories.firstWhere((c) => c.id == 'temperature');
      final c = tempCat.units.firstWhere((u) => u.id == 'C');
      final f = tempCat.units.firstWhere((u) => u.id == 'F');

      final fahrenheit = UnitConverter.convert(100.0, c, f);
      expect(fahrenheit, 212.0);
    });

    test('Test -40°C to Fahrenheit = -40°F', () {
      final tempCat = UnitConverter.categories.firstWhere((c) => c.id == 'temperature');
      final c = tempCat.units.firstWhere((u) => u.id == 'C');
      final f = tempCat.units.firstWhere((u) => u.id == 'F');

      final fahrenheit = UnitConverter.convert(-40.0, c, f);
      expect(fahrenheit, -40.0);
    });

    test('Test 1 litre to millilitres', () {
      final volCat = UnitConverter.categories.firstWhere((c) => c.id == 'volume');
      final l = volCat.units.firstWhere((u) => u.id == 'L');
      final ml = volCat.units.firstWhere((u) => u.id == 'mL');

      final millilitres = UnitConverter.convert(1.0, l, ml);
      expect(millilitres, 1000.0);
    });

    test('Test INR to USD using exchange rate data', () {
      final currencyCat = UnitConverter.categories.firstWhere((c) => c.id == 'currency');
      final inr = currencyCat.units.firstWhere((u) => u.id == 'INR');
      final usd = currencyCat.units.firstWhere((u) => u.id == 'USD');

      final inUSD = UnitConverter.convert(100.0, inr, usd);
      expect(inUSD > 0.0, true);
      // 100 INR is roughly 1.18 USD
      expect((inUSD - 1.18).abs() < 0.20, true);
    });

    test('Test swapping units', () {
      final lengthCat = UnitConverter.categories.firstWhere((c) => c.id == 'length');
      final km = lengthCat.units.firstWhere((u) => u.id == 'km');
      final mi = lengthCat.units.firstWhere((u) => u.id == 'mi');

      final miFromKm = UnitConverter.convert(50.0, km, mi);
      final kmFromMi = UnitConverter.convert(miFromKm, mi, km);
      expect((kmFromMi - 50.0).abs() < 1e-6, true);
    });

    test('Test search all units', () {
      final kgResults = UnitConverter.searchAllUnits('kg');
      expect(kgResults.any((r) => r.unit.id == 'kg'), true);

      final usdResults = UnitConverter.searchAllUnits('USD');
      expect(usdResults.any((r) => r.unit.id == 'USD'), true);

      final celsiusResults = UnitConverter.searchAllUnits('Celsius');
      expect(celsiusResults.any((r) => r.unit.id == 'C'), true);
    });

    test('Test all 19 categories exist with valid units', () {
      expect(UnitConverter.categories.length, 19);
      for (final cat in UnitConverter.categories) {
        expect(cat.units.isNotEmpty, true);
        expect(cat.name.isNotEmpty, true);
      }
    });
  });
}
