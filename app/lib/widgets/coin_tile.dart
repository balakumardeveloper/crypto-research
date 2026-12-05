import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../models/coin.dart';
import '../utils/app_colors.dart';
import '../utils/app_theme.dart';
import '../utils/formatters.dart';
import 'change_pill.dart';
import 'sparkline.dart';

class CoinAvatar extends StatelessWidget {
  const CoinAvatar({super.key, required this.coin, this.size = 36});

  final Coin coin;
  final double size;

  @override
  Widget build(BuildContext context) {
    final fallback = CircleAvatar(
      radius: size / 2,
      backgroundColor: AppPalette.surfaceHigh,
      child: Text(
        coin.symbol.isEmpty ? '?' : coin.symbol[0],
        style: const TextStyle(
          color: AppPalette.textPrimary,
          fontWeight: FontWeight.w700,
        ),
      ),
    );

    final url = coin.image;
    if (url == null || url.isEmpty) return fallback;

    return ClipOval(
      child: CachedNetworkImage(
        imageUrl: url,
        width: size,
        height: size,
        fit: BoxFit.cover,
        placeholder: (_, __) => SizedBox(width: size, height: size),
        errorWidget: (_, __, ___) => fallback,
      ),
    );
  }
}

/// One row of the coin list:
/// logo | name, rank, symbol, market cap | 7d sparkline | price, 24h change
class CoinTile extends StatelessWidget {
  const CoinTile({super.key, required this.coin, this.onTap});

  final Coin coin;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    // Sparkline colour follows the 7-day trend; the pill shows the 24h change.
    final spark = coin.sparkline;
    final up = spark.length >= 2
        ? spark.last >= spark.first
        : (coin.change24h ?? 0) >= 0;

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            CoinAvatar(coin: coin, size: 40),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    coin.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      if (coin.marketCapRank != null) ...[
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 5, vertical: 1),
                          decoration: BoxDecoration(
                            color: AppPalette.surfaceHigh,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            '#${coin.marketCapRank}',
                            style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              color: AppPalette.textSecondary,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                      ],
                      Flexible(
                        child: Text(
                          '${coin.symbol} · ${formatCompactUsd(coin.marketCap)}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppPalette.textSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Sparkline(
              values: spark,
              color: up ? kGain : kLoss,
              width: 60,
              height: 30,
            ),
            const SizedBox(width: 14),
            SizedBox(
              width: 96,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerRight,
                    child: Text(
                      formatPrice(coin.price),
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        fontFeatures: kTabularFigures,
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  ChangePill(value: coin.change24h),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
