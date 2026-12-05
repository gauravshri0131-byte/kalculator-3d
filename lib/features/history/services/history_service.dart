import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/calculation_record.dart';

/// Persistent Calculation History Service
/// Handles auto-saving, local persistence, searching, and managing calculation history.
class HistoryService extends ChangeNotifier {
  static final HistoryService instance = HistoryService._internal();
  HistoryService._internal();

  static const String _storageKey = 'numera_calculation_history';
  static const int _maxRecords = 300;

  final List<CalculationRecord> _records = [];
  bool _isInitialized = false;

  List<CalculationRecord> get records => List.unmodifiable(_records);
  bool get isEmpty => _records.isEmpty;
  int get count => _records.length;

  /// Initialize and load saved records from persistent storage
  Future<void> init() async {
    if (_isInitialized) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      final rawJson = prefs.getString(_storageKey);
      if (rawJson != null && rawJson.isNotEmpty) {
        final List<dynamic> decoded = jsonDecode(rawJson);
        _records.clear();
        for (final item in decoded) {
          if (item is Map<String, dynamic>) {
            _records.add(CalculationRecord.fromJson(item));
          }
        }
      }
    } catch (e) {
      debugPrint('Error loading calculation history: $e');
    }
    _isInitialized = true;
    notifyListeners();
  }

  /// Automatically save a successful calculation
  Future<void> addRecord(String expression, String result) async {
    if (expression.trim().isEmpty || result.trim().isEmpty || result == 'Error') {
      return;
    }

    final record = CalculationRecord(
      id: '${DateTime.now().microsecondsSinceEpoch}_${_records.length}',
      expression: expression,
      result: result,
      timestamp: DateTime.now(),
    );

    // Newest calculations shown first
    _records.insert(0, record);

    if (_records.length > _maxRecords) {
      _records.removeRange(_maxRecords, _records.length);
    }

    await _saveToStorage();
    notifyListeners();
  }

  /// Delete a single calculation record
  Future<void> deleteRecord(String id) async {
    _records.removeWhere((r) => r.id == id);
    await _saveToStorage();
    notifyListeners();
  }

  /// Clear all calculation history
  Future<void> clearAll() async {
    _records.clear();
    await _saveToStorage();
    notifyListeners();
  }

  /// Search previous calculations by query
  List<CalculationRecord> search(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return records;
    return _records.where((r) {
      return r.expression.toLowerCase().contains(q) || r.result.toLowerCase().contains(q);
    }).toList();
  }

  Future<void> _saveToStorage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonStr = jsonEncode(_records.map((r) => r.toJson()).toList());
      await prefs.setString(_storageKey, jsonStr);
    } catch (e) {
      debugPrint('Error saving calculation history: $e');
    }
  }
}
