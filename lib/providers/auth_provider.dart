import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/user_model.dart';
import '../../data/repositories/auth_repository.dart';

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository();
});

class AuthNotifier extends StateNotifier<UserModel?> {
  final AuthRepository _repository;

  AuthNotifier(this._repository) : super(null) {
    checkSession();
  }

  Future<bool> checkSession() async {
    final hasSession = await _repository.checkActiveSession();
    if (hasSession) {
      state = _repository.currentUser;
      return true;
    }
    return false;
  }

  Future<void> loginWithEmail(String email, String password) async {
    final user = await _repository.loginWithEmail(email, password);
    state = user;
  }

  Future<void> signup({
    required String name,
    required String email,
    required String phone,
    required String password,
    String? companyName,
    String? gstNumber,
  }) async {
    final user = await _repository.signupWithEmail(
      name: name,
      email: email,
      phone: phone,
      password: password,
      companyName: companyName,
      gstNumber: gstNumber,
    );
    state = user;
  }

  Future<void> loginWithPhone(String phone) async {
    final user = await _repository.loginWithPhone(phone);
    state = user;
  }

  Future<void> loginWithGoogle() async {
    final user = await _repository.loginWithGoogle();
    state = user;
  }

  Future<void> updateProfile(UserModel updatedUser) async {
    final user = await _repository.updateProfile(updatedUser);
    state = user;
  }

  void updateWalletBalance(double balance) {
    if (state != null) {
      final updated = state!.copyWith(walletBalance: balance);
      _repository.updateProfile(updated);
      state = updated;
    }
  }

  Future<void> logout() async {
    await _repository.logout();
    state = null;
  }
}

final authProvider = StateNotifierProvider<AuthNotifier, UserModel?>((ref) {
  final repo = ref.read(authRepositoryProvider);
  return AuthNotifier(repo);
});
