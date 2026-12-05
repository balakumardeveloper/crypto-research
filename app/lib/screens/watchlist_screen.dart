import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/coin.dart';
import '../providers/watchlist_provider.dart';
import '../utils/app_theme.dart';
import '../widgets/coin_tile.dart';
import '../widgets/state_views.dart';
import 'coin_detail_screen.dart';

class WatchlistScreen extends StatelessWidget {
  const WatchlistScreen({super.key, this.onBrowse});

  /// Called by the "Browse markets" button of the empty state.
  final VoidCallback? onBrowse;

  @override
  Widget build(BuildContext context) {
    final p = context.watch<WatchlistProvider>();
    final count = p.coins.length;

    return Scaffold(
      appBar: AppBar(
        title: Text(count == 0 ? 'Watchlist' : 'Watchlist ($count)'),
      ),
      body: _buildBody(context, p),
    );
  }

  Widget _buildBody(BuildContext context, WatchlistProvider p) {
    if (p.isLoading && p.coins.isEmpty) return const ListShimmer();

    if (p.error != null && p.coins.isEmpty) {
      return ErrorView(message: p.error!, onRetry: () => p.load());
    }

    if (p.coins.isEmpty) {
      return EmptyView(
        icon: Icons.star_border_rounded,
        title: 'Your watchlist is empty',
        subtitle: 'Open a coin and tap the star to track it here.',
        actionLabel: onBrowse == null ? null : 'Browse markets',
        onAction: onBrowse,
      );
    }

    return Column(
      children: [
        SizedBox(
          height: 2,
          child: p.isLoading ? const LinearProgressIndicator() : null,
        ),
        const Padding(
          padding: EdgeInsets.fromLTRB(16, 2, 16, 8),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Swipe left to remove',
              style: TextStyle(fontSize: 12, color: AppPalette.textSecondary),
            ),
          ),
        ),
        Expanded(
          child: RefreshIndicator(
            onRefresh: () => p.load(showLoader: false),
            child: ListView.separated(
              physics: const AlwaysScrollableScrollPhysics(),
              itemCount: p.coins.length,
              separatorBuilder: (_, __) =>
              const Divider(indent: 68, height: 1),
              itemBuilder: (context, i) {
                final coin = p.coins[i];
                return Dismissible(
                  key: ValueKey(coin.id),
                  direction: DismissDirection.endToStart,
                  background: Container(
                    color: Colors.red.shade700,
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 24),
                    child: const Icon(Icons.delete_outline, color: Colors.white),
                  ),
                  onDismissed: (_) => _remove(context, p, coin),
                  child: CoinTile(
                    coin: coin,
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => CoinDetailScreen(coin: coin),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _remove(
      BuildContext context,
      WatchlistProvider p,
      Coin coin,
      ) async {
    final messenger = ScaffoldMessenger.of(context);
    final error = await p.toggle(coin.id);

    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text(error ?? '${coin.name} removed from watchlist'),
        action: error != null
            ? null
            : SnackBarAction(
          label: 'Undo',
          onPressed: () => p.toggle(coin.id, coin: coin),
        ),
      ));
  }
}
