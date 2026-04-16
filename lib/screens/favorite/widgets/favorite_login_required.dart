import 'package:flutter/material.dart';
import 'package:hotel_booking/utils/app_routes.dart';
import 'package:hotel_booking/theme/app_theme.dart';

class FavoriteLoginRequired extends StatelessWidget {
  const FavoriteLoginRequired({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: theme.cardColor,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.04),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Icon(
                Icons.favorite_outline, 
                size: 80, 
                color: theme.brightness == Brightness.dark ? Colors.white24 : Colors.grey[300]
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Login to save favorites',
              style: TextStyle(
                fontSize: 20, 
                fontWeight: FontWeight.bold,
                color: theme.textTheme.displayLarge?.color,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Sign in to sync your favorite hotels across all your devices.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: theme.brightness == Brightness.dark ? AppTheme.darkTextSecondary : Colors.grey, 
                fontSize: 15
              ),
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: () => Navigator.pushNamed(context, AppRoutes.login),
              style: ElevatedButton.styleFrom(
                backgroundColor: theme.brightness == Brightness.dark ? AppTheme.accentColor : AppTheme.primaryColor,
                foregroundColor: Colors.white,
                minimumSize: const Size(double.infinity, 56),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                elevation: 0,
              ),
              child: const Text('LOGIN TO CONTINUE', style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1)),
            ),
          ],
        ),
      ),
    );
  }
}
