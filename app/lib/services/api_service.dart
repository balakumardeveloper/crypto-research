import 'package:dio/dio.dart';

import '../models/chart_point.dart';
import '../models/coin.dart';
import '../models/market_stats.dart';
import '../utils/app_config.dart';
import '../utils/device_id.dart';

/// Error with a message that is safe to show directly in the UI.
class ApiException implements Exception {
  final String message;
  const ApiException(this.message);

  @override
  String toString() => message;
}

class CoinPage {
  final List<Coin> coins;
  final int page;
  final int total;
  final int totalPages;
  final String source; // live | cache | stale-cache | mock

  const CoinPage({
    required this.coins,
    required this.page,
    required this.total,
    required this.totalPages,
    required this.source,
  });
}

class WatchlistData {
  final List<String> ids;
  final List<Coin> coins;

  const WatchlistData({required this.ids, required this.coins});
}

class ApiService {
  ApiService({Dio? dio})
      : _dio = dio ??
      Dio(BaseOptions(
        baseUrl: AppConfig.baseUrl,
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 15),
      )) {
    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
        options.headers['x-device-id'] = await DeviceId.get();
        handler.next(options);
      },
    ));
  }

  final Dio _dio;

  Future<CoinPage> getCoins({
    int page = 1,
    int perPage = 20,
    String search = '',
    String filter = 'all', // all | gainers | losers
    String sort = 'market_cap', // market_cap | price | volume | change24h | name
    String order = 'desc', // asc | desc
  }) async {
    final json = await _request(() => _dio.get('/api/coins', queryParameters: {
      'page': page,
      'perPage': perPage,
      if (search.trim().isNotEmpty) 'search': search.trim(),
      'filter': filter,
      'sort': sort,
      'order': order,
    }));

    return CoinPage(
      coins: _coins(json['coins']),
      page: (json['page'] as num).toInt(),
      total: (json['total'] as num).toInt(),
      totalPages: (json['totalPages'] as num).toInt(),
      source: (json['source'] as String?) ?? 'unknown',
    );
  }

  Future<Coin> getCoinDetail(String id) async {
    final json = await _request(() => _dio.get('/api/coins/$id'));
    return Coin.fromJson(Map<String, dynamic>.from(json['coin'] as Map));
  }

  /// days: 1, 7, 30, 90 or 365
  Future<List<ChartPoint>> getChart(String id, {int days = 7}) async {
    final json = await _request(
          () => _dio.get('/api/coins/$id/chart', queryParameters: {'days': days}),
    );
    return ((json['prices'] as List?) ?? const [])
        .map((e) => ChartPoint.fromJson(e as List<dynamic>))
        .toList();
  }

  Future<MarketStats> getMarketStats() async {
    final json = await _request(() => _dio.get('/api/market/stats'));
    return MarketStats.fromJson(json);
  }

  Future<WatchlistData> getWatchlist() async {
    final json = await _request(() => _dio.get('/api/watchlist'));
    return WatchlistData(
      ids: List<String>.from(json['ids'] as List),
      coins: _coins(json['coins']),
    );
  }

  Future<List<String>> addToWatchlist(String coinId) async {
    final json = await _request(
          () => _dio.post('/api/watchlist', data: {'coinId': coinId}),
    );
    return List<String>.from(json['ids'] as List);
  }

  Future<List<String>> removeFromWatchlist(String coinId) async {
    final json = await _request(() => _dio.delete('/api/watchlist/$coinId'));
    return List<String>.from(json['ids'] as List);
  }

  // ---------- helpers ----------

  List<Coin> _coins(dynamic raw) => ((raw as List?) ?? const [])
      .map((e) => Coin.fromJson(Map<String, dynamic>.from(e as Map)))
      .toList();

  Future<Map<String, dynamic>> _request(
      Future<Response<dynamic>> Function() call,
      ) async {
    try {
      final res = await call();
      return Map<String, dynamic>.from(res.data as Map);
    } on DioException catch (e) {
      throw ApiException(_messageFor(e));
    }
  }

  String _messageFor(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return 'Request timed out. Please try again.';
      case DioExceptionType.connectionError:
        return 'Cannot reach the server. Check your internet and that the backend is running.';
      case DioExceptionType.badResponse:
        {
          final data = e.response?.data;
          if (data is Map && data['error'] is String) {
            return data['error'] as String;
          }
          return 'Server error (${e.response?.statusCode}).';
        }
      default:
        return 'Something went wrong. Please try again.';
    }
  }
}
