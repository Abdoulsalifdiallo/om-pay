import '../models/user.dart';
import '../services/storage_service.dart';

/// Accès aux données utilisateur. Implémentation mock en mémoire,
/// remplaçable par un appel API réel sans changer les consommateurs.
class UserRepository {
  UserRepository(this._storage);

  final StorageService _storage;

  static const _seedUser = User(
    id: 'u-1',
    firstName: 'Birane',
    lastName: 'Baila Wane',
    phone: '777669595',
    countryCode: '+221',
    pinCode: mockPin,
    balance: 125430,
  );

  Future<User> getCurrentUser() async {
    final persistedBalance = await _storage.readBalance();
    if (persistedBalance != null) {
      return _seedUser.copyWith(balance: persistedBalance);
    }
    return _seedUser;
  }

  Future<void> updateBalance(double balance) async {
    await _storage.writeBalance(balance);
  }
}
