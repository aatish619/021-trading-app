import 'package:equatable/equatable.dart';
import '../../../core/models/stock.dart';

abstract class MarketState extends Equatable {
  const MarketState();

  @override
  List<Object?> get props => [];
}

class MarketInitial extends MarketState {}

class MarketLoading extends MarketState {}

class MarketLoaded extends MarketState {
  final Map<String, Stock> stocks;

  const MarketLoaded({required this.stocks});

  @override
  List<Object?> get props => [stocks];
}

class MarketError extends MarketState {
  final String message;

  const MarketError({required this.message});

  @override
  List<Object?> get props => [message];
}
