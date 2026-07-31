import 'dart:async';
import 'dart:math';
import 'package:decimal/decimal.dart';
import '../models/stock.dart';

class MarketFeedService {
  final StreamController<Stock> _feedController =
      StreamController<Stock>.broadcast();
  Timer? _timer;
  final Random _random = Random();

  // Single source of truth for the latest prices.
  final Map<String, Stock> _currentPrices = {};

  MarketFeedService() {
    _initializeStocks();
  }

  Stream<Stock> get feedStream => _feedController.stream;

  List<Stock> get currentPrices => _currentPrices.values.toList();

  Stock? getStock(String symbol) => _currentPrices[symbol];

  void _initializeStocks() {
    final initialData = {
      'RELIANCE': '2500.00',
      'TCS': '3800.00',
      'INFY': '1400.00',
      'HDFCBANK': '1600.00',
      'ICICIBANK': '1000.00',
      'SBIN': '600.00',
      'ITC': '450.00',
      'LT': '3200.00',
      'BHARTIARTL': '1100.00',
      'AXISBANK': '1050.00',
    };

    for (var entry in initialData.entries) {
      final initialPrice = Decimal.parse(entry.value);
      _currentPrices[entry.key] = Stock(
        symbol: entry.key,
        ltp: initialPrice,
        previousClose: initialPrice,
      );
    }
  }

  void startFeed({
    Duration interval = const Duration(milliseconds: 500),
    bool stressMode = false,
  }) {
    _timer?.cancel();

    // In stress mode, we emit ticks more frequently (e.g., 50+ ticks overall/sec)
    final actualInterval = stressMode
        ? const Duration(milliseconds: 20)
        : interval;

    _timer = Timer.periodic(actualInterval, (timer) {
      _generateTick();
    });
  }

  void stopFeed() {
    _timer?.cancel();
  }

  void _generateTick() {
    final symbols = _currentPrices.keys.toList();
    final randomSymbol = symbols[_random.nextInt(symbols.length)];

    final currentStock = _currentPrices[randomSymbol]!;

    // Generate a realistic small movement between -0.5% and +0.5% with a slight positive drift
    final movementPercent = ((_random.nextDouble() - 0.5) + 0.05) / 100.0;

    // Calculate new price
    final currentPriceDouble = currentStock.ltp.toDouble();
    final newPriceDouble =
        currentPriceDouble + (currentPriceDouble * movementPercent);

    // Round to 2 decimal places and parse to Decimal
    final newLtp = Decimal.parse(newPriceDouble.toStringAsFixed(2));

    // We do not change the previous close.
    final updatedStock = currentStock.copyWith(ltp: newLtp);

    // Update map
    _currentPrices[randomSymbol] = updatedStock;

    // Broadcast tick
    _feedController.add(updatedStock);
  }

  void dispose() {
    _timer?.cancel();
    _feedController.close();
  }
}
