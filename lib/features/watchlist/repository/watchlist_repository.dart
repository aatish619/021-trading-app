import 'package:hive/hive.dart';
import '../models/watchlist.dart';

class WatchlistRepository {
  static const String boxName = 'watchlists';
  late final Box<Watchlist> _box;

  Future<void> init() async {
    _box = await Hive.openBox<Watchlist>(boxName);

    // Seed initial watchlist if empty
    if (_box.isEmpty) {
      await saveWatchlist(
        const Watchlist(
          id: 'default_1',
          name: 'My First Watchlist',
          symbols: ['RELIANCE', 'TCS', 'INFY'],
        ),
      );
    }
  }

  List<Watchlist> getWatchlists() {
    return _box.values.toList();
  }

  Future<void> saveWatchlist(Watchlist watchlist) async {
    await _box.put(watchlist.id, watchlist);
  }

  Future<void> deleteWatchlist(String id) async {
    await _box.delete(id);
  }
}
