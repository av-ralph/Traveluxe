import 'package:flutter/material.dart';
import 'package:hotel_booking/models/room_model.dart';
import 'package:hotel_booking/utils/app_utils.dart';
import 'package:hotel_booking/theme/app_theme.dart';

class BookingBottomBar extends StatelessWidget {
  final Room room;
  final DateTime? checkIn;
  final DateTime? checkOut;
  final bool isValidating;
  final VoidCallback onBookNow;

  const BookingBottomBar({
    super.key,
    required this.room,
    required this.checkIn,
    required this.checkOut,
    required this.isValidating,
    required this.onBookNow,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDateSelected = checkIn != null && checkOut != null;
    final nights = isDateSelected ? checkOut!.difference(checkIn!).inDays : 0;
    final totalPrice = room.price * nights;
    
    final bool isActuallyAvailable = room.isAvailable;

    return Container(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(32),
          topRight: Radius.circular(32),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 20,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (!isActuallyAvailable) ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: Colors.red.withOpacity(0.1),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.red.withOpacity(0.2)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.info_outline_rounded, color: Colors.redAccent, size: 20),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'This room is currently fully booked.',
                      style: TextStyle(
                        color: theme.brightness == Brightness.dark ? Colors.redAccent : Colors.red.shade900,
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
          ],
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      isDateSelected ? 'Total for $nights nights' : 'Price per night',
                      style: TextStyle(
                        color: theme.brightness == Brightness.dark 
                            ? AppTheme.darkTextSecondary 
                            : Colors.grey.shade500,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      isDateSelected ? AppUtils.formatPrice(totalPrice) : AppUtils.formatPrice(room.price),
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w900,
                        color: theme.textTheme.displayLarge?.color,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 24),
              Expanded(
                flex: 1,
                child: ElevatedButton(
                  onPressed: (isValidating || !isActuallyAvailable) ? null : onBookNow,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isActuallyAvailable 
                        ? (theme.brightness == Brightness.dark ? AppTheme.accentColor : AppTheme.primaryColor) 
                        : (theme.brightness == Brightness.dark ? Colors.white.withOpacity(0.1) : Colors.grey[300]),
                    foregroundColor: Colors.white,
                    disabledBackgroundColor: theme.brightness == Brightness.dark ? Colors.white.withOpacity(0.05) : Colors.grey[200],
                    minimumSize: const Size(double.infinity, 56),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    elevation: 0,
                  ),
                  child: isValidating
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Text(
                          !isActuallyAvailable ? 'BOOKED' : 'Book Now',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.5,
                          ),
                        ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
