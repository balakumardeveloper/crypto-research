import 'package:flutter/foundation.dart';

import '../models/market_stats.dart';
import '../services/api_service.dart';

/// State for the Market stats tab (global numbers + top gainers / losers).
class MarketStatsProvider extends ChangeNotifier {
  MarketStatsProvider(this._api) {
    Future.microtask(load);
  }

  final ApiService _api;

  MarketStats? stats;
  bool isLoading = true;
  String? error; // only set when there is no data to show

  /// [showLoader] false = silent refresh; old data stays on screen.
  /// Returns an error message on failure, or null on success.
  Future<String?> load({bool showLoader = true}) async {
    if (showLoader) {
      isLoading = true;
      error = null;
      notifyListeners();
    }

    String? message;
    try {
      stats = await _api.getMarketStats();
      error = null;
    } on ApiException catch (e) {
      message = e.message;
    } catch (_) {
      message = 'Something went wrong. Please try again.';
    }

    if (message != null && stats == null) error = message;
    isLoading = false;
    notifyListeners();
    return message;
  }
}
