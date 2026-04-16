import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SettingsProvider extends ChangeNotifier {
  final _supabase = Supabase.instance.client;
  
  bool _notificationsEnabled = true;
  bool _darkMode = false;
  String _language = 'English';
  bool _isLoading = false;

  bool get notificationsEnabled => _notificationsEnabled;
  bool get darkMode => _darkMode;
  String get language => _language;
  bool get isLoading => _isLoading;

  SettingsProvider() {
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) return;

      final response = await _supabase
          .from('users')
          .select('settings')
          .eq('auth_id', user.id)
          .maybeSingle();

      if (response != null && response['settings'] != null) {
        final settings = response['settings'] as Map<String, dynamic>;
        _notificationsEnabled = settings['notifications_enabled'] ?? true;
        _darkMode = settings['dark_mode'] ?? false;
        _language = settings['language'] ?? 'English';
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error loading settings: $e');
      // Gracefully fail - use defaults
    }
  }

  Future<void> setNotificationsEnabled(bool value) async {
    _notificationsEnabled = value;
    notifyListeners();
    await _saveSettings();
  }

  Future<void> setDarkMode(bool value) async {
    _darkMode = value;
    notifyListeners();
    await _saveSettings();
  }

  Future<void> setLanguage(String value) async {
    _language = value;
    notifyListeners();
    await _saveSettings();
  }

  Future<void> _saveSettings() async {
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) return;

      await _supabase.from('users').update({
        'settings': {
          'notifications_enabled': _notificationsEnabled,
          'dark_mode': _darkMode,
          'language': _language,
        }
      }).eq('auth_id', user.id);
    } catch (e) {
      debugPrint('Error saving settings: $e');
    }
  }
}
