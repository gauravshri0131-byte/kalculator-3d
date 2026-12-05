import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

/// Real Exchange Rate Service with live API integration and persistent offline caching.
/// Source: https://open.er-api.com/v6/latest/USD (Open Exchange Rates / ExchangeRate-API)
class ExchangeRateService {
  static final ExchangeRateService instance = ExchangeRateService._internal();
  ExchangeRateService._internal();

  static const String _cacheKeyRates = 'numera_cached_exchange_rates';
  static const String _cacheKeyTimestamp = 'numera_cached_exchange_timestamp';

  Map<String, double> _rates = {};
  DateTime? _lastUpdated;
  bool _isOfflineCache = false;
  bool _isLoading = false;

  Map<String, double> get rates => _rates;
  DateTime? get lastUpdated => _lastUpdated;
  bool get isOfflineCache => _isOfflineCache;
  bool get isLoading => _isLoading;

  /// Default baseline rates (against 1 USD) used if network fails and cache is empty
  static final Map<String, double> _fallbackRates = {
    'USD': 1.0,
    'INR': 84.42,
    'EUR': 0.948,
    'GBP': 0.792,
    'JPY': 154.65,
    'AUD': 1.542,
    'CAD': 1.401,
    'CNY': 7.234,
    'AED': 3.673,
    'SAR': 3.751,
    'CHF': 0.887,
    'NZD': 1.704,
    'SGD': 1.345,
    'HKD': 7.782,
    'KRW': 1395.0,
    'BRL': 5.78,
    'ZAR': 18.25,
    'MXN': 20.45,
    'RUB': 99.85,
    'THB': 34.82,
    'SEK': 11.02,
    'NOK': 11.12,
    'DKK': 7.07,
    'PLN': 4.12,
    'IDR': 15850.0,
    'TRY': 34.50,
  };

  /// Initialize service by loading cached rates, then fetching live updates in background
  Future<void> init() async {
    await _loadFromCache();
    // Non-blocking live fetch
    fetchRates();
  }

  /// Load cached rates from SharedPreferences
  Future<void> _loadFromCache() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final cachedJson = prefs.getString(_cacheKeyRates);
      final cachedTimeStr = prefs.getString(_cacheKeyTimestamp);

      if (cachedJson != null) {
        final Map<String, dynamic> decoded = jsonDecode(cachedJson);
        final Map<String, double> loaded = {};
        decoded.forEach((key, value) {
          if (value is num) loaded[key] = value.toDouble();
        });
        if (loaded.isNotEmpty) {
          _rates = loaded;
          _isOfflineCache = true;
          if (cachedTimeStr != null) {
            _lastUpdated = DateTime.tryParse(cachedTimeStr);
          }
          return;
        }
      }
    } catch (e) {
      debugPrint('Error loading cached rates: $e');
    }

    // If cache not available, use verified baseline rates
    _rates = Map.from(_fallbackRates);
    _lastUpdated = DateTime(2024, 11, 12, 12, 0);
    _isOfflineCache = true;
  }

  /// Fetch live rates from official public API with automatic failover to cache
  Future<bool> fetchRates() async {
    if (_isLoading) return false;
    _isLoading = true;

    try {
      final response = await http
          .get(Uri.parse('https://open.er-api.com/v6/latest/USD'))
          .timeout(const Duration(seconds: 8));

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);

        if (data['result'] == 'success' && data['rates'] is Map) {
          final Map<String, dynamic> rawRates = data['rates'];
          final Map<String, double> newRates = {};
          rawRates.forEach((k, v) {
            if (v is num) newRates[k] = v.toDouble();
          });

          if (newRates.isNotEmpty) {
            _rates = newRates;
            _lastUpdated = DateTime.now();
            _isOfflineCache = false;

            // Save to cache
            final prefs = await SharedPreferences.getInstance();
            await prefs.setString(_cacheKeyRates, jsonEncode(newRates));
            await prefs.setString(_cacheKeyTimestamp, _lastUpdated!.toIso8601String());

            _isLoading = false;
            return true;
          }
        }
      }
    } catch (e) {
      debugPrint('Exchange rate API fetch failed (falling back to cache): $e');
    }

    _isLoading = false;
    return false;
  }

  /// Convert an amount from one currency to another using current live/cached rates
  double convert(double amount, String fromCurrency, String toCurrency) {
    if (fromCurrency == toCurrency) return amount;
    if (_rates.isEmpty) _rates = Map.from(_fallbackRates);

    final fromRate = _rates[fromCurrency] ?? _fallbackRates[fromCurrency] ?? 1.0;
    final toRate = _rates[toCurrency] ?? _fallbackRates[toCurrency] ?? 1.0;

    // Convert fromCurrency to USD base, then USD to toCurrency
    final inUSD = amount / fromRate;
    return inUSD * toRate;
  }

  /// Formatted last updated string for UI
  String getLastUpdatedDisplay() {
    if (_lastUpdated == null) return 'Cached Rates';
    final dt = _lastUpdated!.toLocal();
    final hour = dt.hour.toString().padLeft(2, '0');
    final minute = dt.minute.toString().padLeft(2, '0');
    final day = dt.day.toString().padLeft(2, '0');
    final monthNames = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    final month = monthNames[dt.month - 1];
    final status = _isOfflineCache ? '(Cached)' : '(Live)';
    return '$day $month $hour:$minute $status';
  }
}
