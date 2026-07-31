import 'package:get_it/get_it.dart';
import '../services/market_feed_service.dart';
import '../../features/market/repository/market_repository.dart';
import '../../features/market/bloc/market_bloc.dart';
import '../../features/watchlist/repository/watchlist_repository.dart';
import '../../features/watchlist/bloc/watchlist_bloc.dart';
import '../../features/wallet/repository/wallet_repository.dart';
import '../../features/holdings/repository/portfolio_repository.dart';
import '../../features/holdings/bloc/portfolio_bloc.dart';

final GetIt locator = GetIt.instance;

Future<void> setupLocator() async {
  // Services
  locator.registerLazySingleton<MarketFeedService>(() => MarketFeedService());

  // Repositories
  locator.registerLazySingleton<MarketRepository>(
    () => MarketRepository(marketFeedService: locator<MarketFeedService>()),
  );

  final watchlistRepository = WatchlistRepository();
  await watchlistRepository.init();
  locator.registerLazySingleton<WatchlistRepository>(() => watchlistRepository);

  final walletRepository = WalletRepository();
  await walletRepository.init();
  locator.registerLazySingleton<WalletRepository>(() => walletRepository);

  final portfolioRepository = PortfolioRepository();
  await portfolioRepository.init();
  locator.registerLazySingleton<PortfolioRepository>(() => portfolioRepository);

  // Blocs
  locator.registerFactory<MarketBloc>(
    () => MarketBloc(marketRepository: locator<MarketRepository>()),
  );

  locator.registerFactory<WatchlistBloc>(
    () => WatchlistBloc(repository: locator<WatchlistRepository>()),
  );

  locator.registerFactory<PortfolioBloc>(
    () => PortfolioBloc(
      walletRepository: locator<WalletRepository>(),
      portfolioRepository: locator<PortfolioRepository>(),
    ),
  );
}
