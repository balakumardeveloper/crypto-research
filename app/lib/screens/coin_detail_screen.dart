import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/chart_point.dart';
import '../models/coin.dart';
import '../providers/watchlist_provider.dart';
import '../services/api_service.dart';
import '../utils/app_colors.dart';
import '../utils/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/app_card.dart';
import '../widgets/change_pill.dart';
import '../widgets/coin_tile.dart';
import '../widgets/price_chart.dart';
import '../widgets/range_selector.dart';

const Map<int, String> _ranges = {
  1: '1D',
  7: '7D',
  30: '30D',
  90: '90D',
  365: '1Y',
};

class CoinDetailScreen extends StatefulWidget {
  const CoinDetailScreen({super.key, required this.coin});

  /// Coin from the list. Used to show the header instantly while full details load.
  final Coin coin;

  @override
  State<CoinDetailScreen> createState() => _CoinDetailScreenState();
}

class _CoinDetailScreenState extends State<CoinDetailScreen> {
  late final ApiService _api;

  Coin? _detail;
  bool _detailLoading = true;
  String? _detailError;

  List<ChartPoint> _points = const [];
  bool _chartLoading = true;
  String? _chartError;
  int _days = 7;
  int _chartRequest = 0; // ignore outdated chart responses

  bool _aboutExpanded = false;

  @override
  void initState() {
    super.initState();
    _api = context.read<ApiService>();
    _loadDetail();
    _loadChart();
  }

  // ---------- loading ----------

  Future<void> _loadDetail() async {
    try {
      final detail = await _api.getCoinDetail(widget.coin.id);
      if (!mounted) return;
      setState(() {
        _detail = detail;
        _detailLoading = false;
        _detailError = null;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _detailLoading = false;
        _detailError = e.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _detailLoading = false;
        _detailError = 'Something went wrong. Please try again.';
      });
    }
  }

  Future<void> _loadChart() async {
    final id = ++_chartRequest;
    try {
      final points = await _api.getChart(widget.coin.id, days: _days);
      if (!mounted || id != _chartRequest) return;
      setState(() {
        _points = points;
        _chartLoading = false;
        _chartError = null;
      });
    } on ApiException catch (e) {
      if (!mounted || id != _chartRequest) return;
      setState(() {
        _chartLoading = false;
        _chartError = e.message;
      });
    } catch (_) {
      if (!mounted || id != _chartRequest) return;
      setState(() {
        _chartLoading = false;
        _chartError = 'Something went wrong. Please try again.';
      });
    }
  }

  void _retryDetail() {
    setState(() {
      _detailLoading = true;
      _detailError = null;
    });
    _loadDetail();
  }

  void _retryChart() {
    setState(() {
      _chartLoading = true;
      _chartError = null;
    });
    _loadChart();
  }

  void _selectRange(int days) {
    if (days == _days) return;
    setState(() {
      _days = days;
      _chartLoading = true;
      _chartError = null;
    });
    _loadChart();
  }

  Future<void> _refresh() async {
    await Future.wait([_loadDetail(), _loadChart()]);
  }

