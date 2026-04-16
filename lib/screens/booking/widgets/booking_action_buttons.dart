import 'package:flutter/material.dart';
import 'package:hotel_booking/models/booking_model.dart';
import 'package:hotel_booking/theme/app_theme.dart';

class BookingActionButtons extends StatelessWidget {
  final Booking booking;
  final VoidCallback onCancel;
  final VoidCallback onRebook;

  const BookingActionButtons({
    super.key,
    required this.booking,
    required this.onCancel,
    required this.onRebook,
  });

  @override
  Widget build(BuildContext context) {
    final status = booking.status.toLowerCase();
    final isUpcoming = status == 'pending' || status == 'upcoming';
    final isCompleted = status == 'confirmed' || status == 'completed'; // For demo, assuming confirmed can move to completed

    if (isUpcoming) {
      return Row(
        children: [
          Expanded(
            child: OutlinedButton(
              onPressed: onCancel,
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.redAccent,
                side: const BorderSide(color: Colors.redAccent),
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
              child: const Text('CANCEL BOOKING', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      );
    }

    if (status == 'completed' || status == 'cancelled' || status == 'failed') {
      return Row(
        children: [
          Expanded(
            child: ElevatedButton(
              onPressed: onRebook,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryColor,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
              child: const Text('BOOK AGAIN', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      );
    }

    return const SizedBox.shrink();
  }
}
