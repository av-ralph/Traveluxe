import 'package:flutter/material.dart';
import 'package:hotel_booking/theme/app_theme.dart';

class ProfileItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback onTap;
  final Color? color;

  const ProfileItem({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    required this.onTap,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final activeColor = theme.brightness == Brightness.dark ? AppTheme.accentColor : (color ?? AppTheme.primaryColor);
    
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: theme.dividerColor.withOpacity(0.05)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: activeColor.withOpacity(0.08),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(icon, color: activeColor, size: 22),
        ),
        title: Text(
          title, 
          style: TextStyle(
            fontWeight: FontWeight.w600, 
            fontSize: 15,
            color: theme.textTheme.displayLarge?.color,
          )
        ),
        subtitle: subtitle != null 
          ? Text(
              subtitle!, 
              style: TextStyle(
                color: theme.brightness == Brightness.dark ? AppTheme.darkTextSecondary : Colors.grey.shade500, 
                fontSize: 12
              )
            ) 
          : null,
        trailing: Icon(
          Icons.arrow_forward_ios_rounded, 
          size: 14, 
          color: theme.brightness == Brightness.dark ? Colors.white24 : Colors.grey.shade400
        ),
        onTap: onTap,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
    );
  }
}
