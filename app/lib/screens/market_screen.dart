import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/market_stats.dart';
import '../providers/market_provider.dart';
import '../providers/market_stats_provider.dart';
import '../utils/app_colors.dart';
import '../utils/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/change_pill.dart';
import '../widgets/coin_tile.dart';
import '../widgets/filter_pill.dart';
import '../widgets/state_views.dart';
import 'coin_detail_screen.dart';

const Map<String, String> _sortLabels = {
  'market_cap': 'Market cap',
  'price': 'Price',
  'volume': 'Volume',
  'change24h': '24h change',
  'name': 'Name',
};

const Map<String, String> _filterLabels = {
  'all': 'All',
  'gainers': 'Gainers',
  'losers': 'Losers',
};

class MarketScreen extends StatefulWidget {
  const MarketScreen({super.key});

  @override
  State<MarketScreen> createState() => _MarketScreenState();
}

class _MarketScreenState extends State<MarketScreen> {
  final _searchController = TextEditingController();
  final _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scroll.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scroll.hasClients) return;
    final pos = _scroll.position;
    if (pos.pixels >= pos.maxScrollExtent - 300) {
      context.read<MarketProvider>().loadMore();
    }
  }

  Future<void> _onRefresh() async {
    final message = await context.read<MarketProvider>().refresh();
    if (message != null && mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Refresh failed: $message')));
    }
  }

  String? _bannerText(MarketProvider p) {
    if (p.source == 'mock') return 'Demo data: live market data is unavailable.';
    if (p.source == 'stale-cache') return 'Showing cached data: live update failed.';
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<MarketProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Markets'),
        actions: [
          _SourceBadge(source: p.source),
          const SizedBox(width: 16),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _onRefresh,
        child: CustomScrollView(
          controller: _scroll,
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(child: _buildHeader(p)),
            ..._buildListSlivers(p),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(MarketProvider p) {
    final banner = _bannerText(p);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: 2,
          child: (p.isLoading && p.coins.isNotEmpty)
              ? const LinearProgressIndicator(minHeight: 2)
              : null,
        ),
        const _OverviewStrip(),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
          child: TextField(
            controller: _searchController,
            textInputAction: TextInputAction.search,
            onChanged: (value) {
              p.onSearchChanged(value);
              setState(() {}); // refresh the clear button
            },
            decoration: InputDecoration(
              hintText: 'Search coin or symbol',
              hintStyle: const TextStyle(color: AppPalette.textSecondary),
              filled: true,
              fillColor: AppPalette.surface,
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(vertical: 14),
              prefixIcon:
              const Icon(Icons.search, color: AppPalette.textSecondary),
              suffixIcon: _searchController.text.isEmpty
                  ? null
                  : IconButton(
                icon: const Icon(Icons.close,
                    color: AppPalette.textSecondary),
                onPressed: () {
                  _searchController.clear();
                  p.onSearchChanged('');
                  setState(() {});
                },
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide.none,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide.none,
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide:
                const BorderSide(color: AppPalette.accent, width: 1.2),
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
          child: Row(
            children: [
              Expanded(
                child: Wrap(
                  spacing: 8,
                  children: _filterLabels.entries.map((e) {
                    return FilterPill(
                      label: e.value,
                      selected: p.filter == e.key,
                      onTap: () => p.setFilter(e.key),
                    );
                  }).toList(),
                ),
              ),
              _SortButton(provider: p),
            ],
          ),
        ),
        if (banner != null)
          Container(
            width: double.infinity,
            color: const Color(0x26FFC107),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            child: Text(banner, style: Theme.of(context).textTheme.bodySmall),
          ),
      ],
    );
  }

  List<Widget> _buildListSlivers(MarketProvider p) {
    if (p.isLoading && p.coins.isEmpty) {
      return [const SliverToBoxAdapter(child: ListShimmer(shrinkWrap: true))];
    }

    if (p.error != null && p.coins.isEmpty) {
      return [
        SliverFillRemaining(
          hasScrollBody: false,
          child: ErrorView(message: p.error!, onRetry: () => p.fetch()),
        ),
      ];
    }

    if (p.coins.isEmpty) {
      return [
        SliverFillRemaining(
          hasScrollBody: false,
          child: EmptyView(
            icon: Icons.search_off,
            title: 'No coins found',
            subtitle: p.search.isEmpty
                ? 'Try a different filter.'
                : 'Nothing matches "${p.search}".',
          ),
        ),
      ];
    }

    return [
      SliverList(
        delegate: SliverChildBuilderDelegate(
              (context, i) {
            final coin = p.coins[i];
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CoinTile(
                  coin: coin,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => CoinDetailScreen(coin: coin),
                    ),
                  ),
                ),
                const Divider(indent: 68, height: 1),
              ],
            );
          },
          childCount: p.coins.length,
        ),
      ),
      if (p.hasMore) SliverToBoxAdapter(child: _ListFooter(provider: p)),
      const SliverToBoxAdapter(child: SizedBox(height: 24)),
    ];
  }
}

