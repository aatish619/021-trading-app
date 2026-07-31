import 'package:hive/hive.dart';
import '../models/wallet.dart';

class WalletRepository {
  static const String boxName = 'wallet';
  late final Box<Wallet> _box;

  Future<void> init() async {
    _box = await Hive.openBox<Wallet>(boxName);

    if (_box.isEmpty) {
      // Initialize with ₹1,00,000 (100,000 * 100 paise)
      await updateBalance(10000000);
    }
  }

  int get balanceInPaise {
    final wallet = _box.get('my_wallet');
    return wallet?.balanceInPaise ?? 0;
  }

  Future<void> updateBalance(int newBalance) async {
    await _box.put(
      'my_wallet',
      Wallet(id: 'my_wallet', balanceInPaise: newBalance),
    );
  }
}
