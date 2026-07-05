import 'package:flutter/foundation.dart';

import '../data/user_repository.dart';
import '../models/user.dart';
import '../services/storage_service.dart';

const int maxPinAttempts = 3;

/// Source unique de vérité de la session utilisateur (pattern Singleton) :
/// une seule instance est créée puis fournie via [Provider] à la racine de
/// l'application. Toute l'UI observe cette instance (pattern Observer via
/// [ChangeNotifier]) pour réagir aux changements d'état d'authentification.
class AuthController extends ChangeNotifier {
  factory AuthController(StorageService storage, UserRepository userRepository) {
    return _instance ??= AuthController._internal(storage, userRepository);
  }

  AuthController._internal(this._storage, this._userRepository);

  static AuthController? _instance;

  final StorageService _storage;
  final UserRepository _userRepository;

  User? _user;
  bool _isAuthenticated = false;
  bool _isReady = false;
  int _remainingAttempts = maxPinAttempts;

  User? get currentUser => _user;
  bool get isAuthenticated => _isAuthenticated;
  bool get isReady => _isReady;
  int get remainingAttempts => _remainingAttempts;
  bool get attemptsExceeded => _remainingAttempts <= 0;

  Future<void> bootstrap() async {
    final active = await _storage.readSessionActive();
    if (active) {
      _user = await _userRepository.getCurrentUser();
      _isAuthenticated = true;
    }
    _isReady = true;
    notifyListeners();
  }

  Future<void> prepareLogin() async {
    _user = await _userRepository.getCurrentUser();
    _remainingAttempts = maxPinAttempts;
  }

  Future<bool> verifyPin(String pin) async {
    _user ??= await _userRepository.getCurrentUser();
    if (pin == _user!.pinCode) {
      _isAuthenticated = true;
      _remainingAttempts = maxPinAttempts;
      await _storage.writeSessionActive(true);
      notifyListeners();
      return true;
    }
    _remainingAttempts--;
    notifyListeners();
    return false;
  }

  void updateUser(User user) {
    _user = user;
    notifyListeners();
  }

  Future<void> logout() async {
    _isAuthenticated = false;
    _user = null;
    _remainingAttempts = maxPinAttempts;
    await _storage.clearSession();
    notifyListeners();
  }
}
