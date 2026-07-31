import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';
import 'package:decimal/decimal.dart';
import '../../wallet/repository/wallet_repository.dart';
import '../repository/portfolio_repository.dart';
import '../../orders/models/trade_order.dart';
import '../models/holding.dart';
import 'portfolio_event.dart';
import 'portfolio_state.dart';

class PortfolioBloc extends Bloc<PortfolioEvent, PortfolioState> {
  final WalletRepository _walletRepository;
  final PortfolioRepository _portfolioRepository;
  final Uuid _uuid = const Uuid();

  PortfolioBloc({
    required WalletRepository walletRepository,
    required PortfolioRepository portfolioRepository,
  }) : _walletRepository = walletRepository,
       _portfolioRepository = portfolioRepository,
       super(PortfolioInitial()) {
    on<LoadPortfolio>(_onLoadPortfolio);
    on<PlaceOrder>(_onPlaceOrder);
  }

  Future<void> _onLoadPortfolio(
    LoadPortfolio event,
    Emitter<PortfolioState> emit,
  ) async {
    emit(PortfolioLoading());
    try {
      final balance = _walletRepository.balanceInPaise;
      final holdings = _portfolioRepository.getHoldings();
      final orders = _portfolioRepository.getOrders();

      emit(
        PortfolioLoaded(
          walletBalanceInPaise: balance,
          holdings: holdings,
          orders: orders,
        ),
      );
    } catch (e) {
      emit(PortfolioError(e.toString()));
    }
  }

  Future<void> _onPlaceOrder(
    PlaceOrder event,
    Emitter<PortfolioState> emit,
  ) async {
    if (state is! PortfolioLoaded) return;

    final currentState = state as PortfolioLoaded;
    int currentBalance = currentState.walletBalanceInPaise;

    // Parse execution price
    final price = Decimal.parse(event.executionPrice);
    final valueInPaise =
        (price * Decimal.fromInt(event.quantity) * Decimal.fromInt(100))
            .toBigInt()
            .toInt();

    try {
      if (event.side == 'BUY') {
        if (currentBalance < valueInPaise) {
          emit(const PortfolioError('Insufficient funds'));
          emit(currentState); // Restore state
          return;
        }
        currentBalance -= valueInPaise;
      } else if (event.side == 'SELL') {
        final holdingIndex = currentState.holdings.indexWhere(
          (h) => h.symbol == event.symbol,
        );
        if (holdingIndex == -1 ||
            currentState.holdings[holdingIndex].quantity < event.quantity) {
          emit(const PortfolioError('Insufficient holdings to sell'));
          emit(currentState); // Restore state
          return;
        }
        currentBalance += valueInPaise;
      }

      // 1. Update Wallet
      await _walletRepository.updateBalance(currentBalance);

      // 2. Save Order
      final order = TradeOrder(
        id: _uuid.v4(),
        symbol: event.symbol,
        side: event.side,
        quantity: event.quantity,
        executionPrice: event.executionPrice,
        timestamp: DateTime.now(),
      );
      await _portfolioRepository.saveOrder(order);

      // 3. Update Holdings
      final holdings = List<Holding>.from(currentState.holdings);
      final index = holdings.indexWhere((h) => h.symbol == event.symbol);

      if (event.side == 'BUY') {
        if (index == -1) {
          final newHolding = Holding(
            symbol: event.symbol,
            quantity: event.quantity,
            averagePrice: event.executionPrice,
          );
          await _portfolioRepository.saveHolding(newHolding);
          holdings.add(newHolding);
        } else {
          final existing = holdings[index];
          final totalQty = existing.quantity + event.quantity;

          final existingTotal =
              Decimal.parse(existing.averagePrice) *
              Decimal.fromInt(existing.quantity);
          final newTotal = price * Decimal.fromInt(event.quantity);
          final newAvg = (existingTotal + newTotal) / Decimal.fromInt(totalQty);

          final updated = existing.copyWith(
            quantity: totalQty,
            averagePrice: newAvg.toDouble().toStringAsFixed(2),
          );
          await _portfolioRepository.saveHolding(updated);
          holdings[index] = updated;
        }
      } else if (event.side == 'SELL') {
        final existing = holdings[index];
        final remainingQty = existing.quantity - event.quantity;

        if (remainingQty == 0) {
          await _portfolioRepository.deleteHolding(event.symbol);
          holdings.removeAt(index);
        } else {
          final updated = existing.copyWith(quantity: remainingQty);
          await _portfolioRepository.saveHolding(updated);
          holdings[index] = updated;
        }
      }

      final orders = List<TradeOrder>.from(currentState.orders)
        ..insert(0, order);

      // Successfully processed
      emit(
        OrderSuccess(
          walletBalanceInPaise: currentBalance,
          holdings: holdings,
          orders: orders,
          orderMessage:
              '${event.side} ${event.quantity} ${event.symbol} @ ₹${event.executionPrice}',
        ),
      );

      // Revert back to plain PortfolioLoaded (to dismiss success state if needed)
      emit(
        PortfolioLoaded(
          walletBalanceInPaise: currentBalance,
          holdings: holdings,
          orders: orders,
        ),
      );
    } catch (e) {
      emit(PortfolioError('Failed to process order: $e'));
      emit(currentState);
    }
  }
}
