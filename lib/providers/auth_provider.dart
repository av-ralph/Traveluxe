import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:hotel_booking/services/supabase_service.dart';
import 'package:hotel_booking/models/user_model.dart';

class AuthProvider extends ChangeNotifier {
  final SupabaseService _supabaseService = SupabaseService();
  User? _user;
  AppUser? _appUser;
  bool _isLoading = false;

  User? get user => _user;
  AppUser? get appUser => _appUser;
  bool get isLoading => _isLoading;
  bool get isAuthenticated => _user != null;
  bool get isAdmin => _appUser?.isAdmin ?? false;

  AuthProvider() {
    _initialize();
  }

  void _initialize() {
    try {
      _user = _supabaseService.currentUser;
      if (_user != null) {
        loadUserProfile(_user!.id);
      }
    } catch (e) {
      debugPrint('Auth initialization error: $e');
    }
    
    _supabaseService.authStateChanges.listen((data) {
      _user = data.session?.user;
      if (_user != null) {
        loadUserProfile(_user!.id);
      } else {
        _appUser = null;
        notifyListeners();
      }
    }, onError: (error) {
      debugPrint('Auth state change error: $error');
    });
  }

  Future<void> loadUserProfile(String userId) async {
    try {
      _appUser = await _supabaseService.getUserProfile(userId);
      notifyListeners();
    } catch (e) {
      debugPrint('Error loading profile: $e');
    }
  }

  Future<void> signIn(String email, String password) async {
    _isLoading = true;
    notifyListeners();
    try {
      await _supabaseService.signIn(email, password);
    } catch (e) {
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Verifies the current password by attempting a sign-in.
  /// Does not change the persistent session state in a way that disrupts the app.
  Future<bool> verifyCurrentPassword(String password) async {
    if (_user?.email == null) return false;
    try {
      // We attempt a sign in. If it succeeds, the password is correct.
      // Supabase's signInWithPassword will refresh the session.
      await _supabaseService.signIn(_user!.email!, password);
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<void> signUp(String email, String password, String name) async {
    _isLoading = true;
    notifyListeners();
    try {
      await _supabaseService.signUp(email, password, name);
    } catch (e) {
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> updatePassword(String newPassword) async {
    _isLoading = true;
    notifyListeners();
    try {
      await _supabaseService.updatePassword(newPassword);
    } catch (e) {
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> signOut() async {
    await _supabaseService.signOut();
    _appUser = null;
    _user = null;
    notifyListeners();
  }
}
