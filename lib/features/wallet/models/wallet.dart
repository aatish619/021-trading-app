import 'package:equatable/equatable.dart';
import 'package:hive/hive.dart';

part 'wallet.g.dart';

@HiveType(typeId: 2)
class Wallet extends Equatable {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final int balanceInPaise;

  const Wallet({required this.id, required this.balanceInPaise});

  Wallet copyWith({String? id, int? balanceInPaise}) {
    return Wallet(
      id: id ?? this.id,
      balanceInPaise: balanceInPaise ?? this.balanceInPaise,
    );
  }

  @override
  List<Object?> get props => [id, balanceInPaise];
}
