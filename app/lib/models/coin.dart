double? _toDouble(dynamic v) => v is num ? v.toDouble() : null;

class Coin {
  final String id;
  final String symbol;
  final String name;
  final String? image;
  final double price;
  final double? marketCap;
  final int? marketCapRank;
  final double? volume;
  final double? high24h;
  final double? low24h;
  final double? change24h;
  final double? circulatingSupply;
  final double? totalSupply;
  final double? maxSupply;
  final List<double> sparkline;

  // Only filled by the coin detail endpoint
  final String? description;
  final String? homepage;
  final double? ath;
  final double? atl;
  final double? change7d;
  final double? change30d;

  const Coin({
    required this.id,
    required this.symbol,
    required this.name,
    required this.price,
    this.image,
    this.marketCap,
    this.marketCapRank,
    this.volume,
    this.high24h,
    this.low24h,
    this.change24h,
    this.circulatingSupply,
    this.totalSupply,
    this.maxSupply,
    this.sparkline = const [],
    this.description,
    this.homepage,
    this.ath,
    this.atl,
    this.change7d,
    this.change30d,
  });

  factory Coin.fromJson(Map<String, dynamic> j) {
    return Coin(
      id: j['id'] as String,
      symbol: ((j['symbol'] as String?) ?? '').toUpperCase(),
      name: (j['name'] as String?) ?? '',
      image: j['image'] as String?,
      price: _toDouble(j['price']) ?? 0,
      marketCap: _toDouble(j['marketCap']),
      marketCapRank: (j['marketCapRank'] as num?)?.toInt(),
      volume: _toDouble(j['volume']),
      high24h: _toDouble(j['high24h']),
      low24h: _toDouble(j['low24h']),
      change24h: _toDouble(j['change24h']),
      circulatingSupply: _toDouble(j['circulatingSupply']),
      totalSupply: _toDouble(j['totalSupply']),
      maxSupply: _toDouble(j['maxSupply']),
      sparkline: ((j['sparkline'] as List?) ?? const [])
          .map((e) => (e as num).toDouble())
          .toList(),
      description: j['description'] as String?,
      homepage: j['homepage'] as String?,
      ath: _toDouble(j['ath']),
      atl: _toDouble(j['atl']),
      change7d: _toDouble(j['change7d']),
      change30d: _toDouble(j['change30d']),
    );
  }
}
