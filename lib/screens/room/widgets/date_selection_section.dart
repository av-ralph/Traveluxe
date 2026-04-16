import 'package:flutter/material.dart';
import 'package:hotel_booking/theme/app_theme.dart';
import 'package:intl/intl.dart';

class DateSelectionSection extends StatelessWidget {
  final DateTime? checkIn;
  final DateTime? checkOut;
  final Function(DateTime?, DateTime?) onDatesSelected;

  const DateSelectionSection({
    super.key,
    required this.checkIn,
    required this.checkOut,
    required this.onDatesSelected,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Select Stay Dates',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: theme.textTheme.displayLarge?.color,
            fontFamily: 'Playfair Display',
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _buildDateField(
                context,
                'Check-in',
                checkIn,
                true,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _buildDateField(
                context,
                'Check-out',
                checkOut,
                false,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildDateField(
    BuildContext context,
    String label,
    DateTime? date,
    bool isCheckIn,
  ) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final bool isSelected = date != null;

    return InkWell(
      onTap: () => _selectDate(context, isCheckIn),
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        decoration: BoxDecoration(
          color: isDark ? AppTheme.darkSurfaceColor : Colors.white,
          border: Border.all(
            color: isSelected 
                ? AppTheme.accentColor 
                : (isDark ? Colors.white.withOpacity(0.1) : Colors.grey.withOpacity(0.1)),
            width: isSelected ? 1.5 : 1,
          ),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: isSelected 
                  ? AppTheme.accentColor.withOpacity(0.08) 
                  : Colors.black.withOpacity(0.02),
              blurRadius: 15,
              offset: const Offset(0, 8),
            )
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  isCheckIn ? Icons.login_rounded : Icons.logout_rounded,
                  size: 14,
                  color: isSelected ? AppTheme.accentColor : (isDark ? AppTheme.darkTextSecondary : Colors.grey.shade400),
                ),
                const SizedBox(width: 8),
                Text(
                  label,
                  style: TextStyle(
                    color: isSelected ? AppTheme.accentColor : (isDark ? AppTheme.darkTextSecondary : Colors.grey.shade500),
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              isSelected ? DateFormat('EEE, MMM dd').format(date) : 'Choose date',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                color: isSelected 
                    ? theme.textTheme.displayLarge?.color 
                    : (isDark ? Colors.white24 : Colors.grey.shade300),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _selectDate(BuildContext context, bool isCheckIn) async {
    final DateTime now = DateTime.now();
    final DateTime today = DateTime(now.year, now.month, now.day);

    DateTime firstDate;
    DateTime initialDate;

    if (isCheckIn) {
      firstDate = today;
      initialDate = checkIn ?? today;
    } else {
      firstDate = (checkIn ?? today).add(const Duration(days: 1));
      initialDate = checkOut ?? firstDate;
      
      if (checkIn == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Please select a check-in date first'),
            behavior: SnackBarBehavior.floating,
          ),
        );
        return;
      }
      
      if (initialDate.isBefore(firstDate)) {
        initialDate = firstDate;
      }
    }

    final theme = Theme.of(context);
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: firstDate,
      lastDate: today.add(const Duration(days: 365)),
      builder: (context, child) {
        return Theme(
          data: theme.copyWith(
            colorScheme: theme.colorScheme.copyWith(
              primary: AppTheme.accentColor,
              onPrimary: Colors.white,
              surface: theme.brightness == Brightness.dark ? AppTheme.darkSurfaceColor : Colors.white,
              onSurface: theme.textTheme.bodyLarge?.color,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      if (isCheckIn) {
        if (checkOut != null && !checkOut!.isAfter(picked)) {
          onDatesSelected(picked, picked.add(const Duration(days: 1)));
        } else {
          onDatesSelected(picked, checkOut);
        }
      } else {
        onDatesSelected(checkIn, picked);
      }
    }
  }
}
