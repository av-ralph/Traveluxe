import 'package:flutter/material.dart';
import 'package:hotel_booking/theme/app_theme.dart';
import 'package:hotel_booking/models/user_model.dart';
import 'package:cached_network_image/cached_network_image.dart';

class ProfileHeader extends StatelessWidget {
  final AppUser? appUser;
  final String? email;
  final bool isAdmin;

  const ProfileHeader({
    super.key,
    required this.appUser,
    required this.email,
    required this.isAdmin,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Column(
      children: [
        Center(
          child: Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: AppTheme.accentColor.withOpacity(0.2), width: 4),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                )
              ],
            ),
            child: CircleAvatar(
              radius: 65,
              backgroundColor: isDark ? theme.cardColor : Colors.grey.shade100,
              backgroundImage: (appUser?.profileUrl != null && appUser!.profileUrl!.isNotEmpty)
                  ? CachedNetworkImageProvider(appUser!.profileUrl!)
                  : null,
              child: (appUser?.profileUrl == null || appUser!.profileUrl!.isEmpty)
                  ? Icon(Icons.person_rounded, size: 70, color: isDark ? Colors.white24 : Colors.grey.shade300)
                  : null,
            ),
          ),
        ),
        const SizedBox(height: 24),
        Text(
          appUser?.fullName != null && appUser!.fullName.isNotEmpty 
              ? appUser!.fullName 
              : 'Traveluxe Member',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            fontFamily: 'Playfair Display',
            color: theme.textTheme.displayLarge?.color ?? (isDark ? Colors.white : Colors.black),
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 6),
        Text(
          email != null && email!.isNotEmpty ? email! : 'guest@traveluxe.com',
          style: TextStyle(
            color: isDark ? AppTheme.darkTextSecondary : Colors.grey.shade500,
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
          textAlign: TextAlign.center,
        ),
        if (isAdmin) ...[
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            decoration: BoxDecoration(
              color: AppTheme.accentColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(30),
              border: Border.all(color: AppTheme.accentColor.withOpacity(0.3)),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.verified_user_rounded, color: AppTheme.accentColor, size: 14),
                SizedBox(width: 6),
                Text(
                  'ADMINISTRATOR',
                  style: TextStyle(
                    color: AppTheme.accentColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 11,
                    letterSpacing: 1,
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
