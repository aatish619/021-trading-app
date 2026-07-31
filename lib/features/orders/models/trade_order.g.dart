// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'trade_order.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class TradeOrderAdapter extends TypeAdapter<TradeOrder> {
  @override
  final int typeId = 3;

  @override
  TradeOrder read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return TradeOrder(
      id: fields[0] as String,
      symbol: fields[1] as String,
      side: fields[2] as String,
      quantity: fields[3] as int,
      executionPrice: fields[4] as String,
      timestamp: fields[5] as DateTime,
    );
  }

  @override
  void write(BinaryWriter writer, TradeOrder obj) {
    writer
      ..writeByte(6)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.symbol)
      ..writeByte(2)
      ..write(obj.side)
      ..writeByte(3)
      ..write(obj.quantity)
      ..writeByte(4)
      ..write(obj.executionPrice)
      ..writeByte(5)
      ..write(obj.timestamp);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TradeOrderAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
