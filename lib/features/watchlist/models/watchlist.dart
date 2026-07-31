import 'package:equatable/equatable.dart';
import 'package:hive/hive.dart';

part 'watchlist.g.dart';

@HiveType(typeId: 1)
class Watchlist extends Equatable {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String name;

  @HiveField(2)
  final List<String> symbols;

  const Watchlist({
    required this.id,
    required this.name,
    this.symbols = const [],
  });

  Watchlist copyWith({String? id, String? name, List<String>? symbols}) {
    return Watchlist(
      id: id ?? this.id,
      name: name ?? this.name,
      symbols: symbols ?? this.symbols,
    );
  }

  @override
  List<Object?> get props => [id, name, symbols];
}
