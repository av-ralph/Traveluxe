import 'package:flutter/material.dart';
import 'package:hotel_booking/models/booking_model.dart';
import 'package:hotel_booking/services/supabase_service.dart';

class BookingProvider extends ChangeNotifier {
  final SupabaseService _supabaseService = SupabaseService();
  List<Booking> _userBookings = [];
  bool _isLoading = false;

  List<Booking> get userBookings => _userBookings;
  bool get isLoading => _isLoading;

  Future<void> loadUserBookings() async {
    _isLoading = true;
    notifyListeners();
    try {
      _userBookings = await _supabaseService.fetchUserBookings();
    } catch (e) {
      print('Error fetching bookings: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<String?> createBooking(Booking booking) async {
    _isLoading = true;
    notifyListeners();
    try {
      final String? bookingId = await _supabaseService.createBookingWithReturn(booking);
      await loadUserBookings();
      return bookingId;
    } catch (e) {
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> cancelBooking(String bookingId) async {
    _isLoading = true;
    notifyListeners();
    try {
      await _supabaseService.cancelBooking(bookingId);
      await loadUserBookings();
    } catch (e) {
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> deleteBooking(String bookingId) async {
    _isLoading = true;
    notifyListeners();
    try {
      await _supabaseService.deleteBooking(bookingId);
      await loadUserBookings();
    } catch (e) {
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> updateDates(String bookingId, DateTime start, DateTime end) async {
    _isLoading = true;
    notifyListeners();
    try {
      await _supabaseService.updateBookingDates(bookingId, start, end);
      await loadUserBookings();
    } catch (e) {
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> checkOverlap(String roomId, DateTime checkIn, DateTime checkOut) async {
    return await _supabaseService.checkOverlap(roomId, checkIn, checkOut);
  }
}
