import 'package:equatable/equatable.dart';

abstract class PortfolioEvent extends Equatable {
  const PortfolioEvent();

  @override
  List<Object?> get props => [];
}

class LoadPortfolio extends PortfolioEvent {}

class PlaceOrder extends PortfolioEvent {
  final String symbol;
  final String side;
  final int quantity;
  final String executionPrice;

  const PlaceOrder({
    required this.symbol,
    required this.side,
    required this.quantity,
    required this.executionPrice,
  });

  @override
  List<Object?> get props => [symbol, side, quantity, executionPrice];
}
