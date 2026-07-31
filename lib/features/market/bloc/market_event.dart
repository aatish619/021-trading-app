import 'package:equatable/equatable.dart';
import '../../../core/models/stock.dart';

abstract class MarketEvent extends Equatable {
  const MarketEvent();

  @override
  List<Object?> get props => [];
}

class StartMarketFeed extends MarketEvent {
  final bool stressMode;
  final Duration interval;

  const StartMarketFeed({
    this.stressMode = false,
    this.interval = const Duration(milliseconds: 500),
  });

  @override
  List<Object?> get props => [stressMode, interval];
}

class MarketTickReceived extends MarketEvent {
  final Stock stock;

  const MarketTickReceived({required this.stock});

  @override
  List<Object?> get props => [stock];
}
