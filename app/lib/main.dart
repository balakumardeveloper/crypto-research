import 'package:crypto_research_app/providers/market_stats_provider.dart';
import 'package:crypto_research_app/screens/splash_screen.dart';
import 'package:crypto_research_app/utils/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/market_provider.dart';
import 'services/api_service.dart';
import 'providers/watchlist_provider.dart';

void main() => runApp(const CryptoApp());

class CryptoApp extends StatelessWidget {
  const CryptoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<ApiService>(create: (_) => ApiService()),
        ChangeNotifierProvider<MarketProvider>(
          create: (ctx) => MarketProvider(ctx.read<ApiService>()),
        ),
        ChangeNotifierProvider<WatchlistProvider>(
          lazy: false,
          create: (ctx) => WatchlistProvider(ctx.read<ApiService>()),
        ),
        ChangeNotifierProvider<MarketStatsProvider>(
          create: (ctx) => MarketStatsProvider(ctx.read<ApiService>()),
        ),
      ],
      child: MaterialApp(
        title: 'Crypto Research',
        debugShowCheckedModeBanner: false,
        theme: buildAppTheme(),
        home: const SplashScreen(),
      ),
    );
  }
}
