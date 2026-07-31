import 'package:equatable/equatable.dart';
import '../../orders/models/trade_order.dart';
import '../models/holding.dart';

abstract class PortfolioState extends Equatable {
  const PortfolioState();

  @override
  List<Object?> get props => [];
}

class PortfolioInitial extends PortfolioState {}

class PortfolioLoading extends PortfolioState {}

class PortfolioLoaded extends PortfolioState {
  final int walletBalanceInPaise;
  final List<Holding> holdings;
  final List<TradeOrder> orders;

  const PortfolioLoaded({
    required this.walletBalanceInPaise,
    required this.holdings,
    required this.orders,
  });

  PortfolioLoaded copyWith({
    int? walletBalanceInPaise,
    List<Holding>? holdings,
    List<TradeOrder>? orders,
  }) {
    return PortfolioLoaded(
      walletBalanceInPaise: walletBalanceInPaise ?? this.walletBalanceInPaise,
      holdings: holdings ?? this.holdings,
      orders: orders ?? this.orders,
    );
  }

  @override
  List<Object?> get props => [walletBalanceInPaise, holdings, orders];
}

class PortfolioError extends PortfolioState {
  final String message;

  const PortfolioError(this.message);

  @override
  List<Object?> get props => [message];
}

class OrderSuccess extends PortfolioLoaded {
  final String orderMessage;

  const OrderSuccess({
    required super.walletBalanceInPaise,
    required super.holdings,
    required super.orders,
    required this.orderMessage,
  });
}
