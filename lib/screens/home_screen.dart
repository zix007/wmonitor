import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../models/stock.dart';
import '../providers/stock_provider.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _tickerController = TextEditingController();
  String? _expandedStockTicker;

  @override
  void dispose() {
    _tickerController.dispose();
    super.dispose();
  }

  void _addStock() {
    final ticker = _tickerController.text;
    if (ticker.isNotEmpty) {
      context.read<StockProvider>().addStock(ticker);
      _tickerController.clear();
      FocusScope.of(context).unfocus(); // Close keyboard
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('US Stock Tracker'),
      ),
      body: Column(
        children: [
          _buildAddStockSection(),
          _buildErrorMessage(),
          Expanded(
            child: _buildStockList(),
          ),
        ],
      ),
    );
  }

  Widget _buildAddStockSection() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _tickerController,
              decoration: const InputDecoration(
                hintText: 'Enter Ticker (e.g., AAPL)',
                border: OutlineInputBorder(),
                isDense: true,
              ),
              textCapitalization: TextCapitalization.characters,
              onSubmitted: (_) => _addStock(),
            ),
          ),
          const SizedBox(width: 16),
          ElevatedButton(
            onPressed: _addStock,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.deepOrange,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            ),
            child: const Text(
              'Add',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorMessage() {
    return Consumer<StockProvider>(
      builder: (context, provider, child) {
        if (provider.errorMessage != null) {
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
            child: Text(
              provider.errorMessage!,
              style: const TextStyle(color: Colors.redAccent),
            ),
          );
        }
        return const SizedBox.shrink();
      },
    );
  }

  Widget _buildStockList() {
    return Consumer<StockProvider>(
      builder: (context, provider, child) {
        if (provider.isLoading && provider.stocks.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }

        if (provider.stocks.isEmpty) {
          return const Center(
            child: Text(
              'No stocks added yet.\nType a ticker symbol and press Add.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey),
            ),
          );
        }

        return ReorderableListView.builder(
          padding: const EdgeInsets.all(8.0),
          itemCount: provider.stocks.length,
          onReorder: (oldIndex, newIndex) {
            provider.reorderStocks(oldIndex, newIndex);
          },
          itemBuilder: (context, index) {
            final stock = provider.stocks[index];
            final isEven = index % 2 == 0;
            final cardColor = isEven ? const Color(0xFF1E1E1E) : const Color(0xFF2A2A2A);

            return Card(
              key: ValueKey(stock.ticker),
              color: cardColor,
              margin: const EdgeInsets.symmetric(vertical: 4.0, horizontal: 8.0),
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: InkWell(
                            onTap: () {
                              setState(() {
                                if (_expandedStockTicker == stock.ticker) {
                                  _expandedStockTicker = null;
                                } else {
                                  _expandedStockTicker = stock.ticker;
                                }
                              });
                            },
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 4.0),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      '${stock.ticker} - ${stock.name}',
                                      style: const TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    '\$${stock.currentPrice.toStringAsFixed(2)}',
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                ],
                              ),
                            ),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete, color: Colors.grey),
                          onPressed: () => provider.removeStock(stock.ticker),
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                        )
                      ],
                    ),
                    if (_expandedStockTicker == stock.ticker) ...[
                      const SizedBox(height: 12),
                      _buildChart(stock.history),
                    ],
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 24,
                      runSpacing: 8,
                      children: [
                        _buildPriceColumn('Support', stock.supportPrice, Colors.greenAccent),
                        _buildPriceColumn('Resistance', stock.resistancePrice, Colors.redAccent),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 16,
                      runSpacing: 8,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Text('RSI: ', style: TextStyle(color: Colors.grey)),
                            Text(
                              stock.rsi.toStringAsFixed(2),
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: _getRsiColor(stock.rsi),
                              ),
                            ),
                          ],
                        ),
                        Text('P/E: ${stock.peRatio.toStringAsFixed(2)}', style: const TextStyle(color: Colors.grey)),
                        Text('Fwd P/E: ${stock.forwardPe.toStringAsFixed(2)}', style: const TextStyle(color: Colors.grey)),
                        Text('PEG: ${stock.pegRatio.toStringAsFixed(2)}', style: const TextStyle(color: Colors.grey)),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Text('Daily Change: ', style: TextStyle(color: Colors.grey)),
                        Icon(
                          stock.dailyChangePercent >= 0 ? Icons.arrow_upward : Icons.arrow_downward,
                          color: stock.dailyChangePercent >= 0 ? Colors.greenAccent : Colors.redAccent,
                          size: 16,
                        ),
                        Text(
                          '${stock.dailyChangePercent.abs().toStringAsFixed(2)}%',
                          style: TextStyle(
                            color: stock.dailyChangePercent >= 0 ? Colors.greenAccent : Colors.redAccent,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildCurrentPriceColumn(Stock stock) {
    final now = DateTime.now();
    final isPreMarket = now.hour < 9 || (now.hour == 9 && now.minute < 30);
    final extLabel = isPreMarket ? 'Pre' : 'Post';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Current', style: TextStyle(color: Colors.grey, fontSize: 12)),
        const SizedBox(height: 4),
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Text(
              '\$${stock.currentPrice.toStringAsFixed(2)}',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
            if (stock.prePostMarketPrice != null) ...[
              const SizedBox(width: 6),
              Text(
                '$extLabel: \$${stock.prePostMarketPrice!.toStringAsFixed(2)}',
                style: const TextStyle(
                  fontSize: 12,
                  color: Colors.grey,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }

  Widget _buildPriceColumn(String label, double price, Color priceColor) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: Colors.grey, fontSize: 12)),
        const SizedBox(height: 4),
        Text(
          '\$${price.toStringAsFixed(2)}',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: priceColor,
          ),
        ),
      ],
    );
  }

  Widget _buildChart(List<double> history) {
    if (history.isEmpty) return const SizedBox.shrink();

    double minY = history.reduce((a, b) => a < b ? a : b);
    double maxY = history.reduce((a, b) => a > b ? a : b);
    double buffer = (maxY - minY) * 0.2;
    if (buffer == 0) buffer = maxY * 0.1; // Ensure buffer if price is flat
    if (buffer == 0) buffer = 1.0;

    List<FlSpot> spots = [];
    for (int i = 0; i < history.length; i++) {
      spots.add(FlSpot(i.toDouble(), history[i]));
    }
    
    // Fallback if there's only 1 data point
    double maxX = (history.length - 1).toDouble();
    if (maxX <= 0) maxX = 1.0;

    return SizedBox(
      height: 150,
      width: double.infinity,
      child: LineChart(
        LineChartData(
          minX: 0,
          maxX: maxX,
          minY: minY - buffer,
          maxY: maxY + buffer,
          lineBarsData: [
            LineChartBarData(
              spots: spots,
              isCurved: true,
              color: Colors.blueAccent,
              barWidth: 2,
              isStrokeCapRound: true,
              dotData: const FlDotData(show: false),
              belowBarData: BarAreaData(
                show: true,
                color: Colors.blueAccent.withOpacity(0.2),
              ),
            ),
          ],
          titlesData: FlTitlesData(
            show: true,
            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (value, meta) {
                  final daysAgo = (history.length - 1) - value.toInt();
                  // Multiply by 1.45 to approximate trading days to calendar days (since markets close on weekends)
                  final date = DateTime.now().subtract(Duration(days: (daysAgo * 1.45).toInt()));
                  final months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
                  
                  // Show label roughly every ~21 trading days (approx 1 month)
                  if (value.toInt() % 21 == 0 || value.toInt() == history.length - 1) {
                    return Padding(
                      padding: const EdgeInsets.only(top: 8.0),
                      child: Text(
                        months[date.month - 1],
                        style: const TextStyle(color: Colors.grey, fontSize: 10),
                      ),
                    );
                  }
                  return const SizedBox.shrink();
                },
                reservedSize: 24,
              ),
            ),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (value, meta) {
                  return Padding(
                    padding: const EdgeInsets.only(right: 4.0),
                    child: Text(
                      '\$${value.toStringAsFixed(1)}',
                      style: const TextStyle(color: Colors.grey, fontSize: 10),
                      textAlign: TextAlign.right,
                    ),
                  );
                },
                reservedSize: 40,
              ),
            ),
          ),
          gridData: const FlGridData(show: false),
          borderData: FlBorderData(show: false),
          lineTouchData: const LineTouchData(enabled: false),
        ),
      ),
    );
  }

  Color _getRsiColor(double rsi) {
    if (rsi >= 70) return Colors.redAccent;
    if (rsi <= 30) return Colors.greenAccent;
    return Colors.white;
  }
}
