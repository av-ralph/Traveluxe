import 'package:flutter/material.dart';

class BookingStatusChip extends StatelessWidget {
  final String status;

  const BookingStatusChip({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    Color color;
    String label;

    switch (status.toLowerCase()) {
      case 'pending':
      case 'upcoming':
        color = Colors.blue;
        label = 'UPCOMING';
        break;
      case 'confirmed':
      case 'ongoing':
        color = Colors.orange;
        label = 'ONGOING';
        break;
      case 'completed':
      case 'paid':
        color = Colors.green;
        label = 'COMPLETED';
        break;
      case 'cancelled':
      case 'failed':
        color = Colors.red;
        label = 'CANCELLED';
        break;
      default:
        color = theme.brightness == Brightness.dark ? Colors.white54 : Colors.grey;
        label = status.toUpperCase();
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.bold,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}
