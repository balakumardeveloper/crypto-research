class ChartPoint {
  final DateTime time;
  final double price;

  const ChartPoint(this.time, this.price);

  /// Backend sends each point as [timestampMs, price].
  factory ChartPoint.fromJson(List<dynamic> j) => ChartPoint(
    DateTime.fromMillisecondsSinceEpoch((j[0] as num).toInt()),
    (j[1] as num).toDouble(),
  );
}
