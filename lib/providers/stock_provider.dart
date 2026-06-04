import 'dart:async';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/stock.dart';
import '../services/stock_service.dart';

class StockProvider extends ChangeNotifier {
  final StockService _stockService = StockService();
  
  List<Stock> _stocks = [];
  List<Stock> get stocks => _stocks;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  Timer? _refreshTimer;

  StockProvider() {
    _loadStocks();
    _startPeriodicRefresh();
  }

  Future<void> _loadStocks() async {
    _isLoading = true;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    final savedTickers = prefs.getStringList('saved_stocks') ?? [];

    for (var ticker in savedTickers) {
      try {
        final stock = await _stockService.fetchStockData(ticker);
        _stocks.add(stock);
      } catch (e) {
        debugPrint('Error loading stock $ticker: $e');
      }
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> _saveStocks() async {
    final prefs = await SharedPreferences.getInstance();
    final tickers = _stocks.map((s) => s.ticker).toList();
    await prefs.setStringList('saved_stocks', tickers);
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    super.dispose();
  }

  void _startPeriodicRefresh() {
    _refreshTimer = Timer.periodic(const Duration(seconds: 30), (timer) {
      _refreshAllStocks();
    });
  }

  Future<void> addStock(String ticker) async {
    if (ticker.trim().isEmpty) return;
    
    final upperTicker = ticker.trim().toUpperCase();
    
    // Check for duplicates
    if (_stocks.any((s) => s.ticker == upperTicker)) {
      _errorMessage = 'Stock already in the list';
      notifyListeners();
      return;
    }

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final newStock = await _stockService.fetchStockData(upperTicker);
      _stocks.add(newStock);
      await _saveStocks();
    } catch (e) {
      _errorMessage = 'Failed to fetch stock data';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void removeStock(String ticker) {
    _stocks.removeWhere((s) => s.ticker == ticker);
    _saveStocks();
    notifyListeners();
  }

  void reorderStocks(int oldIndex, int newIndex) {
    if (oldIndex < newIndex) {
      newIndex -= 1;
    }
    final stock = _stocks.removeAt(oldIndex);
    _stocks.insert(newIndex, stock);
    _saveStocks();
    notifyListeners();
  }

  Future<void> _refreshAllStocks() async {
    if (_stocks.isEmpty) return;

    try {
      List<Stock> updatedStocks = [];
      for (var stock in _stocks) {
        final updated = await _stockService.getUpdatedStockData(stock);
        updatedStocks.add(updated);
      }
      _stocks = updatedStocks;
      notifyListeners();
    } catch (e) {
      debugPrint('Error refreshing stocks: $e');
    }
  }
}
