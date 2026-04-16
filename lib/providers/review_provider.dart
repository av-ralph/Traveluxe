import 'package:flutter/material.dart';
import 'package:hotel_booking/models/review_model.dart';
import 'package:hotel_booking/services/supabase_service.dart';

class ReviewProvider extends ChangeNotifier {
  final SupabaseService _supabaseService = SupabaseService();
  List<Review> _reviews = [];
  bool _isLoading = false;

  List<Review> get reviews => _reviews;
  bool get isLoading => _isLoading;

  Future<void> loadReviews(String roomId) async {
    _isLoading = true;
    notifyListeners();
    try {
      _reviews = await _supabaseService.fetchReviewsByRoomId(roomId);
    } catch (e) {
      debugPrint('Error loading reviews: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> submitReview(String roomId, double rating, String comment) async {
    _isLoading = true;
    notifyListeners();
    try {
      await _supabaseService.createReview(roomId, rating, comment);
      await loadReviews(roomId);
    } catch (e) {
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
