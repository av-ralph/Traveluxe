import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:hotel_booking/models/booking_model.dart';
import 'package:hotel_booking/providers/booking_provider.dart';
import 'package:hotel_booking/providers/payment_provider.dart';
import 'package:hotel_booking/theme/app_theme.dart';
import 'package:hotel_booking/utils/app_utils.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../widgets/booking_status_chip.dart';
import '../widgets/booking_action_buttons.dart';
import '../widgets/booking_details_section.dart';

class BookingDetailsScreen extends StatelessWidget {
  final Booking booking;

  const BookingDetailsScreen({super.key, required this.booking});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: theme.colorScheme.background,
      appBar: AppBar(
        title: Text(
          'BOOKING DETAILS',
          style: TextStyle(
            fontWeight: FontWeight.bold, 
            fontSize: 16,
            color: theme.textTheme.displayLarge?.color,
          )
        ),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.transparent,
        iconTheme: IconThemeData(color: theme.textTheme.displayLarge?.color),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Hero Image Header
            Hero(
              tag: 'booking_img_${booking.id}',
              child: CachedNetworkImage(
                imageUrl: booking.room?.imageUrl ?? '',
                height: 250,
                width: double.infinity,
                fit: BoxFit.cover,
                placeholder: (context, url) => Container(color: theme.dividerColor.withOpacity(0.1)),
                errorWidget: (context, url, error) => Container(
                  height: 250,
                  color: theme.dividerColor.withOpacity(0.1),
                  child: Icon(Icons.hotel, color: theme.brightness == Brightness.dark ? Colors.white24 : Colors.grey, size: 50),
                ),
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              booking.room?.name ?? 'Luxury Hotel',
                              style: TextStyle(
                                fontSize: 24, 
                                fontWeight: FontWeight.bold,
                                color: theme.textTheme.displayLarge?.color,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                Icon(
                                  Icons.location_on,
                                  size: 14, 
                                  color: theme.brightness == Brightness.dark ? AppTheme.darkTextSecondary : Colors.grey
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  booking.room?.location ?? 'Philippines',
                                  style: TextStyle(
                                    color: theme.brightness == Brightness.dark ? AppTheme.darkTextSecondary : Colors.grey[600], 
                                    fontSize: 14
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      BookingStatusChip(status: booking.status),
                    ],
                  ),
                  const SizedBox(height: 32),
                  
                  // Booking Details Info
                  BookingDetailsSection(booking: booking),
                  
                  const SizedBox(height: 40),
                  
                  // 🔥 PAYMENT SECTION FOR PENDING BOOKINGS
                  if (booking.status.toLowerCase() == 'pending')
                    _buildPaymentAction(context),

                  const SizedBox(height: 16),
                  
                  // Action Buttons (Cancel / Rebook)
                  BookingActionButtons(
                    booking: booking,
                    onCancel: () => _confirmCancel(context),
                    onRebook: () {
                      Navigator.pop(context);
                    },
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPaymentAction(BuildContext context) {
    final theme = Theme.of(context);
    return Consumer<PaymentProvider>(
      builder: (context, paymentProvider, _) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Payment Required',
              style: TextStyle(
                fontSize: 18, 
                fontWeight: FontWeight.bold,
                color: theme.textTheme.displayLarge?.color,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Your reservation is pending. Please complete the payment to secure your stay.',
              style: TextStyle(
                color: theme.brightness == Brightness.dark ? AppTheme.darkTextSecondary : Colors.grey, 
                fontSize: 14
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: paymentProvider.isLoading 
                ? null 
                : () => _handlePayNow(context, paymentProvider),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFF5A5F),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                elevation: 0,
              ),
              child: paymentProvider.isLoading
                ? const SizedBox(
                    height: 20, 
                    width: 20, 
                    child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)
                  )
                : const Text('PAY NOW', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            ),
            if (paymentProvider.errorMessage != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  paymentProvider.errorMessage!,
                  style: const TextStyle(color: Colors.red, fontSize: 12),
                  textAlign: TextAlign.center,
                ),
              ),
          ],
        );
      },
    );
  }

  void _handlePayNow(BuildContext context, PaymentProvider provider) async {
    await provider.payNow([booking.id]);
  }

  void _confirmCancel(BuildContext context) {
    final theme = Theme.of(context);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: theme.cardColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text(
          'Cancel Booking?', 
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: theme.textTheme.displayLarge?.color,
          )
        ),
        content: Text(
          'Are you sure you want to cancel this reservation? This action cannot be undone.',
          style: TextStyle(color: theme.textTheme.bodyMedium?.color),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'BACK', 
              style: TextStyle(
                color: theme.brightness == Brightness.dark ? AppTheme.darkTextSecondary : Colors.grey[600]
              )
            ),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              try {
                await context.read<BookingProvider>().cancelBooking(booking.id);
                if (context.mounted) {
                  Navigator.pop(context); // Go back to history
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Booking cancelled successfully'),
                      backgroundColor: Colors.redAccent,
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                }
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Error: $e')),
                  );
                }
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: const Text('YES, CANCEL', 
                style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}
