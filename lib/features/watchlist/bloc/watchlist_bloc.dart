import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';
import '../models/watchlist.dart';
import '../repository/watchlist_repository.dart';
import 'watchlist_event.dart';
import 'watchlist_state.dart';

class WatchlistBloc extends Bloc<WatchlistEvent, WatchlistState> {
  final WatchlistRepository _repository;
  final Uuid _uuid = const Uuid();

  WatchlistBloc({required WatchlistRepository repository})
    : _repository = repository,
      super(WatchlistInitial()) {
    on<LoadWatchlists>(_onLoadWatchlists);
    on<CreateWatchlist>(_onCreateWatchlist);
    on<RenameWatchlist>(_onRenameWatchlist);
    on<DeleteWatchlist>(_onDeleteWatchlist);
    on<AddStockToWatchlist>(_onAddStockToWatchlist);
    on<RemoveStockFromWatchlist>(_onRemoveStockFromWatchlist);
    on<ReorderStocks>(_onReorderStocks);
    on<SelectWatchlist>(_onSelectWatchlist);
  }

  Future<void> _onLoadWatchlists(
    LoadWatchlists event,
    Emitter<WatchlistState> emit,
  ) async {
    emit(WatchlistLoading());
    try {
      final watchlists = _repository.getWatchlists();
      emit(WatchlistLoaded(watchlists: watchlists));
    } catch (e) {
      emit(WatchlistError(e.toString()));
    }
  }

  Future<void> _onCreateWatchlist(
    CreateWatchlist event,
    Emitter<WatchlistState> emit,
  ) async {
    if (state is WatchlistLoaded) {
      final currentState = state as WatchlistLoaded;
      final newWatchlist = Watchlist(id: _uuid.v4(), name: event.name);

      await _repository.saveWatchlist(newWatchlist);

      final updatedList = List<Watchlist>.from(currentState.watchlists)
        ..add(newWatchlist);
      emit(
        currentState.copyWith(
          watchlists: updatedList,
          selectedIndex: updatedList.length - 1, // Auto select the new one
        ),
      );
    }
  }

  Future<void> _onRenameWatchlist(
    RenameWatchlist event,
    Emitter<WatchlistState> emit,
  ) async {
    if (state is WatchlistLoaded) {
      final currentState = state as WatchlistLoaded;
      final index = currentState.watchlists.indexWhere((w) => w.id == event.id);

      if (index != -1) {
        final updatedWatchlist = currentState.watchlists[index].copyWith(
          name: event.newName,
        );
        await _repository.saveWatchlist(updatedWatchlist);

        final updatedList = List<Watchlist>.from(currentState.watchlists);
        updatedList[index] = updatedWatchlist;

        emit(currentState.copyWith(watchlists: updatedList));
      }
    }
  }

  Future<void> _onDeleteWatchlist(
    DeleteWatchlist event,
    Emitter<WatchlistState> emit,
  ) async {
    if (state is WatchlistLoaded) {
      final currentState = state as WatchlistLoaded;
      await _repository.deleteWatchlist(event.id);

      final updatedList = currentState.watchlists
          .where((w) => w.id != event.id)
          .toList();

      int newIndex = currentState.selectedIndex;
      if (newIndex >= updatedList.length) {
        newIndex = updatedList.length - 1;
      }

      emit(
        currentState.copyWith(
          watchlists: updatedList,
          selectedIndex: newIndex >= 0 ? newIndex : 0,
        ),
      );
    }
  }

  Future<void> _onAddStockToWatchlist(
    AddStockToWatchlist event,
    Emitter<WatchlistState> emit,
  ) async {
    if (state is WatchlistLoaded) {
      final currentState = state as WatchlistLoaded;
      final index = currentState.watchlists.indexWhere(
        (w) => w.id == event.watchlistId,
      );

      if (index != -1) {
        final currentWatchlist = currentState.watchlists[index];
        if (!currentWatchlist.symbols.contains(event.symbol)) {
          final updatedSymbols = List<String>.from(currentWatchlist.symbols)
            ..add(event.symbol);
          final updatedWatchlist = currentWatchlist.copyWith(
            symbols: updatedSymbols,
          );

          await _repository.saveWatchlist(updatedWatchlist);

          final updatedList = List<Watchlist>.from(currentState.watchlists);
          updatedList[index] = updatedWatchlist;

          emit(currentState.copyWith(watchlists: updatedList));
        }
      }
    }
  }

  Future<void> _onRemoveStockFromWatchlist(
    RemoveStockFromWatchlist event,
    Emitter<WatchlistState> emit,
  ) async {
    if (state is WatchlistLoaded) {
      final currentState = state as WatchlistLoaded;
      final index = currentState.watchlists.indexWhere(
        (w) => w.id == event.watchlistId,
      );

      if (index != -1) {
        final currentWatchlist = currentState.watchlists[index];
        final updatedSymbols = List<String>.from(currentWatchlist.symbols)
          ..remove(event.symbol);
        final updatedWatchlist = currentWatchlist.copyWith(
          symbols: updatedSymbols,
        );

        await _repository.saveWatchlist(updatedWatchlist);

        final updatedList = List<Watchlist>.from(currentState.watchlists);
        updatedList[index] = updatedWatchlist;

        emit(currentState.copyWith(watchlists: updatedList));
      }
    }
  }

  Future<void> _onReorderStocks(
    ReorderStocks event,
    Emitter<WatchlistState> emit,
  ) async {
    if (state is WatchlistLoaded) {
      final currentState = state as WatchlistLoaded;
      final index = currentState.watchlists.indexWhere(
        (w) => w.id == event.watchlistId,
      );

      if (index != -1) {
        final currentWatchlist = currentState.watchlists[index];
        final updatedSymbols = List<String>.from(currentWatchlist.symbols);

        int oldIdx = event.oldIndex;
        int newIdx = event.newIndex;

        if (oldIdx < newIdx) {
          newIdx -= 1;
        }

        final symbol = updatedSymbols.removeAt(oldIdx);
        updatedSymbols.insert(newIdx, symbol);

        final updatedWatchlist = currentWatchlist.copyWith(
          symbols: updatedSymbols,
        );
        await _repository.saveWatchlist(updatedWatchlist);

        final updatedList = List<Watchlist>.from(currentState.watchlists);
        updatedList[index] = updatedWatchlist;

        emit(currentState.copyWith(watchlists: updatedList));
      }
    }
  }

  void _onSelectWatchlist(SelectWatchlist event, Emitter<WatchlistState> emit) {
    if (state is WatchlistLoaded) {
      final currentState = state as WatchlistLoaded;
      emit(currentState.copyWith(selectedIndex: event.index));
    }
  }
}
