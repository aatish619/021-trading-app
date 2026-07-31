import 'package:go_router/go_router.dart';
import 'package:flutter/material.dart';
import '../../core/widgets/main_scaffold.dart';
import '../../features/watchlist/pages/add_stock_page.dart';
import '../../features/watchlist/models/watchlist.dart';
import '../../features/orders/pages/order_confirmation_page.dart';

final GlobalKey<NavigatorState> rootNavigatorKey = GlobalKey<NavigatorState>();

final GoRouter appRouter = GoRouter(
  navigatorKey: rootNavigatorKey,
  initialLocation: '/',
  routes: [
    GoRoute(
      path: '/',
      pageBuilder: (context, state) =>
          const NoTransitionPage(child: MainScaffold()),
    ),
    GoRoute(
      path: '/add-stock',
      parentNavigatorKey: rootNavigatorKey,
      builder: (context, state) {
        final watchlist = state.extra as Watchlist;
        return AddStockPage(watchlist: watchlist);
      },
    ),
    GoRoute(
      path: '/order-confirmation',
      parentNavigatorKey: rootNavigatorKey,
      builder: (context, state) {
        final data = state.extra as Map<String, dynamic>;
        return OrderConfirmationPage(
          symbol: data['symbol'] as String,
          side: data['side'] as String,
          quantity: data['quantity'] as int,
          executionPrice: data['executionPrice'] as String,
          orderMessage: data['orderMessage'] as String,
        );
      },
    ),
  ],
);