/// LIVE / CACHED / DEMO indicator shown in the app bar.
class _SourceBadge extends StatelessWidget {
  const _SourceBadge({required this.source});

  final String source;

  @override
  Widget build(BuildContext context) {
    if (source.isEmpty) return const SizedBox.shrink();

    final isLive = source == 'live' || source == 'cache';
    final color = isLive ? kGain : Colors.amber;
    final label = source == 'mock'
        ? 'DEMO'
        : (source == 'stale-cache' ? 'CACHED' : 'LIVE');

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withAlpha(30),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.6,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _SortButton extends StatelessWidget {
  const _SortButton({required this.provider});

  final MarketProvider provider;

  @override
  Widget build(BuildContext context) {
    final p = provider;

    return PopupMenuButton<String>(
      tooltip: 'Sort',
      onSelected: p.setSort,
      itemBuilder: (_) => _sortLabels.entries.map((e) {
        return PopupMenuItem<String>(
          value: e.key,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(e.value),
              if (p.sort == e.key) ...[
                const SizedBox(width: 8),
                Icon(
                  p.order == 'asc' ? Icons.arrow_upward : Icons.arrow_downward,
                  size: 18,
                ),
              ],
            ],
          ),
        );
      }).toList(),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.swap_vert,
                size: 18, color: AppPalette.textSecondary),
            const SizedBox(width: 4),
            Text(
              _sortLabels[p.sort] ?? '',
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppPalette.textSecondary,
              ),
            ),
            Icon(
              p.order == 'asc' ? Icons.arrow_upward : Icons.arrow_downward,
              size: 14,
              color: AppPalette.textSecondary,
            ),
          ],
        ),
      ),
    );
  }
}

/// Horizontal strip of global market numbers (from the Stats provider).
class _OverviewStrip extends StatelessWidget {
  const _OverviewStrip();

  @override
  Widget build(BuildContext context) {
    final stats = context
        .select<MarketStatsProvider, MarketStats?>((s) => s.stats);
    if (stats == null) return const SizedBox(height: 8);

    final g = stats.global;
    final btc = g.btcDominance;

    return SizedBox(
      height: 120, // was 96: card content needs ~63px + 24 card padding + 16 list padding
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(16, 8, 6, 8),
        children: [
          _OverviewCard(
            label: 'Market cap',
            value: formatCompactUsd(g.totalMarketCap),
            change: g.marketCapChange24h,
          ),
          _OverviewCard(
            label: '24h volume',
            value: formatCompactUsd(g.totalVolume24h),
          ),
          _OverviewCard(
            label: 'BTC dominance',
            value: btc == null ? '--' : '${btc.toStringAsFixed(1)}%',
          ),
        ],
      ),
    );
  }
}

class _OverviewCard extends StatelessWidget {
  const _OverviewCard({required this.label, required this.value, this.change});

  final String label;
  final String value;
  final double? change;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 150,
      margin: const EdgeInsets.only(right: 10),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10), // slightly tighter
      decoration: BoxDecoration(
        color: AppPalette.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppPalette.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min, // don't force max height
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              color: AppPalette.textSecondary,
            ),
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              maxLines: 1,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                fontFeatures: kTabularFigures,
              ),
            ),
          ),
          if (change != null) ...[
            const SizedBox(height: 4),
            ChangePill(value: change, fontSize: 11),
          ],
        ],
      ),
    );
  }
}

class _ListFooter extends StatelessWidget {
  const _ListFooter({required this.provider});

  final MarketProvider provider;

  @override
  Widget build(BuildContext context) {
    if (provider.loadMoreFailed) {
      return Padding(
        padding: const EdgeInsets.all(8),
        child: Center(
          child: TextButton.icon(
            onPressed: provider.retryLoadMore,
            icon: const Icon(Icons.refresh),
            label: const Text('Could not load more. Tap to retry'),
          ),
        ),
      );
    }
    return const Padding(
      padding: EdgeInsets.all(16),
      child: Center(
        child: SizedBox(
          width: 24,
          height: 24,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
      ),
    );
  }
}
