import 'package:flutter/material.dart';
import 'package:hotel_booking/models/booking_model.dart';
import 'package:hotel_booking/utils/app_utils.dart';
import 'package:intl/intl.dart';
import 'package:hotel_booking/theme/app_theme.dart';

class BookingDetailsSection extends StatelessWidget {
  final Booking booking;

  const BookingDetailsSection({super.key, required this.booking});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Booking Details',
          style: TextStyle(
            fontSize: 18, 
            fontWeight: FontWeight.bold,
            color: theme.textTheme.displayLarge?.color,
          ),
        ),
        const SizedBox(height: 16),
        _buildDetailRow(context, 'Check-in', DateFormat('EEEE, MMM dd, yyyy').format(booking.checkIn)),
        _buildDetailRow(context, 'Check-out', DateFormat('EEEE, MMM dd, yyyy').format(booking.checkOut)),
        _buildDetailRow(context, 'Duration', '${booking.nights} Nights Stay'),
        _buildDetailRow(context, 'Guests', '${booking.room?.capacity ?? 2} Adults'),
        Divider(height: 32, color: theme.dividerColor.withOpacity(0.1)),
        Text(
          'Payment Summary',
          style: TextStyle(
            fontSize: 18, 
            fontWeight: FontWeight.bold,
            color: theme.textTheme.displayLarge?.color,
          ),
        ),
        const SizedBox(height: 16),
        _buildDetailRow(context, 'Room Price', AppUtils.formatPrice(booking.room?.price ?? 0)),
        _buildDetailRow(context, 'Nights', 'x ${booking.nights}'),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Total Amount', 
              style: TextStyle(
                fontSize: 16, 
                fontWeight: FontWeight.bold,
                color: theme.textTheme.displayLarge?.color,
              )
            ),
            Text(
              AppUtils.formatPrice(booking.totalPrice),
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFFFF5A5F)),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildDetailRow(BuildContext context, String label, String value) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label, 
            style: TextStyle(
              color: theme.brightness == Brightness.dark ? AppTheme.darkTextSecondary : Colors.grey[600], 
              fontSize: 14
            )
          ),
          Text(
            value, 
            style: TextStyle(
              fontWeight: FontWeight.w600, 
              fontSize: 14,
              color: theme.textTheme.bodyLarge?.color,
            )
          ),
        ],
      ),
    );
  }
}
