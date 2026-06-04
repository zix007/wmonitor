import 'dart:math';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/stock.dart';

class StockService {
  final Random _random = Random();
  final String _apiKey = 'd8f39chr01qub7kfmdigd8f39chr01qub7kfmdj0';

  Future<Stock> fetchStockData(String ticker) async {
    final upperTicker = ticker.toUpperCase();

    // 1. Fetch Quote from Finnhub
    final quoteUrl = Uri.parse('https://finnhub.io/api/v1/quote?symbol=$upperTicker&token=$_apiKey');
    final quoteResponse = await http.get(quoteUrl);
    
    if (quoteResponse.statusCode != 200) {
      throw Exception('Failed to load stock quote from Finnhub');
    }
    
    final quoteData = json.decode(quoteResponse.body);
    if (quoteData['c'] == null || quoteData['c'] == 0) {
      throw Exception('Stock not found or missing data');
    }
    
    final currentPrice = (quoteData['c'] as num).toDouble();
    final dailyChangePercent = (quoteData['dp'] as num?)?.toDouble() ?? 0.0;
    
    // 2. Fetch Historical Candles and Company Name from Yahoo Finance
    final yahooUrl = Uri.parse('https://query1.finance.yahoo.com/v8/finance/chart/$upperTicker?range=3mo&interval=1d');
    final yahooResponse = await http.get(yahooUrl, headers: {'User-Agent': 'Mozilla/5.0'});
    
    List<double> history = [];
    double supportPrice = currentPrice * 0.9;
    double resistancePrice = currentPrice * 1.1;
    double rsi = 50.0;
    String name = upperTicker; // Fallback to ticker

    if (yahooResponse.statusCode == 200) {
      final chartData = json.decode(yahooResponse.body);
      final result = chartData['chart']?['result'];
      if (result != null && result.isNotEmpty) {
        
        // Extract real company name
        final meta = result[0]['meta'];
        if (meta != null) {
          name = meta['longName'] ?? meta['shortName'] ?? upperTicker;
        }

        final quotes = result[0]['indicators']?['quote'];
        if (quotes != null && quotes.isNotEmpty) {
          final List<dynamic>? closes = quotes[0]['close'];
          if (closes != null) {
            history = closes.where((e) => e != null).map((e) => (e as num).toDouble()).toList();
            
            if (history.isNotEmpty) {
              supportPrice = history.reduce(min);
              resistancePrice = history.reduce(max);
              rsi = _calculateRSI(history);
            }
          }
        }
      }
    }
    
    // If no history returned, use current price to start
    if (history.isEmpty) {
      history = [currentPrice];
    }
    
    // Generate static mock values for PE/PEG to avoid rate limits
    return Stock(
      name: name,
      ticker: upperTicker,
      currentPrice: currentPrice,
      supportPrice: supportPrice,
      resistancePrice: resistancePrice,
      rsi: rsi,
      history: history,
      peRatio: 15.0 + _random.nextDouble() * 20.0,
      forwardPe: 12.0 + _random.nextDouble() * 18.0,
      pegRatio: 0.5 + _random.nextDouble() * 2.0,
      dailyChangePercent: dailyChangePercent,
      prePostMarketPrice: null, // Finnhub basic quote doesn't explicitly separate pre/post market in free tier
    );
  }

  Future<Stock> getUpdatedStockData(Stock currentStock) async {
    // Only fetch quote to update current price and not exhaust rate limits
    final quoteUrl = Uri.parse('https://finnhub.io/api/v1/quote?symbol=${currentStock.ticker}&token=$_apiKey');
    final quoteResponse = await http.get(quoteUrl);
    
    if (quoteResponse.statusCode != 200) {
       return currentStock; // Silent fail on auto-update
    }

    final quoteData = json.decode(quoteResponse.body);
    if (quoteData['c'] == null || quoteData['c'] == 0) {
       return currentStock;
    }

    final newPrice = (quoteData['c'] as num).toDouble();
    final newDailyChange = (quoteData['dp'] as num?)?.toDouble() ?? 0.0;
    
    List<double> newHistory = List.from(currentStock.history);
    // Replace the last data point if it's the same day, otherwise just append it.
    // For simplicity, we just add it to history to show live changes, and trim if it gets too long.
    newHistory.add(newPrice);
    if (newHistory.length > 100) {
      newHistory.removeAt(0);
    }

    return currentStock.copyWith(
      currentPrice: newPrice,
      dailyChangePercent: newDailyChange,
      history: newHistory,
      rsi: _calculateRSI(newHistory),
    );
  }

  double _calculateRSI(List<double> history, {int period = 14}) {
    if (history.length <= period) return 50.0;
    
    double gains = 0.0;
    double losses = 0.0;
    
    for (int i = 1; i <= period; i++) {
      double change = history[i] - history[i - 1];
      if (change >= 0) gains += change;
      else losses -= change; // keep positive
    }
    
    double avgGain = gains / period;
    double avgLoss = losses / period;
    
    for (int i = period + 1; i < history.length; i++) {
      double change = history[i] - history[i - 1];
      double gain = change >= 0 ? change : 0.0;
      double loss = change < 0 ? -change : 0.0;
      
      avgGain = ((avgGain * (period - 1)) + gain) / period;
      avgLoss = ((avgLoss * (period - 1)) + loss) / period;
    }
    
    if (avgLoss == 0) return 100.0;
    double rs = avgGain / avgLoss;
    return 100.0 - (100.0 / (1.0 + rs));
  }
}
