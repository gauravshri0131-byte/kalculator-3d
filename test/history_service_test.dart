import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:numera/features/history/services/history_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('HistoryService Testing Checklist Suite', () {
    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      final service = HistoryService.instance;
      await service.clearAll();
    });

    test('Test automatic saving and newest first order', () async {
      final service = HistoryService.instance;
      await service.addRecord('256 × 125', '32,000');
      expect(service.count, 1);
      expect(service.records.first.expression, '256 × 125');
      expect(service.records.first.result, '32,000');

      await service.addRecord('sin(30)', '0.5');
      expect(service.count, 2);
      expect(service.records.first.expression, 'sin(30)');
      expect(service.records.first.result, '0.5');
    });

    test('Test individual deletion', () async {
      final service = HistoryService.instance;
      await service.addRecord('10 + 20', '30');
      await service.addRecord('50 × 2', '100');
      expect(service.count, 2);

      final toDeleteId = service.records.first.id;
      await service.deleteRecord(toDeleteId);
      expect(service.count, 1);
      expect(service.records.first.expression, '10 + 20');
    });

    test('Test clearing all history', () async {
      final service = HistoryService.instance;
      await service.addRecord('1 + 1', '2');
      await service.addRecord('2 + 2', '4');
      await service.addRecord('3 + 3', '6');
      expect(service.count, 3);

      await service.clearAll();
      expect(service.isEmpty, true);
      expect(service.count, 0);
    });

    test('Test search functionality', () async {
      final service = HistoryService.instance;
      await service.addRecord('100 × 5', '500');
      await service.addRecord('cos(60)', '0.5');
      await service.addRecord('99 ÷ 5', '19.8');

      final resultsCos = service.search('cos');
      expect(resultsCos.length, 1);
      expect(resultsCos.first.result, '0.5');

      final resultsNumber = service.search('19.8');
      expect(resultsNumber.length, 1);
      expect(resultsNumber.first.expression, '99 ÷ 5');
    });

    test('Test persistence after simulated app restart', () async {
      final service = HistoryService.instance;
      await service.addRecord('12 + 8', '20');

      // Verify stored in shared_preferences
      final prefs = await SharedPreferences.getInstance();
      final storedJson = prefs.getString('numera_calculation_history');
      expect(storedJson != null, true);
      expect(storedJson!.contains('12 + 8'), true);
      expect(storedJson.contains('20'), true);
    });
  });
}