  Future<void> _toggleWatchlist(WatchlistProvider watchlist) async {
    final wasWatched = watchlist.isWatched(widget.coin.id);
    final error = await watchlist.toggle(widget.coin.id, coin: widget.coin);
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text(
          error ??
              (wasWatched ? 'Removed from watchlist' : 'Added to watchlist'),
        ),
      ));
  }

  // ---------- UI ----------

  @override
  Widget build(BuildContext context) {
    final coin = _detail ?? widget.coin;
    final watchlist = context.watch<WatchlistProvider>();
    final watched = watchlist.isWatched(widget.coin.id);

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.coin.symbol),
        actions: [
          IconButton(
            tooltip: watched ? 'Remove from watchlist' : 'Add to watchlist',
            icon: Icon(
              watched ? Icons.star_rounded : Icons.star_border_rounded,
              color: watched ? AppPalette.gold : AppPalette.textSecondary,
            ),
            onPressed: () => _toggleWatchlist(watchlist),
          ),
          const SizedBox(width: 4),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: FilledButton.icon(
            onPressed: () => _toggleWatchlist(watchlist),
            icon: Icon(watched ? Icons.star_rounded : Icons.star_border_rounded),
            label: Text(watched ? 'In your watchlist' : 'Add to watchlist'),
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(50),
              backgroundColor:
              watched ? AppPalette.surfaceHigh : AppPalette.accent,
              foregroundColor: watched ? AppPalette.gold : Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
        ),
      ),
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
          children: [
            _Header(coin: coin),
            const SizedBox(height: 20),
            _buildChartCard(),
            const SizedBox(height: 20),
            if (_detailError != null) ...[
              _buildDetailError(),
              const SizedBox(height: 12),
            ],
            SizedBox(
              height: 2,
              child: _detailLoading ? const LinearProgressIndicator() : null,
            ),
            const SizedBox(height: 10),
            _buildStatsGrid(coin),
            const SizedBox(height: 16),
            _buildSupplyCard(coin),
            if ((_detail?.description ?? '').isNotEmpty) ...[
              const SizedBox(height: 16),
              _buildAboutCard(_detail!),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildChartCard() {
    Widget chart;
    if (_chartLoading) {
      chart = const SizedBox(
        height: 240,
        child: Center(child: CircularProgressIndicator()),
      );
    } else if (_chartError != null) {
      chart = SizedBox(
        height: 240,
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.show_chart,
                  size: 40, color: AppPalette.textSecondary),
              const SizedBox(height: 8),
              Text(_chartError!, textAlign: TextAlign.center),
              const SizedBox(height: 8),
              FilledButton.icon(
                onPressed: _retryChart,
                icon: const Icon(Icons.refresh),
                label: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    } else if (_points.isEmpty) {
      chart = const SizedBox(
        height: 240,
        child: Center(child: Text('No chart data available')),
      );
    } else {
      chart = PriceChart(points: _points, days: _days);
    }

    Widget rangeRow = const SizedBox.shrink();
    if (!_chartLoading && _chartError == null && _points.isNotEmpty) {
      final prices = _points.map((p) => p.price);
      rangeRow = Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _MiniStat(label: 'Low', value: formatPrice(prices.reduce(math.min))),
          _MiniStat(
            label: 'High',
            value: formatPrice(prices.reduce(math.max)),
            alignEnd: true,
          ),
        ],
      );
    }

    return AppCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          RangeSelector(
            options: _ranges,
            selected: _days,
            onChanged: _selectRange,
          ),
          const SizedBox(height: 14),
          rangeRow,
          const SizedBox(height: 4),
          chart,
        ],
      ),
    );
  }

  Widget _buildDetailError() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0x26FFC107),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          const Icon(Icons.info_outline, color: Colors.amber),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Could not load full details',
                    style: TextStyle(fontWeight: FontWeight.w600)),
                Text(_detailError!,
                    style: const TextStyle(
                        fontSize: 12, color: AppPalette.textSecondary)),
              ],
            ),
          ),
          TextButton(onPressed: _retryDetail, child: const Text('Retry')),
        ],
      ),
    );
  }

  Widget _buildStatsGrid(Coin c) {
    Color pctColor(double? v) => changeColor(v, AppPalette.textPrimary);

    return GridView(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
        mainAxisExtent: 68,
      ),
      children: [
        _InfoTile(label: 'Market cap', value: formatCompactUsd(c.marketCap)),
        _InfoTile(label: '24h volume', value: formatCompactUsd(c.volume)),
        _InfoTile(label: '24h high', value: formatPrice(c.high24h)),
        _InfoTile(label: '24h low', value: formatPrice(c.low24h)),
        _InfoTile(
          label: '7d change',
          value: formatPercent(c.change7d),
          valueColor: pctColor(c.change7d),
        ),
        _InfoTile(
          label: '30d change',
          value: formatPercent(c.change30d),
          valueColor: pctColor(c.change30d),
        ),
        _InfoTile(label: 'All-time high', value: formatPrice(c.ath)),
        _InfoTile(label: 'All-time low', value: formatPrice(c.atl)),
      ],
    );
  }

  String _supply(double? value, String symbol) =>
      value == null ? '--' : '${formatCompactNumber(value)} $symbol';

  Widget _buildSupplyCard(Coin c) {
    final circulating = c.circulatingSupply;
    final cap = c.maxSupply ?? c.totalSupply;
    double? ratio;
    if (circulating != null && cap != null && cap > 0) {
      ratio = (circulating / cap).clamp(0.0, 1.0).toDouble();
    }

    Widget row(String label, String value) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: const TextStyle(color: AppPalette.textSecondary)),
          Text(value,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                fontFeatures: kTabularFigures,
              )),
        ],
      ),
    );

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Supply', style: Theme.of(context).textTheme.titleMedium),
              if (ratio != null)
                Text(
                  '${(ratio * 100).toStringAsFixed(1)}% circulating',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppPalette.textSecondary,
                  ),
                ),
            ],
          ),
          if (ratio != null) ...[
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: ratio,
                minHeight: 8,
                backgroundColor: AppPalette.surfaceHigh,
                color: AppPalette.accent,
              ),
            ),
          ],
          const SizedBox(height: 8),
          row('Circulating supply', _supply(c.circulatingSupply, c.symbol)),
          row('Total supply', _supply(c.totalSupply, c.symbol)),
          row('Max supply', _supply(c.maxSupply, c.symbol)),
        ],
      ),
    );
  }

  Widget _buildAboutCard(Coin c) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('About ${c.name}',
              style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          Text(
            c.description!,
            maxLines: _aboutExpanded ? null : 4,
            overflow:
            _aboutExpanded ? TextOverflow.visible : TextOverflow.ellipsis,
            style: const TextStyle(
              color: AppPalette.textSecondary,
              height: 1.4,
            ),
          ),
          TextButton(
            onPressed: () => setState(() => _aboutExpanded = !_aboutExpanded),
            style: TextButton.styleFrom(
              padding: EdgeInsets.zero,
              minimumSize: const Size(0, 32),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: Text(_aboutExpanded ? 'Show less' : 'Read more'),
          ),
          if ((c.homepage ?? '').isNotEmpty) ...[
            const SizedBox(height: 4),
            Row(
              children: [
                const Icon(Icons.link, size: 16, color: AppPalette.accent),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    c.homepage!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: AppPalette.accent),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.coin});

  final Coin coin;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            CoinAvatar(coin: coin, size: 52),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    coin.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleLarge
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 4),
                  if (coin.marketCapRank != null)
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppPalette.surfaceHigh,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        'Rank #${coin.marketCapRank}',
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: AppPalette.textSecondary,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            formatPrice(coin.price),
            style: const TextStyle(
              fontSize: 38,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.5,
              fontFeatures: kTabularFigures,
            ),
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            ChangePill(value: coin.change24h, fontSize: 14),
            const SizedBox(width: 8),
            const Text('past 24 hours',
                style: TextStyle(color: AppPalette.textSecondary)),
          ],
        ),
      ],
    );
  }
}

class _MiniStat extends StatelessWidget {
  const _MiniStat({
    required this.label,
    required this.value,
    this.alignEnd = false,
  });

  final String label;
  final String value;
  final bool alignEnd;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment:
      alignEnd ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      children: [
        Text(label,
            style: const TextStyle(
                fontSize: 11, color: AppPalette.textSecondary)),
        const SizedBox(height: 2),
        Text(value,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              fontFeatures: kTabularFigures,
            )),
      ],
    );
  }
}

class _InfoTile extends StatelessWidget {
  const _InfoTile({
    required this.label,
    required this.value,
    this.valueColor,
  });

  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: AppPalette.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppPalette.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(label,
              style: const TextStyle(
                  fontSize: 11.5, color: AppPalette.textSecondary)),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                fontFeatures: kTabularFigures,
                color: valueColor ?? AppPalette.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
