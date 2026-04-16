import 'package:flutter/material.dart';
import 'package:hotel_booking/models/room_model.dart';
import 'package:hotel_booking/services/supabase_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class RoomProvider extends ChangeNotifier {
  final SupabaseService _supabaseService = SupabaseService();
  List<Room> _rooms = [];
  bool _isLoading = false;
  String _searchQuery = '';
  int? _minCapacity;
  double? _maxPrice;
  double? _minPrice;
  String? _selectedCategoryId;
  List<String> _selectedAmenities = [];
  String? _selectedBedType;
  RealtimeChannel? _roomSubscription;

  List<Room> get rooms {
    return _rooms.where((room) {
      final matchesSearch = room.name.toLowerCase().contains(_searchQuery.toLowerCase());
      final matchesCapacity = _minCapacity == null || room.capacity >= _minCapacity!;
      final matchesPriceMax = _maxPrice == null || room.price <= _maxPrice!;
      final matchesPriceMin = _minPrice == null || room.price >= _minPrice!;
      final matchesCategory = _selectedCategoryId == null || room.categoryId == _selectedCategoryId;
      final matchesBedType = _selectedBedType == null || room.bedType == _selectedBedType;
      
      bool matchesAmenities = true;
      if (_selectedAmenities.isNotEmpty) {
        matchesAmenities = _selectedAmenities.every((amenity) => 
          room.amenities.any((roomAmenity) => 
            roomAmenity.toLowerCase().contains(amenity.toLowerCase())
          )
        );
      }
      
      return matchesSearch && matchesCapacity && matchesPriceMax && matchesPriceMin && 
             matchesCategory && matchesBedType && matchesAmenities;
    }).toList();
  }

  bool get isLoading => _isLoading;
  String? get selectedCategoryId => _selectedCategoryId;
  int? get minCapacity => _minCapacity;
  double? get maxPrice => _maxPrice;
  double? get minPrice => _minPrice;
  List<String> get selectedAmenities => _selectedAmenities;
  String? get selectedBedType => _selectedBedType;
  String get searchQuery => _searchQuery;

  bool get isFilterActive => 
    _minCapacity != null || 
    _maxPrice != null || 
    _minPrice != null || 
    _selectedAmenities.isNotEmpty || 
    _selectedBedType != null;

  final Set<String> _favoriteRoomIds = {};

  Set<String> get favoriteRoomIds => _favoriteRoomIds;

  bool isFavorite(String roomId) => _favoriteRoomIds.contains(roomId);

  RoomProvider() {
    _initRealtime();
  }

  void _initRealtime() {
    _roomSubscription = Supabase.instance.client
        .channel('public:rooms')
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'rooms',
          callback: (payload) {
            _handleRealtimeUpdate(payload);
          },
        )
        .subscribe();
  }

  void _handleRealtimeUpdate(dynamic payload) {
    final eventType = payload.eventType;
    final Map<String, dynamic> record = payload.newRecord ?? {};
    final Map<String, dynamic> oldRecord = payload.oldRecord ?? {};

    switch (eventType) {
      case PostgresChangeEvent.insert:
        _rooms.add(Room.fromJson(record));
        break;
      case PostgresChangeEvent.update:
        final index = _rooms.indexWhere((r) => r.id == record['id']);
        if (index != -1) {
          _rooms[index] = Room.fromJson(record);
        }
        break;
      case PostgresChangeEvent.delete:
        _rooms.removeWhere((r) => r.id == oldRecord['id']);
        break;
      default:
        break;
    }
    notifyListeners();
  }

  Future<void> toggleFavorite(String roomId) async {
    final isFav = _favoriteRoomIds.contains(roomId);
    
    // Optimistic UI Update
    if (isFav) {
      _favoriteRoomIds.remove(roomId);
    } else {
      _favoriteRoomIds.add(roomId);
    }
    notifyListeners();

    try {
      if (isFav) {
        await _supabaseService.removeFavorite(roomId);
      } else {
        await _supabaseService.addFavorite(roomId);
      }
    } catch (e) {
      // Rollback on failure
      if (isFav) {
        _favoriteRoomIds.add(roomId);
      } else {
        _favoriteRoomIds.remove(roomId);
      }
      notifyListeners();
      debugPrint('Error toggling favorite: $e');
    }
  }

  Future<void> loadRooms() async {
    _isLoading = true;
    notifyListeners();
    try {
      _rooms = await _supabaseService.fetchRooms();
      
      // Also load favorites from database
      final favorites = await _supabaseService.fetchFavoriteRoomIds();
      _favoriteRoomIds.clear();
      _favoriteRoomIds.addAll(favorites);
    } catch (e) {
      debugPrint('Error fetching rooms/favorites: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setSelectedCategory(String? categoryId) {
    _selectedCategoryId = categoryId;
    notifyListeners();
  }

  void setMinCapacity(int? capacity) {
    _minCapacity = capacity;
    notifyListeners();
  }

  void setPriceRange(double? min, double? max) {
    _minPrice = min;
    _maxPrice = max;
    notifyListeners();
  }

  void toggleAmenity(String amenity) {
    if (_selectedAmenities.contains(amenity)) {
      _selectedAmenities.remove(amenity);
    } else {
      _selectedAmenities.add(amenity);
    }
    notifyListeners();
  }

  void clearAmenities() {
    _selectedAmenities = [];
    notifyListeners();
  }

  void setBedType(String? bedType) {
    _selectedBedType = bedType;
    notifyListeners();
  }

  void clearFilters() {
    _searchQuery = '';
    _minCapacity = null;
    _maxPrice = null;
    _minPrice = null;
    _selectedCategoryId = null;
    _selectedAmenities = [];
    _selectedBedType = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _roomSubscription?.unsubscribe();
    super.dispose();
  }
}
