import 'coin.dart';

double? _toDouble(dynamic v) => v is num ? v.toDouble() : null;

class GlobalStats {
  final double? totalMarketCap;
  final double? totalVolume24h;
  final double? marketCapChange24h;
  final double? btcDominance;
  final double? ethDominance;
  final int? activeCryptocurrencies;

  const GlobalStats({
    this.totalMarketCap,
    this.totalVolume24h,
    this.marketCapChange24h,
    this.btcDominance,
    this.ethDominance,
    this.activeCryptocurrencies,
  });

  factory GlobalStats.fromJson(Map<String, dynamic> j) => GlobalStats(
    totalMarketCap: _toDouble(j['totalMarketCap']),
    totalVolume24h: _toDouble(j['totalVolume24h']),
    marketCapChange24h: _toDouble(j['marketCapChange24h']),
    btcDominance: _toDouble(j['btcDominance']),
    ethDominance: _toDouble(j['ethDominance']),
    activeCryptocurrencies: (j['activeCryptocurrencies'] as num?)?.toInt(),
  );
}

class MarketStats {
  final String source;
  final GlobalStats global;
  final List<Coin> topGainers;
  final List<Coin> topLosers;

  const MarketStats({
    required this.source,
    required this.global,
    required this.topGainers,
    required this.topLosers,
  });

  factory MarketStats.fromJson(Map<String, dynamic> j) {
    List<Coin> coins(String key) => ((j[key] as List?) ?? const [])
        .map((e) => Coin.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();

    return MarketStats(
      source: (j['source'] as String?) ?? 'unknown',
      global: GlobalStats.fromJson(Map<String, dynamic>.from(j['global'] as Map)),
      topGainers: coins('topGainers'),
      topLosers: coins('topLosers'),
    );
  }
}
