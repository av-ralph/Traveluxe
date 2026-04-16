import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:hotel_booking/providers/auth_provider.dart';
import 'package:hotel_booking/providers/favorite_provider.dart';
import 'package:hotel_booking/theme/app_theme.dart';
import 'package:hotel_booking/utils/responsive.dart';
import '../widgets/favorite_empty_state.dart';
import '../widgets/favorite_login_required.dart';
import '../widgets/favorite_loading.dart';
import '../widgets/favorite_error_state.dart';
import '../widgets/favorite_list.dart';

class FavoriteScreen extends StatefulWidget {
  const FavoriteScreen({super.key});

  @override
  State<FavoriteScreen> createState() => _FavoriteScreenState();
}

class _FavoriteScreenState extends State<FavoriteScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _refreshData();
    });
  }

  void _refreshData() {
    if (!mounted) return;
    final authProvider = context.read<AuthProvider>();
    if (authProvider.isAuthenticated) {
      context.read<FavoriteProvider>().fetchFavorites();
    }
  }

  void _showOptions(BuildContext context) {
    final favProvider = context.read<FavoriteProvider>();
    final theme = Theme.of(context);
    
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: BoxDecoration(
          color: theme.cardColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        ),
        padding: const EdgeInsets.symmetric(vertical: 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: theme.brightness == Brightness.dark 
                    ? Colors.white.withOpacity(0.1) 
                    : Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Favorite Options',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: theme.textTheme.displayLarge?.color,
              ),
            ),
            const SizedBox(height: 16),
            ListTile(
              leading: Icon(
                Icons.refresh_rounded, 
                color: theme.brightness == Brightness.dark ? AppTheme.accentColor : AppTheme.primaryColor
              ),
              title: Text('Refresh List', style: TextStyle(color: theme.textTheme.bodyLarge?.color)),
              onTap: () {
                Navigator.pop(context);
                favProvider.fetchFavorites();
              },
            ),
            ListTile(
              leading: const Icon(Icons.delete_sweep_rounded, color: Colors.redAccent),
              title: Text('Clear All Favorites', style: TextStyle(color: theme.textTheme.bodyLarge?.color)),
              onTap: () {
                Navigator.pop(context);
                _confirmClearAll(context);
              },
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  void _confirmClearAll(BuildContext context) {
    final theme = Theme.of(context);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: theme.cardColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Clear Wishlist?', style: TextStyle(color: theme.textTheme.displayLarge?.color)),
        content: Text(
          'Are you sure you want to remove all saved hotels from your favorites?',
          style: TextStyle(color: theme.textTheme.bodyMedium?.color),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Cancel', 
              style: TextStyle(
                color: theme.brightness == Brightness.dark 
                    ? AppTheme.darkTextSecondary 
                    : Colors.grey.shade600
              )
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('This feature is coming soon!')),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: const Text('Clear All'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDesktop = Responsive.isDesktop(context);
    
    return Scaffold(
      backgroundColor: theme.colorScheme.background,
      body: SafeArea(
        child: Consumer2<AuthProvider, FavoriteProvider>(
          builder: (context, auth, favProvider, child) {
            Widget content;
            if (!auth.isAuthenticated) {
              content = const FavoriteLoginRequired();
            } else if (favProvider.isLoading && favProvider.favoriteRooms.isEmpty) {
              content = const FavoriteLoading();
            } else if (favProvider.error != null && favProvider.favoriteRooms.isEmpty) {
              content = FavoriteErrorState(
                onRetry: () => favProvider.fetchFavorites(),
              );
            } else if (favProvider.favoriteRooms.isEmpty) {
              content = const FavoriteEmptyState();
            } else {
              content = FavoriteList(rooms: favProvider.favoriteRooms);
            }

            return Center(
              child: Container(
                width: double.infinity,
                constraints: BoxConstraints(
                  maxWidth: isDesktop ? 1200 : double.infinity,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildAppBar(context, favProvider.favoriteRooms.length),
                    Expanded(
                      child: content,
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildAppBar(BuildContext context, int count) {
    final theme = Theme.of(context);
    final isDesktop = Responsive.isDesktop(context);
    
    return Container(
      padding: EdgeInsets.fromLTRB(24, isDesktop ? 40 : 20, 24, 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'My Favorites',
                style: theme.textTheme.displayLarge?.copyWith(
                  fontSize: isDesktop ? 36 : 28,
                  fontWeight: FontWeight.bold,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '$count ${count == 1 ? 'place' : 'places'} saved',
                style: TextStyle(
                  color: theme.brightness == Brightness.dark 
                      ? AppTheme.darkTextSecondary 
                      : Colors.grey.shade600,
                  fontSize: isDesktop ? 16 : 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          Container(
            decoration: BoxDecoration(
              color: theme.cardColor,
              borderRadius: BorderRadius.circular(15),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: IconButton(
              icon: Icon(Icons.more_vert_rounded, color: theme.textTheme.displayLarge?.color),
              onPressed: () => _showOptions(context),
            ),
          ),
        ],
      ),
    );
  }
}
