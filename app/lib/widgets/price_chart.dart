import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/chart_point.dart';
import '../utils/app_colors.dart';
import '../utils/app_theme.dart';
import '../utils/formatters.dart';

/// Interactive line chart: touch / drag to see the price and date at that point.
class PriceChart extends StatelessWidget {
  const PriceChart({super.key, required this.points, required this.days});

  final List<ChartPoint> points;
  final int days;

  @override
  Widget build(BuildContext context) {
    if (points.length < 2) {
      return const SizedBox(
        height: 240,
        child: Center(child: Text('Not enough chart data')),
      );
    }

    final prices = points.map((p) => p.price);
    final minPrice = prices.reduce(math.min);
    final maxPrice = prices.reduce(math.max);
    final range = maxPrice - minPrice;
    final pad = range == 0
        ? (maxPrice.abs() * 0.01 == 0 ? 1.0 : maxPrice.abs() * 0.01)
        : range * 0.1;

    // Green if the price ended higher than it started, red otherwise.
    final color = points.last.price >= points.first.price ? kGain : kLoss;

    // x = index of the point (0..n-1); labels and tooltips look up the real time.
    final spots = <FlSpot>[
      for (var i = 0; i < points.length; i++)
        FlSpot(i.toDouble(), points[i].price),
    ];
    final lastIndex = (points.length - 1).toDouble();

    final DateFormat labelFormat = days == 1
        ? DateFormat('HH:mm')
        : (days >= 365 ? DateFormat('MMM yy') : DateFormat('d MMM'));
    final DateFormat tooltipFormat =
    days <= 30 ? DateFormat('d MMM yyyy, HH:mm') : DateFormat('d MMM yyyy');

    int indexOf(double x) => x.round().clamp(0, points.length - 1).toInt();

    return SizedBox(
      height: 240,
      child: Padding(
        padding: const EdgeInsets.only(left: 4, right: 12, top: 8),
        child: LineChart(
          LineChartData(
            minX: 0,
            maxX: lastIndex,
            minY: minPrice - pad,
            maxY: maxPrice + pad,
            gridData: FlGridData(
              show: true,
              drawVerticalLine: false,
              horizontalInterval: (maxPrice - minPrice + 2 * pad) / 4,
              getDrawingHorizontalLine: (value) => FlLine(
                color: AppPalette.border.withAlpha(120),
                strokeWidth: 0.6,
              ),
            ),
            borderData: FlBorderData(show: false),
            titlesData: FlTitlesData(
              leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
              rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
              topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 28,
                  interval: lastIndex / 3,
                  getTitlesWidget: (value, meta) => Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      labelFormat.format(points[indexOf(value)].time),
                      style: const TextStyle(
                        fontSize: 10,
                        color: AppPalette.textSecondary,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            lineTouchData: LineTouchData(
              handleBuiltInTouches: true,
              getTouchedSpotIndicator: (barData, spotIndexes) {
                return spotIndexes.map((index) {
                  return TouchedSpotIndicatorData(
                    FlLine(
                      color: color.withAlpha(140),
                      strokeWidth: 1,
                      dashArray: [4, 4],
                    ),
                    FlDotData(show: true),
                  );
                }).toList();
              },
              touchTooltipData: LineTouchTooltipData(
                getTooltipItems: (touchedSpots) => touchedSpots.map((s) {
                  final p = points[indexOf(s.x)];
                  return LineTooltipItem(
                    '${formatPrice(p.price)}\n${tooltipFormat.format(p.time)}',
                    const TextStyle(
                      fontFamily: kFontFamily,
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  );
                }).toList(),
              ),
            ),
            lineBarsData: [
              LineChartBarData(
                spots: spots,
                isCurved: false,
                color: color,
                barWidth: 2.2,
                dotData: FlDotData(show: false),
                belowBarData: BarAreaData(
                  show: true,
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [color.withAlpha(70), color.withAlpha(0)],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
