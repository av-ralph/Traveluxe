import 'package:flutter/material.dart';
import 'package:hotel_booking/models/booking_model.dart';
import 'package:hotel_booking/utils/app_utils.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:intl/intl.dart';
import 'booking_status_chip.dart';
import '../presentations/booking_details_screen.dart';
import 'package:hotel_booking/theme/app_theme.dart';

class BookingCard extends StatelessWidget {
  final Booking booking;

  const BookingCard({super.key, required this.booking});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => BookingDetailsScreen(booking: booking)),
      ),
      child: Container(
        margin: const EdgeInsets.only(bottom: 20),
        decoration: BoxDecoration(
          color: theme.cardColor,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 15,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Stack(
                children: [
                  Hero(
                    tag: 'booking_img_${booking.id}',
                    child: CachedNetworkImage(
                      imageUrl: booking.room?.imageUrl ?? '',
                      height: 160,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      placeholder: (context, url) => Container(color: theme.dividerColor.withOpacity(0.1)),
                      errorWidget: (context, url, error) => Container(
                        height: 160,
                        color: theme.dividerColor.withOpacity(0.1),
                        child: Icon(Icons.hotel, color: theme.brightness == Brightness.dark ? Colors.white24 : Colors.grey),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 16,
                    right: 16,
                    child: BookingStatusChip(status: booking.status),
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      booking.room?.name ?? 'Luxury Room',
                      style: TextStyle(
                        fontWeight: FontWeight.bold, 
                        fontSize: 18,
                        color: theme.textTheme.displayLarge?.color,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(
                          Icons.calendar_today_rounded, 
                          size: 14, 
                          color: theme.brightness == Brightness.dark ? AppTheme.darkTextSecondary.withOpacity(0.5) : Colors.grey[400]
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '${DateFormat('MMM dd').format(booking.checkIn)} - ${DateFormat('MMM dd, yyyy').format(booking.checkOut)}',
                          style: TextStyle(
                            color: theme.brightness == Brightness.dark ? AppTheme.darkTextSecondary : Colors.grey[600], 
                            fontSize: 13
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '${booking.nights} Nights Stay',
                          style: TextStyle(
                            color: theme.brightness == Brightness.dark ? AppTheme.darkTextSecondary.withOpacity(0.7) : Colors.grey[500], 
                            fontSize: 12, 
                            fontWeight: FontWeight.w500
                          ),
                        ),
                        Text(
                          AppUtils.formatPrice(booking.totalPrice),
                          style: const TextStyle(
                            color: Color(0xFFFF5A5F),
                            fontWeight: FontWeight.w900,
                            fontSize: 18,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
