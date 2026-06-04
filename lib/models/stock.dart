class Stock {
  final String name;
  final String ticker;
  final double currentPrice;
  final double supportPrice;
  final double resistancePrice;
  final double rsi;
  final List<double> history;
  final double peRatio;
  final double forwardPe;
  final double pegRatio;
  final double dailyChangePercent;
  final double? prePostMarketPrice;

  Stock({
    required this.name,
    required this.ticker,
    required this.currentPrice,
    required this.supportPrice,
    required this.resistancePrice,
    required this.rsi,
    required this.history,
    required this.peRatio,
    required this.forwardPe,
    required this.pegRatio,
    required this.dailyChangePercent,
    this.prePostMarketPrice,
  });

  Stock copyWith({
    String? name,
    String? ticker,
    double? currentPrice,
    double? supportPrice,
    double? resistancePrice,
    double? rsi,
    List<double>? history,
    double? peRatio,
    double? forwardPe,
    double? pegRatio,
    double? dailyChangePercent,
    double? prePostMarketPrice,
  }) {
    return Stock(
      name: name ?? this.name,
      ticker: ticker ?? this.ticker,
      currentPrice: currentPrice ?? this.currentPrice,
      supportPrice: supportPrice ?? this.supportPrice,
      resistancePrice: resistancePrice ?? this.resistancePrice,
      rsi: rsi ?? this.rsi,
      history: history ?? this.history,
      peRatio: peRatio ?? this.peRatio,
      forwardPe: forwardPe ?? this.forwardPe,
      pegRatio: pegRatio ?? this.pegRatio,
      dailyChangePercent: dailyChangePercent ?? this.dailyChangePercent,
      prePostMarketPrice: prePostMarketPrice ?? this.prePostMarketPrice,
    );
  }
}
