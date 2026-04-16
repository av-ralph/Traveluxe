import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:hotel_booking/utils/constants.dart';

class PaymentService {
  final _client = Supabase.instance.client;

  Future<String?> createPayment(List<String> bookingIds) async {
    try {
      // TEMPORARILY MAKE AUTH OPTIONAL FOR TESTING
      final user = _client.auth.currentUser;
      var session = _client.auth.currentSession;

      print('User: ${user?.email ?? 'No user'}');
      print('Session exists: ${session != null}');

      // Try to refresh session if we have one
      if (session != null) {
        print('Current session expires at: ${session.expiresAt}');
        print('Current time: ${DateTime.now().millisecondsSinceEpoch ~/ 1000}');

        // Check if token is close to expiry (within 5 minutes)
        final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
        final expiresAt = session.expiresAt ?? 0;

        if (expiresAt - now < 300) { // Less than 5 minutes
          print('Token expiring soon, refreshing...');
          try {
            final refreshedSession = await _client.auth.refreshSession();
            if (refreshedSession.session != null) {
              session = refreshedSession.session!;
              print('Session refreshed successfully');
            } else {
              print('Session refresh returned null session');
            }
          } catch (e) {
            print('Session refresh failed: $e');
          }
        }
      }

      // Use direct HTTP call to bypass automatic auth headers
      final url = Uri.parse('https://bniczynfvkfraqofrppd.supabase.co/functions/v1/create-payment');
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer ${AppConstants.supabaseAnonKey}',
        },
        body: jsonEncode({'booking_ids': bookingIds}),
      );

      print('Response status: ${response.statusCode}');
      print('Response body: ${response.body}');

      if (response.statusCode != 200) {
        throw Exception('Failed to initiate payment: ${response.statusCode} ${response.body}');
      }

      final data = jsonDecode(response.body);

      // Parse checkout URL
      if (data != null && data['checkout_url'] != null) {
        return data['checkout_url'] as String;
      }

      throw Exception('Server returned an invalid response structure');
    } catch (e) {
      print('Payment Service Error: $e');
      rethrow;
    }
  }
}
