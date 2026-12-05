import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/market_stats_provider.dart';
import '../providers/watchlist_provider.dart';
import 'market_screen.dart';
import 'stats_screen.dart';
import 'watchlist_screen.dart';

/// Bottom navigation: Market, Stats, Watchlist.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  void _onTabSelected(int i) {
    setState(() => _index = i);
    // Quietly refresh the tab's data when the user opens it.
    if (i == 1) context.read<MarketStatsProvider>().load(showLoader: false);
    if (i == 2) context.read<WatchlistProvider>().load(showLoader: false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: [
          const MarketScreen(),
          const StatsScreen(),
          WatchlistScreen(onBrowse: () => _onTabSelected(0)),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: _onTabSelected,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.candlestick_chart_outlined),
            selectedIcon: Icon(Icons.candlestick_chart),
            label: 'Market',
          ),
          NavigationDestination(
            icon: Icon(Icons.insights_outlined),
            selectedIcon: Icon(Icons.insights),
            label: 'Stats',
          ),
          NavigationDestination(
            icon: Icon(Icons.star_border),
            selectedIcon: Icon(Icons.star),
            label: 'Watchlist',
          ),
        ],
      ),
    );
  }
}
