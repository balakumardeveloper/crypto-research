import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/coin.dart';
import '../services/api_service.dart';

/// State for the Market (coin list) screen:
/// search (debounced), filter, sort, pagination, loading / error / empty.
class MarketProvider extends ChangeNotifier {
  MarketProvider(this._api) {
    Future.microtask(fetch);
  }

  final ApiService _api;

  List<Coin> coins = [];
  bool isLoading = true; // first page / filter / search change
  bool isLoadingMore = false; // next page
  bool loadMoreFailed = false;
  String? error; // only set when the list is empty because of a failure
  String source = '';

  String search = '';
  String filter = 'all'; // all | gainers | losers
  String sort = 'market_cap'; // market_cap | price | volume | change24h | name
  String order = 'desc'; // asc | desc

  int _page = 1;
  int _totalPages = 1;
  int _requestId = 0; // ignore responses from outdated requests
  Timer? _debounce;

  bool get hasMore => _page < _totalPages;

  // ---------- loading ----------

  Future<void> fetch() => _load(showLoader: true);

  /// Pull-to-refresh. Keeps the current list; returns an error message on failure.
  Future<String?> refresh() => _load(showLoader: false);

  Future<String?> _load({required bool showLoader}) async {
    final id = ++_requestId;
    loadMoreFailed = false;
    isLoadingMore = false;
    error = null;
    if (showLoader) isLoading = true;
    notifyListeners();

    String? message;
    try {
      final result = await _api.getCoins(
        page: 1,
        search: search,
        filter: filter,
        sort: sort,
        order: order,
      );
      if (id != _requestId) return null;
      coins = result.coins;
      _page = result.page;
      _totalPages = result.totalPages;
      source = result.source;
    } on ApiException catch (e) {
      if (id != _requestId) return null;
      message = e.message;
    } catch (_) {
      if (id != _requestId) return null;
      message = 'Something went wrong. Please try again.';
    }

    if (message != null && showLoader) {
      coins = [];
      error = message;
    }
    isLoading = false;
    notifyListeners();
    return message;
  }

  Future<void> loadMore() async {
    if (isLoading || isLoadingMore || loadMoreFailed || !hasMore) return;

    final id = _requestId;
    isLoadingMore = true;
    notifyListeners();

    try {
      final result = await _api.getCoins(
        page: _page + 1,
        search: search,
        filter: filter,
        sort: sort,
        order: order,
      );
      if (id != _requestId) return;
      coins = [...coins, ...result.coins];
      _page = result.page;
      _totalPages = result.totalPages;
    } catch (_) {
      if (id != _requestId) return;
      loadMoreFailed = true;
    }

    isLoadingMore = false;
    notifyListeners();
  }

  void retryLoadMore() {
    loadMoreFailed = false;
    loadMore();
  }

  // ---------- search / filter / sort ----------

  /// Called on every keystroke; waits 400 ms after the user stops typing.
  void onSearchChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () {
      final trimmed = value.trim();
      if (trimmed == search) return;
      search = trimmed;
      fetch();
    });
  }

  void setFilter(String value) {
    if (value == filter) return;
    filter = value;
    fetch();
  }

  /// Tapping the current sort field flips asc/desc; a new field starts with its natural order.
  void setSort(String value) {
    if (value == sort) {
      order = order == 'asc' ? 'desc' : 'asc';
    } else {
      sort = value;
      order = value == 'name' ? 'asc' : 'desc';
    }
    fetch();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }
}
