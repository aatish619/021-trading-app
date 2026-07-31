import 'package:hive/hive.dart';
import '../../orders/models/trade_order.dart';
import '../models/holding.dart';

class PortfolioRepository {
  static const String ordersBoxName = 'trade_orders';
  static const String holdingsBoxName = 'holdings';

  late final Box<TradeOrder> _ordersBox;
  late final Box<Holding> _holdingsBox;

  Future<void> init() async {
    _ordersBox = await Hive.openBox<TradeOrder>(ordersBoxName);
    _holdingsBox = await Hive.openBox<Holding>(holdingsBoxName);
  }

  List<TradeOrder> getOrders() => _ordersBox.values.toList();

  List<Holding> getHoldings() => _holdingsBox.values.toList();

  Future<void> saveOrder(TradeOrder order) async {
    await _ordersBox.put(order.id, order);
  }

  Future<void> saveHolding(Holding holding) async {
    await _holdingsBox.put(holding.symbol, holding);
  }

  Future<void> deleteHolding(String symbol) async {
    await _holdingsBox.delete(symbol);
  }
}
