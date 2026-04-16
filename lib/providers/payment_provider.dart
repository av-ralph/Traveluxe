import 'package:flutter/material.dart';
import 'package:hotel_booking/services/payment_service.dart';
import 'package:url_launcher/url_launcher.dart';

class PaymentProvider extends ChangeNotifier {
  final PaymentService _paymentService = PaymentService();
  bool _isLoading = false;
  String? _errorMessage;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> payNow(List<String> bookingIds) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final checkoutUrl = await _paymentService.createPayment(bookingIds);
      if (checkoutUrl != null) {
        final uri = Uri.parse(checkoutUrl);
        if (await canLaunchUrl(uri)) {
          await launchUrl(uri, mode: LaunchMode.externalApplication);
        } else {
          throw 'Could not launch payment page';
        }
      }
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
