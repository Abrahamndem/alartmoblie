import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

class ApiService {
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;

  late Dio _dio;
  String? _token;
  VoidCallback? onUnauthenticated;

  ApiService._internal() {
    const String defaultUrl = 'https://alarttrade.instructionss.com/api/v1';
    const String baseUrl =
        String.fromEnvironment('API_URL', defaultValue: defaultUrl);

    _dio = Dio(BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
    ));

    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) {
        if (_token != null) {
          options.headers['Authorization'] = 'Bearer $_token';
        }
        return handler.next(options);
      },
      onError: (DioException e, handler) {
        if (e.response?.statusCode == 401) {
          _token = null;
          if (onUnauthenticated != null) {
            onUnauthenticated!();
          }
        }
        return handler.next(e);
      },
    ));
  }

  void setToken(String? token) {
    _token = token;
  }

  void setAuthToken(String? token) => setToken(token);
  void clearAuthToken() => setToken(null);

  // --- Auth ---
  Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      final response = await _dio.post('/auth/login', data: {
        'email': email,
        'password': password,
      });
      return response.data;
    } catch (e) {
      print('Login error: $e');
      rethrow;
    }
  }

  Future<Map<String, dynamic>> register(
      String name, String email, String password) async {
    try {
      final response = await _dio.post('/auth/register', data: {
        'name': name,
        'email': email,
        'password': password,
      });
      return response.data;
    } catch (e) {
      print('Register error: $e');
      rethrow;
    }
  }

  Future<void> updateFcmToken(String token) async {
    try {
      await _dio.post('/auth/fcm-token', data: {'fcm_token': token});
    } catch (e) {
      print('Update FCM Token error: $e');
    }
  }

  // --- Watchlist ---
  Future<List<dynamic>> getWatchlist() async {
    try {
      final response = await _dio.get('/watchlist');
      return response.data as List<dynamic>;
    } catch (e) {
      print('Get watchlist error: $e');
      rethrow;
    }
  }

  Future<Map<String, dynamic>> addCoinToWatchlist(
      String symbol, String exchange, {List<String>? criteriaIds, List<String>? invalidationIds}) async {
    try {
      final response = await _dio.post('/watchlist/coins', data: {
        'symbol': symbol,
        'exchange': exchange,
        if (criteriaIds != null) 'criteria_ids': criteriaIds,
        if (invalidationIds != null) 'invalidation_ids': invalidationIds,
      });
      return response.data;
    } catch (e) {
      print('Add coin error: $e');
      rethrow;
    }
  }

  Future<void> removeCoinFromWatchlist(String symbol) async {
    try {
      await _dio.delete('/watchlist/coins/$symbol');
    } catch (e) {
      print('Remove coin error: $e');
      rethrow;
    }
  }

  Future<bool> addCoin(String symbol,
      {String exchange = 'Binance Spot', List<String>? criteriaIds, List<String>? invalidationIds}) async {
    try {
      await addCoinToWatchlist(symbol, exchange, criteriaIds: criteriaIds, invalidationIds: invalidationIds);
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> removeCoin(String symbol) async {
    try {
      await removeCoinFromWatchlist(symbol);
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> clearWatchlist() async {
    try {
      await _dio.delete('/watchlist/coins');
      return true;
    } catch (e) {
      print('Clear watchlist error: $e');
      return false;
    }
  }

  // --- Coin Details & Chart ---
  Future<Map<String, dynamic>> getCoinDetails(String symbol) async {
    try {
      final response = await _dio.get('/coins/$symbol/details');
      return response.data;
    } catch (e) {
      print('Get coin details error: $e');
      rethrow;
    }
  }

  Future<Map<String, dynamic>?> getCoinMarketData(String symbol, {String exchange = 'Binance Spot'}) async {
    try {
      final response = await _dio.get('/coins/$symbol/market-data', queryParameters: {
        'exchange': exchange,
      });
      return Map<String, dynamic>.from(response.data);
    } catch (e) {
      print('Market data error: $e');
      return null;
    }
  }

  Future<Map<String, dynamic>?> getCoinCandles(String symbol) async {
    try {
      final response = await _dio.get('/coins/$symbol/candles');
      return Map<String, dynamic>.from(response.data);
    } catch (e) {
      print('Candles error: $e');
      return null;
    }
  }

  Future<List<dynamic>?> getCoinOhlc(String symbol,
      {String interval = '4h', int limit = 200, String exchange = 'Binance Spot'}) async {
    try {
      final response = await _dio.get('/ohlc/$symbol', queryParameters: {
        'interval': interval,
        'limit': limit,
        'exchange': exchange,
      });
      return response.data as List<dynamic>?;
    } catch (e) {
      print('OHLC error: $e');
      return null;
    }
  }

  Future<Map<String, dynamic>?> getQualityReport(String symbol) async {
    try {
      final response = await _dio.get('/coins/$symbol/quality');
      return response.data;
    } catch (e) {
      print('Quality report error: $e');
      return null;
    }
  }

  // --- Search ---
  Future<List<dynamic>> searchCoins(String query, {String? exchange}) async {
    try {
      final Map<String, dynamic> queryParams = {};
      if (exchange != null) {
        queryParams['exchange'] = exchange;
      }
      final response = await _dio.get('/coins/search/$query', queryParameters: queryParams.isNotEmpty ? queryParams : null);
      return response.data as List<dynamic>;
    } catch (e) {
      print('Search coins error: $e');
      return [];
    }
  }

  Future<Map<String, dynamic>> getRulesCatalog() async {
    try {
      final response = await _dio.get('/rules/catalog');
      return response.data as Map<String, dynamic>;
    } catch (e) {
      print('Get rules catalog error: $e');
      return {'criteria': [], 'invalidations': []};
    }
  }

  // --- Alerts & Scanner Status ---
  Future<List<dynamic>> getAlerts() async {
    try {
      final response = await _dio.get('/alerts');
      return response.data as List<dynamic>;
    } catch (e) {
      print('Get alerts error: $e');
      return [];
    }
  }

  Future<Map<String, dynamic>> getScannerStatus() async {
    try {
      final response = await _dio.get('/scanner/status');
      return response.data;
    } catch (e) {
      print('Get scanner status error: $e');
      rethrow;
    }
  }

  // --- Notifications ---
  Future<Map<String, dynamic>> getNotificationPrefs() async {
    try {
      final response = await _dio.get('/users/me/notifications');
      return response.data;
    } catch (e) {
      print('Get notification prefs error: $e');
      rethrow;
    }
  }

  Future<Map<String, dynamic>> updateNotificationPrefs(Map<String, dynamic> data) async {
    try {
      final response = await _dio.put('/users/me/notifications', data: data);
      return response.data;
    } catch (e) {
      print('Update notification prefs error: $e');
      rethrow;
    }
  }
}
