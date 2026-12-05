import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../models/coin.dart';
import '../models/market_stats.dart';
import '../providers/market_stats_provider.dart';
import '../utils/app_colors.dart';
import '../utils/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/app_card.dart';
import '../widgets/change_pill.dart';
import '../widgets/coin_tile.dart';
import '../widgets/state_views.dart';
import 'coin_detail_screen.dart';

class StatsScreen extends StatelessWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.watch<MarketStatsProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Market stats')),
      body: _buildBody(context, p),
    );
  }

  Widget _buildBody(BuildContext context, MarketStatsProvider p) {
    final stats = p.stats;

    if (p.isLoading && stats == null) {
      return const Center(child: CircularProgressIndicator());
    }
    if (stats == null) {
      return ErrorView(
        message: p.error ?? 'No data available',
        onRetry: () => p.load(),
      );
    }

    return RefreshIndicator(
      onRefresh: () async {
        final message = await p.load(showLoader: false);
        if (message != null && context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Refresh failed: $message')),
          );
        }
      },
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          if (stats.source == 'mock') ...[
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0x26FFC107),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                'Demo data: live market data is unavailable.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
            const SizedBox(height: 12),
          ],
          _buildHero(stats.global),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _MiniCard(
                  icon: Icons.swap_vert_rounded,
                  label: '24h volume',
                  value: formatCompactUsd(stats.global.totalVolume24h),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _MiniCard(
                  icon: Icons.toll_outlined,
                  label: 'Active coins',
                  value: stats.global.activeCryptocurrencies == null
                      ? '--'
                      : NumberFormat.decimalPattern()
                      .format(stats.global.activeCryptocurrencies),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _buildDominance(context, stats.global),
          const SizedBox(height: 24),
          _SectionTitle(
            icon: Icons.trending_up_rounded,
            color: kGain,
            title: 'Top gainers (24h)',
          ),
          const SizedBox(height: 10),
          _buildCoinsCard(context, stats.topGainers),
          const SizedBox(height: 24),
          _SectionTitle(
            icon: Icons.trending_down_rounded,
            color: kLoss,
            title: 'Top losers (24h)',
          ),
          const SizedBox(height: 10),
          _buildCoinsCard(context, stats.topLosers),
        ],
      ),
    );
  }

  Widget _buildHero(GlobalStats g) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppPalette.border),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppPalette.accent.withAlpha(70),
            AppPalette.surface,
          ],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Global market cap',
            style: TextStyle(color: AppPalette.textSecondary),
          ),
          const SizedBox(height: 6),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              formatCompactUsd(g.totalMarketCap),
              style: const TextStyle(
                fontSize: 36,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.5,
                fontFeatures: kTabularFigures,
              ),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              ChangePill(value: g.marketCapChange24h, fontSize: 13),
              const SizedBox(width: 8),
              const Text('past 24 hours',
                  style: TextStyle(color: AppPalette.textSecondary)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDominance(BuildContext context, GlobalStats g) {
    final btc = g.btcDominance;
    final eth = g.ethDominance;
    if (btc == null || eth == null) return const SizedBox.shrink();

    final others = math.max(0.0, 100 - btc - eth);
    const othersColor = Color(0xFF5B6679);

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Market dominance',
              style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 16),
          Row(
            children: [
              SizedBox(
                width: 130,
                height: 130,
                child: PieChart(
                  PieChartData(
                    sectionsSpace: 3,
                    centerSpaceRadius: 38,
                    startDegreeOffset: -90,
                    sections: [
                      PieChartSectionData(
                        value: btc,
                        color: Colors.orange,
                        radius: 16,
                        showTitle: false,
                      ),
                      PieChartSectionData(
                        value: eth,
                        color: AppPalette.accent,
                        radius: 16,
                        showTitle: false,
                      ),
                      if (others > 0.1)
                        PieChartSectionData(
                          value: others,
                          color: othersColor,
                          radius: 16,
                          showTitle: false,
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 24),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _LegendRow(
                        color: Colors.orange, label: 'Bitcoin', value: btc),
                    const SizedBox(height: 12),
                    _LegendRow(
                        color: AppPalette.accent, label: 'Ethereum', value: eth),
                    const SizedBox(height: 12),
                    _LegendRow(
                        color: othersColor, label: 'Others', value: others),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCoinsCard(BuildContext context, List<Coin> coins) {
    if (coins.isEmpty) {
      return const AppCard(child: Text('No data available'));
    }

    final children = <Widget>[];
    for (var i = 0; i < coins.length; i++) {
      final coin = coins[i];
      if (i > 0) children.add(const Divider(indent: 68, height: 1));
      children.add(CoinTile(
        coin: coin,
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => CoinDetailScreen(coin: coin)),
        ),
      ));
    }

    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(children: children),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({
    required this.icon,
    required this.color,
    required this.title,
  });

  final IconData icon;
  final Color color;
  final String title;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: color.withAlpha(34),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, size: 18, color: color),
        ),
        const SizedBox(width: 10),
        Text(title, style: Theme.of(context).textTheme.titleMedium),
      ],
    );
  }
}

class _MiniCard extends StatelessWidget {
  const _MiniCard({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: AppPalette.accent),
          const SizedBox(height: 10),
          Text(label,
              style: const TextStyle(
                  fontSize: 12, color: AppPalette.textSecondary)),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                fontFeatures: kTabularFigures,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LegendRow extends StatelessWidget {
  const _LegendRow({
    required this.color,
    required this.label,
    required this.value,
  });

  final Color color;
  final String label;
  final double value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(label,
              style: const TextStyle(color: AppPalette.textSecondary)),
        ),
        Text(
          '${value.toStringAsFixed(1)}%',
          style: const TextStyle(
            fontWeight: FontWeight.w700,
            fontFeatures: kTabularFigures,
          ),
        ),
      ],
    );
  }
}
