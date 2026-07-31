import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'core/di/service_locator.dart';
import 'core/routing/app_router.dart';
import 'core/theme/app_theme.dart';
import 'features/market/bloc/market_bloc.dart';
import 'features/market/bloc/market_event.dart';
import 'features/watchlist/bloc/watchlist_bloc.dart';
import 'features/watchlist/bloc/watchlist_event.dart';
import 'features/watchlist/models/watchlist.dart';
import 'features/wallet/models/wallet.dart';
import 'features/orders/models/trade_order.dart';
import 'features/holdings/models/holding.dart';
import 'features/holdings/bloc/portfolio_bloc.dart';
import 'features/holdings/bloc/portfolio_event.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Hive for local persistence
  await Hive.initFlutter();
  Hive.registerAdapter(WatchlistAdapter());
  Hive.registerAdapter(WalletAdapter());
  Hive.registerAdapter(TradeOrderAdapter());
  Hive.registerAdapter(HoldingAdapter());

  // Setup Dependency Injection
  await setupLocator();

  runApp(const FinTradeApp());
}

class FinTradeApp extends StatelessWidget {
  const FinTradeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<MarketBloc>(
          create: (context) =>
              locator<MarketBloc>()
                ..add(const StartMarketFeed(stressMode: false)),
        ),
        BlocProvider<WatchlistBloc>(
          create: (context) => locator<WatchlistBloc>()..add(LoadWatchlists()),
        ),
        BlocProvider<PortfolioBloc>(
          create: (context) => locator<PortfolioBloc>()..add(LoadPortfolio()),
        ),
      ],
      child: MaterialApp.router(
        title: 'FinTrade',
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: ThemeMode.system,
        routerConfig: appRouter,
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}
