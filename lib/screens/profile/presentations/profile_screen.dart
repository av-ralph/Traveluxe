import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:hotel_booking/providers/auth_provider.dart';
import 'package:hotel_booking/utils/app_routes.dart';
import 'package:hotel_booking/theme/app_theme.dart';
import 'package:hotel_booking/utils/responsive.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:share_plus/share_plus.dart';
import '../widgets/profile_header.dart';
import '../widgets/profile_item.dart';
import '../widgets/guest_content.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final appUser = auth.appUser;
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.colorScheme.background,
      appBar: AppBar(
        title: Text(
          'MY PROFILE',
          style: TextStyle(
            fontWeight: FontWeight.bold, 
            letterSpacing: 1.5, 
            fontSize: 18,
            fontFamily: 'Playfair Display',
            color: theme.textTheme.displayLarge?.color,
          ),
        ),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.transparent,
        iconTheme: IconThemeData(color: theme.textTheme.displayLarge?.color),
      ),
      body: auth.isAuthenticated 
        ? _buildProfileContent(context, auth, appUser)
        : const GuestContent(),
    );
  }

  Widget _buildProfileContent(BuildContext context, AuthProvider auth, dynamic appUser) {
    final theme = Theme.of(context);
    final isDesktop = Responsive.isDesktop(context);
    
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: isDesktop ? 800 : double.infinity),
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(24, 16, 24, isDesktop ? 40 : 100),
          physics: const BouncingScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ProfileHeader(
                appUser: appUser,
                email: auth.user?.email,
                isAdmin: auth.isAdmin,
              ),
              const SizedBox(height: 48),
              
              if (isDesktop)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildSectionLabel(context, 'MANAGEMENT'),
                          const SizedBox(height: 16),
                          ProfileItem(
                            icon: Icons.person_outline_rounded,
                            title: 'Personal Information',
                            subtitle: 'Edit your name, email, and profile photo',
                            onTap: () => Navigator.pushNamed(context, AppRoutes.editProfile),
                          ),
                          ProfileItem(
                            icon: Icons.receipt_long_rounded,
                            title: 'My Bookings',
                            subtitle: 'View and manage your hotel stays',
                            onTap: () => Navigator.pushNamed(context, AppRoutes.myBookings),
                          ),
                          ProfileItem(
                            icon: Icons.settings_rounded,
                            title: 'Settings',
                            subtitle: 'Manage your account preferences',
                            onTap: () {
                              Navigator.pushNamed(context, AppRoutes.settingsPage);
                            },
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 32),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildSectionLabel(context, 'ACCOUNT'),
                          const SizedBox(height: 16),
                          ProfileItem(
                            icon: Icons.security_rounded,
                            title: 'Security',
                            subtitle: 'Manage your password and protection',
                            onTap: () {
                              Navigator.pushNamed(context, AppRoutes.security);
                            },
                          ),
                          ProfileItem(
                            icon: Icons.share_rounded,
                            title: 'Invite Friends',
                            subtitle: 'Get discounts for every referral',
                            onTap: () {
                              Share.share('Check out Traveluxe for amazing hotel stays! https://traveluxe.app');
                            },
                          ),
                          ProfileItem(
                            icon: Icons.help_center_rounded,
                            title: 'Help & Support',
                            subtitle: 'Contact us or view FAQs',
                            onTap: () => _launchEmailSupport(),
                          ),
                        ],
                      ),
                    ),
                  ],
                )
              else
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildSectionLabel(context, 'MANAGEMENT'),
                    const SizedBox(height: 16),
                    ProfileItem(
                      icon: Icons.person_outline_rounded,
                      title: 'Personal Information',
                      subtitle: 'Edit your name, email, and profile photo',
                      onTap: () => Navigator.pushNamed(context, AppRoutes.editProfile),
                    ),
                    ProfileItem(
                      icon: Icons.receipt_long_rounded,
                      title: 'My Bookings',
                      subtitle: 'View and manage your hotel stays',
                      onTap: () => Navigator.pushNamed(context, AppRoutes.myBookings),
                    ),
                    ProfileItem(
                      icon: Icons.settings_rounded,
                      title: 'Settings',
                      subtitle: 'Manage your account preferences',
                      onTap: () {
                        Navigator.pushNamed(context, AppRoutes.settingsPage);
                      },
                    ),
                    const SizedBox(height: 24),
                    _buildSectionLabel(context, 'ACCOUNT'),
                    const SizedBox(height: 16),
                    ProfileItem(
                      icon: Icons.security_rounded,
                      title: 'Security',
                      subtitle: 'Manage your password and protection',
                      onTap: () {
                        Navigator.pushNamed(context, AppRoutes.security);
                      },
                    ),
                    ProfileItem(
                      icon: Icons.share_rounded,
                      title: 'Invite Friends',
                      subtitle: 'Get discounts for every referral',
                      onTap: () {
                        Share.share('Check out Traveluxe for amazing hotel stays! https://traveluxe.app');
                      },
                    ),
                    ProfileItem(
                      icon: Icons.help_center_rounded,
                      title: 'Help & Support',
                      subtitle: 'Contact us or view FAQs',
                      onTap: () => _launchEmailSupport(),
                    ),
                  ],
                ),
              
              const SizedBox(height: 48),
              Center(
                child: SizedBox(
                  width: isDesktop ? 300 : double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () async {
                      final confirmed = await _showLogoutDialog(context);
                      if (confirmed == true) {
                        await auth.signOut();
                      }
                    },
                    icon: const Icon(Icons.logout_rounded, size: 18),
                    label: const Text('LOG OUT', style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1)),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.redAccent,
                      side: const BorderSide(color: Colors.redAccent, width: 1.5),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'Version 1.0.0 (Build 1)',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: theme.brightness == Brightness.dark 
                      ? AppTheme.darkTextSecondary.withOpacity(0.5) 
                      : Colors.grey, 
                  fontSize: 12
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionLabel(BuildContext context, String label) {
    final theme = Theme.of(context);
    return Text(
      label,
      style: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.bold,
        color: theme.brightness == Brightness.dark 
            ? AppTheme.accentColor 
            : Colors.grey.shade400,
        letterSpacing: 1.5,
      ),
    );
  }

  Future<void> _launchEmailSupport() async {
    final Uri emailLaunchUri = Uri(
      scheme: 'mailto',
      path: 'support@traveluxe.com',
      queryParameters: {
        'subject': 'Traveluxe Support Request',
      },
    );

    if (await canLaunchUrl(emailLaunchUri)) {
      await launchUrl(emailLaunchUri);
    }
  }

  Future<bool?> _showLogoutDialog(BuildContext context) {
    final theme = Theme.of(context);
    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: theme.cardColor,
        surfaceTintColor: Colors.transparent,
        title: Text(
          'Logout', 
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: theme.textTheme.displayLarge?.color,
          )
        ),
        content: Text(
          'Are you sure you want to sign out from your account?',
          style: TextStyle(color: theme.textTheme.bodyMedium?.color),
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(
              'CANCEL', 
              style: TextStyle(
                color: theme.brightness == Brightness.dark 
                    ? AppTheme.darkTextSecondary 
                    : AppTheme.textSecondary, 
                fontWeight: FontWeight.w600
              )
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.redAccent,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: const Text('LOG OUT', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
    );
  }
}
