import '../../../core/models/stock.dart';
import '../../../core/services/market_feed_service.dart';

class MarketRepository {
  final MarketFeedService _marketFeedService;

  MarketRepository({required MarketFeedService marketFeedService})
    : _marketFeedService = marketFeedService;

  Stream<Stock> get marketFeedStream => _marketFeedService.feedStream;

  List<Stock> get currentPrices => _marketFeedService.currentPrices;

  Stock? getStock(String symbol) => _marketFeedService.getStock(symbol);

  void startFeed({
    bool stressMode = false,
    Duration interval = const Duration(milliseconds: 500),
  }) {
    _marketFeedService.startFeed(stressMode: stressMode, interval: interval);
  }

  void stopFeed() {
    _marketFeedService.stopFeed();
  }
}
