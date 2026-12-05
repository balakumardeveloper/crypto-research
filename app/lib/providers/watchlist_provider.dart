import 'package:flutter/foundation.dart';

import '../models/coin.dart';
import '../services/api_service.dart';

/// Watchlist state shared by the coin details screen (star button)
/// and the Watchlist tab. Data is stored by the backend per device.
class WatchlistProvider extends ChangeNotifier {
  WatchlistProvider(this._api) {
    Future.microtask(load);
  }

  final ApiService _api;
  final Set<String> _ids = {};

  List<Coin> coins = [];
  bool isLoading = true;
  String? error;

  bool isWatched(String coinId) => _ids.contains(coinId);
  int get count => _ids.length;

  Future<void> load({bool showLoader = true}) async {
    if (showLoader) {
      isLoading = true;
      error = null;
      notifyListeners();
    }

    try {
      final data = await _api.getWatchlist();
      _ids
        ..clear()
        ..addAll(data.ids);
      coins = data.coins;
      error = null;
    } on ApiException catch (e) {
      error = e.message;
    } catch (_) {
      error = 'Something went wrong. Please try again.';
    }

    isLoading = false;
    notifyListeners();
  }

  /// Adds or removes a coin. The UI updates immediately (optimistic update);
  /// if the backend call fails the change is rolled back.
  /// Returns an error message on failure, or null on success.
  Future<String?> toggle(String coinId, {Coin? coin}) async {
    final wasWatched = _ids.contains(coinId);
    final previousIds = Set<String>.from(_ids);
    final previousCoins = coins;

    if (wasWatched) {
      _ids.remove(coinId);
      coins = coins.where((c) => c.id != coinId).toList();
    } else {
      _ids.add(coinId);
      if (coin != null) coins = [...coins, coin];
    }
    notifyListeners();

    String? message;
    try {
      final ids = wasWatched
          ? await _api.removeFromWatchlist(coinId)
          : await _api.addToWatchlist(coinId);
      _ids
        ..clear()
        ..addAll(ids);
    } on ApiException catch (e) {
      message = e.message;
    } catch (_) {
      message = 'Could not update watchlist. Please try again.';
    }

    if (message != null) {
      _ids
        ..clear()
        ..addAll(previousIds);
      coins = previousCoins;
    }
    notifyListeners();
    return message;
  }
}
