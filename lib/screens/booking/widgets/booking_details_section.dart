import 'package:flutter/material.dart';
import 'package:hotel_booking/models/booking_model.dart';
import 'package:hotel_booking/utils/app_utils.dart';
import 'package:intl/intl.dart';

class BookingDetailsSection extends StatelessWidget {
  final Booking booking;

  const BookingDetailsSection({super.key, required this.booking});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Booking Details',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),
        _buildDetailRow('Check-in', DateFormat('EEEE, MMM dd, yyyy').format(booking.checkIn)),
        _buildDetailRow('Check-out', DateFormat('EEEE, MMM dd, yyyy').format(booking.checkOut)),
        _buildDetailRow('Duration', '${booking.nights} Nights Stay'),
        _buildDetailRow('Guests', '${booking.room?.capacity ?? 2} Adults'),
        const Divider(height: 32),
        const Text(
          'Payment Summary',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),
        _buildDetailRow('Room Price', AppUtils.formatPrice(booking.room?.price ?? 0)),
        _buildDetailRow('Nights', 'x ${booking.nights}'),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Total Amount', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            Text(
              AppUtils.formatPrice(booking.totalPrice),
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFFFF5A5F)),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: Colors.grey[600], fontSize: 14)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
        ],
      ),
    );
  }
}
