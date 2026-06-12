import 'dart:convert';
import '../../models/user_model.dart';
import '../../services/storage_service.dart';

class AuthRepository {
  UserModel? _currentUser;

  UserModel? get currentUser => _currentUser;

  Future<bool> checkActiveSession() async {
    final session = StorageService.getUserSession();
    if (session != null) {
      try {
        _currentUser = UserModel.fromJson(jsonDecode(session));
        return true;
      } catch (_) {
        return false;
      }
    }
    return false;
  }

  Future<UserModel> loginWithEmail(String email, String password) async {
    await Future.delayed(const Duration(milliseconds: 1000));
    final user = UserModel(
      uid: 'u_90812',
      name: 'Sarah Connor',
      email: email,
      phone: '+1 (555) 987-6543',
      avatarUrl: 'https://images.unsplash.com/photo-1494790108377-be9c29b29330?auto=format&fit=crop&q=80&w=200',
      walletBalance: 250.00,
    );
    _currentUser = user;
    await StorageService.saveUserSession(jsonEncode(user.toJson()));
    return user;
  }

  Future<UserModel> signupWithEmail({
    required String name,
    required String email,
    required String phone,
    required String password,
    String? companyName,
    String? gstNumber,
  }) async {
    await Future.delayed(const Duration(milliseconds: 1200));
    final user = UserModel(
      uid: 'u_new_${DateTime.now().millisecondsSinceEpoch}',
      name: name,
      email: email,
      phone: phone,
      avatarUrl: 'https://images.unsplash.com/photo-1534528741775-53994a69daeb?auto=format&fit=crop&q=80&w=200',
      isEnterprise: companyName != null && companyName.isNotEmpty,
      companyName: companyName,
      gstNumber: gstNumber,
      walletBalance: 0.00,
    );
    _currentUser = user;
    await StorageService.saveUserSession(jsonEncode(user.toJson()));
    return user;
  }

  Future<UserModel> loginWithPhone(String phone) async {
    await Future.delayed(const Duration(milliseconds: 800));
    final user = UserModel(
      uid: 'u_38120',
      name: 'Alexander Pierce',
      email: 'alex.pierce@enterprise.com',
      phone: phone,
      avatarUrl: 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?auto=format&fit=crop&q=80&w=200',
      walletBalance: 120.00,
    );
    _currentUser = user;
    await StorageService.saveUserSession(jsonEncode(user.toJson()));
    return user;
  }

  Future<UserModel> loginWithGoogle() async {
    await Future.delayed(const Duration(milliseconds: 1000));
    final user = UserModel(
      uid: 'u_google_48',
      name: 'Google User',
      email: 'google.user@gmail.com',
      phone: '+1 (555) 123-4567',
      avatarUrl: 'https://images.unsplash.com/photo-1500648767791-00dcc994a43e?auto=format&fit=crop&q=80&w=200',
      walletBalance: 350.00,
    );
    _currentUser = user;
    await StorageService.saveUserSession(jsonEncode(user.toJson()));
    return user;
  }

  Future<UserModel> updateProfile(UserModel updatedUser) async {
    await Future.delayed(const Duration(milliseconds: 800));
    _currentUser = updatedUser;
    await StorageService.saveUserSession(jsonEncode(updatedUser.toJson()));
    return updatedUser;
  }

  Future<void> logout() async {
    _currentUser = null;
    await StorageService.clearUserSession();
  }
}
