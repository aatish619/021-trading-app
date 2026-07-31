import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/models/stock.dart';
import '../repository/market_repository.dart';
import 'market_event.dart';
import 'market_state.dart';

class MarketBloc extends Bloc<MarketEvent, MarketState> {
  final MarketRepository _marketRepository;
  StreamSubscription<Stock>? _marketSubscription;

  MarketBloc({required MarketRepository marketRepository})
    : _marketRepository = marketRepository,
      super(MarketInitial()) {
    on<StartMarketFeed>(_onStartMarketFeed);
    on<MarketTickReceived>(_onMarketTickReceived);
  }

  void _onStartMarketFeed(StartMarketFeed event, Emitter<MarketState> emit) {
    emit(MarketLoading());

    // Start the feed in the repository (this is a no-op if already running unless we cancel, but service handles cancel)
    _marketRepository.startFeed(
      stressMode: event.stressMode,
      interval: event.interval,
    );

    // Load initial prices
    final initialPrices = _marketRepository.currentPrices;
    final Map<String, Stock> pricesMap = {
      for (var stock in initialPrices) stock.symbol: stock,
    };

    emit(MarketLoaded(stocks: pricesMap));

    // Listen to ticks
    _marketSubscription?.cancel();
    _marketSubscription = _marketRepository.marketFeedStream.listen((stock) {
      add(MarketTickReceived(stock: stock));
    });
  }

  void _onMarketTickReceived(
    MarketTickReceived event,
    Emitter<MarketState> emit,
  ) {
    if (state is MarketLoaded) {
      final currentState = state as MarketLoaded;

      // Create a new map to ensure immutability and trigger UI update
      final updatedMap = Map<String, Stock>.from(currentState.stocks);
      updatedMap[event.stock.symbol] = event.stock;

      emit(MarketLoaded(stocks: updatedMap));
    }
  }

  @override
  Future<void> close() {
    _marketSubscription?.cancel();
    return super.close();
  }
}
