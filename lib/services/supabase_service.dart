import 'dart:io';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:hotel_booking/models/room_model.dart';
import 'package:hotel_booking/models/booking_model.dart';
import 'package:hotel_booking/models/user_model.dart';
import 'package:hotel_booking/models/review_model.dart';
import 'package:hotel_booking/utils/constants.dart';

class SupabaseService {
  final SupabaseClient _client = Supabase.instance.client;

  // --- Auth Operations ---
  User? get currentUser => _client.auth.currentUser;
  Stream<AuthState> get authStateChanges => _client.auth.onAuthStateChange;

  Future<AuthResponse> signIn(String email, String password) async {
    return await _client.auth.signInWithPassword(
      email: email,
      password: password,
    );
  }

  Future<AuthResponse> signUp(String email, String password, String name) async {
    final response = await _client.auth.signUp(
      email: email,
      password: password,
      data: {'full_name': name},
    );

    // If sign up is successful and we have a user, create the profile in the 'users' table
    if (response.user != null) {
      try {
        final appUser = AppUser(
          id: response.user!.id,
          email: email,
          fullName: name,
          isAdmin: false,
          status: 'Active',
        );

        await _client
            .from(AppConstants.tableProfiles)
            .insert(appUser.toJson());
      } catch (e) {
        debugPrint('Error creating user profile in table: $e');
        // If this fails due to RLS or email confirmation requirements, 
        // the SQL trigger approach below is the solution.
      }
    }

    return response;
  }

  Future<void> signOut() async {
    await _client.auth.signOut();
  }

  Future<void> updatePassword(String newPassword) async {
    await _client.auth.updateUser(
      UserAttributes(password: newPassword),
    );
  }

  Future<String?> uploadAvatar(File imageFile) async {
    try {
      final userId = _client.auth.currentUser?.id;
      if (userId == null) return null;

      final extension = imageFile.path.split('.').last;
      final fileName = '$userId-${DateTime.now().millisecondsSinceEpoch}.$extension';
      final path = fileName;

      await _client.storage.from('avatars').upload(
        path, 
        imageFile,
        fileOptions: const FileOptions(cacheControl: '3600', upsert: true),
      );
      
      final publicUrl = _client.storage.from('avatars').getPublicUrl(path);
      return publicUrl;
    } catch (e) {
      debugPrint('Error uploading avatar: $e');
      return null;
    }
  }

