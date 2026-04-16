import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:hotel_booking/models/room_model.dart';

class FavoriteProvider extends ChangeNotifier {
  final _supabase = Supabase.instance.client;
  List<Room> _favoriteRooms = [];
  Set<String> _favoriteIds = {};
  bool _isLoading = false;
  String? _error;

  List<Room> get favoriteRooms => _favoriteRooms;
  bool get isLoading => _isLoading;
  String? get error => _error;

  bool isFavorite(String roomId) => _favoriteIds.contains(roomId);

  Future<void> fetchFavorites() async {
    final user = _supabase.auth.currentUser;
    if (user == null) return;

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _supabase
          .from('favorites')
          .select('*, rooms(*)')
          .eq('user_id', user.id);

      final List<dynamic> data = response as List<dynamic>;

      _favoriteRooms = data
          .where((item) => item['rooms'] != null)
          .map((item) => Room.fromJson(item['rooms']))
          .toList();

      _favoriteIds = _favoriteRooms.map((room) => room.id).toSet();
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> toggleFavorite(Room room) async {
    final user = _supabase.auth.currentUser;
    if (user == null) return;

    final roomId = room.id;
    final exists = isFavorite(roomId);

    // Optimistic Update
    if (exists) {
      _favoriteIds.remove(roomId);
      _favoriteRooms.removeWhere((r) => r.id == roomId);
    } else {
      _favoriteIds.add(roomId);
      _favoriteRooms.insert(0, room);
    }
    notifyListeners();

    try {
      if (exists) {
        await _supabase
            .from('favorites')
            .delete()
            .eq('user_id', user.id)
            .eq('room_id', roomId);
      } else {
        await _supabase.from('favorites').insert({
          'user_id': user.id,
          'room_id': roomId,
        });
      }
    } catch (e) {
      // Rollback on error
      if (exists) {
        _favoriteIds.add(roomId);
        _favoriteRooms.insert(0, room);
      } else {
        _favoriteIds.remove(roomId);
        _favoriteRooms.removeWhere((r) => r.id == roomId);
      }
      _error = "Connection failed. Please check your network.";
      notifyListeners();
    }
  }
}