import 'package:flutter/material.dart';
import 'package:hotel_booking/theme/app_theme.dart';

class FavoriteLoading extends StatelessWidget {
  const FavoriteLoading({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: CircularProgressIndicator(
        color: AppTheme.accentColor,
      ),
    );
  }
}