  Future<void> updateProfile({String? name, String? profileUrl}) async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) return;

    final updates = <String, dynamic>{};
    if (name != null) updates['name'] = name;
    if (profileUrl != null) updates['profile_url'] = profileUrl;

    if (updates.isNotEmpty) {
      await _client
          .from(AppConstants.tableProfiles)
          .update(updates)
          .eq('auth_id', userId);
    }
  }

  Future<AppUser?> getUserProfile(String userId) async {
    try {
      final response = await _client
          .from(AppConstants.tableProfiles)
          .select()
          .eq('auth_id', userId)
          .maybeSingle();

      if (response == null) return null;

      return AppUser.fromJson(response);
    } catch (e) {
      debugPrint('Error getting user profile: $e');
      return null;
    }
  }

  // --- Room Operations ---
  Future<List<Room>> fetchRooms() async {
    try {
      final response = await _client.from(AppConstants.tableRooms).select().order('created_at');
      return (response as List).map((json) => Room.fromJson(json)).toList();
    } catch (e) {
      rethrow;
    }
  }

  // --- Booking Operations ---
  Future<List<Booking>> fetchUserBookings() async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) return [];

    try {
      final response = await _client
          .from(AppConstants.tableBookings)
          .select('*, rooms(*)')
          .eq('user_id', userId)
          .order('created_at', ascending: false);

      return (response as List).map((json) => Booking.fromJson(json)).toList();
    } catch (e) {
      return [];
    }
  }

  Future<bool> checkOverlap(String roomId, DateTime checkIn, DateTime checkOut) async {
    final checkInStr = checkIn.toIso8601String().split('T')[0];
    final checkOutStr = checkOut.toIso8601String().split('T')[0];

    final response = await _client
        .from(AppConstants.tableBookings)
        .select()
        .eq('room_id', roomId)
        .neq('status', AppConstants.statusCancelled)
        .lt('check_in', checkOutStr)
        .gt('check_out', checkInStr);

    return (response as List).isNotEmpty;
  }

  Future<String?> createBookingWithReturn(Booking booking) async {
    final hasOverlap = await checkOverlap(
      booking.roomId,
      booking.checkIn,
      booking.checkOut,
    );

    if (hasOverlap) {
      throw Exception(AppConstants.errorBookingOverlap);
    }

    final response = await _client
        .from(AppConstants.tableBookings)
        .insert(booking.toJson())
        .select('id')
        .single();
    
    return response['id']?.toString();
  }

  Future<void> createBooking(Booking booking) async {
    await createBookingWithReturn(booking);
  }

  Future<void> cancelBooking(String bookingId) async {
    await _client
        .from(AppConstants.tableBookings)
        .update({'status': AppConstants.statusCancelled})
        .eq('id', bookingId);
  }

  Future<void> deleteBooking(String bookingId) async {
    await _client
        .from(AppConstants.tableBookings)
        .delete()
        .eq('id', bookingId);
  }

  Future<void> updateBookingDates(String bookingId, DateTime checkIn, DateTime checkOut) async {
    await _client
        .from(AppConstants.tableBookings)
        .update({
          'check_in': checkIn.toIso8601String().split('T')[0],
          'check_out': checkOut.toIso8601String().split('T')[0],
        })
        .eq('id', bookingId);
  }

  // --- Favorite Operations ---
  Future<List<String>> fetchFavoriteRoomIds() async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) return [];

    try {
      final response = await _client
          .from('favorites')
          .select('room_id')
          .eq('user_id', userId);

      return (response as List).map((f) => f['room_id'].toString()).toList();
    } catch (e) {
      return [];
    }
  }

  Future<void> addFavorite(String roomId) async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) return;

    await _client.from('favorites').insert({
      'user_id': userId,
      'room_id': roomId,
    });
  }

  Future<void> removeFavorite(String roomId) async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) return;

    await _client
        .from('favorites')
        .delete()
        .eq('user_id', userId)
        .eq('room_id', roomId);
  }

  // --- Review Operations ---
  Future<List<Review>> fetchReviewsByRoomId(String roomId) async {
    try {
      final reviewsResponse = await _client
          .from('reviews')
          .select('*')
          .eq('room_id', roomId)
          .order('created_at', ascending: false);

      final List<dynamic> reviewsList = reviewsResponse as List;
      if (reviewsList.isEmpty) return [];

      final userIds = reviewsList
          .map((r) => r['user_id']?.toString())
          .whereType<String>()
          .toSet()
          .toList();

      if (userIds.isEmpty) {
        return reviewsList.map((json) => Review.fromJson(json)).toList();
      }

      final profilesResponse = await _client
          .from(AppConstants.tableProfiles)
          .select('auth_id, name, profile_url')
          .inFilter('auth_id', userIds);

      final profilesMap = {
        for (var p in (profilesResponse as List)) 
          p['auth_id'].toString(): p
      };

      return reviewsList.map((reviewJson) {
        final userId = reviewJson['user_id']?.toString();
        if (userId != null && profilesMap.containsKey(userId)) {
          reviewJson['users'] = profilesMap[userId];
        }
        return Review.fromJson(reviewJson as Map<String, dynamic>);
      }).toList();

    } catch (e) {
      debugPrint('DEBUG: Error in fetchReviewsByRoomId: $e');
      return [];
    }
  }

  Future<void> createReview(String roomId, double rating, String comment) async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) throw Exception('Must be logged in to leave a review');

    try {
      await _client.from('reviews').insert({
        'room_id': roomId,
        'user_id': userId,
        'rating': rating,
        'comment': comment,
      });
    } on PostgrestException catch (e) {
      debugPrint('Postgrest Error: ${e.message} (${e.code})');
      throw Exception(e.message);
    } catch (e) {
      debugPrint('Unexpected Error: $e');
      throw Exception('An unexpected error occurred during submission.');
    }
  }

  // --- Admin Operations ---
  Future<List<Booking>> fetchAllBookings() async {
    try {
      final response = await _client
          .from(AppConstants.tableBookings)
          .select('*, rooms(*), ${AppConstants.tableProfiles}(name)')
          .order('created_at', ascending: false);

      return (response as List).map((json) => Booking.fromJson(json)).toList();
    } catch (e) {
      return [];
    }
  }

  Future<void> updateBookingStatus(String bookingId, String status) async {
    await _client
        .from(AppConstants.tableBookings)
        .update({'status': status})
        .eq('id', bookingId);
  }
}
