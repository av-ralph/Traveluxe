import 'package:flutter/material.dart';
import 'package:hotel_booking/models/room_model.dart';
import 'package:hotel_booking/theme/app_theme.dart';
import 'package:hotel_booking/providers/review_provider.dart';
import 'package:hotel_booking/providers/favorite_provider.dart';
import 'package:provider/provider.dart';

class RoomHeader extends StatelessWidget {
  final Room room;
  final VoidCallback onShare;
  final VoidCallback onFavorite;

  const RoomHeader({
    super.key,
    required this.room,
    required this.onShare,
    required this.onFavorite,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(32),
          bottomRight: Radius.circular(32),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      room.name,
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: theme.textTheme.displayLarge?.color,
                        fontFamily: 'Playfair Display',
                        letterSpacing: -0.5,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(
                          Icons.location_on_rounded,
                          size: 18,
                          color: AppTheme.accentColor,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            room.location ?? 'Philippines',
                            style: TextStyle(
                              color: theme.brightness == Brightness.dark 
                                  ? AppTheme.darkTextSecondary 
                                  : Colors.grey[600],
                              fontSize: 15,
                              fontWeight: FontWeight.w500,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              Row(
                children: [
                  _buildActionButton(context, Icons.share_rounded, onShare),
                  const SizedBox(width: 12),
                  Consumer<FavoriteProvider>(
                    builder: (context, provider, _) {
                      final isFav = provider.isFavorite(room.id);
                      return _buildActionButton(
                        context,
                        isFav ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                        onFavorite,
                        iconColor: isFav ? const Color(0xFFFF5A5F) : null,
                      );
                    },
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Consumer<ReviewProvider>(
                builder: (context, provider, _) {
                  final reviews = provider.reviews;
                  double averageRating = 0;
                  if (reviews.isNotEmpty) {
                    averageRating = reviews.map((r) => r.rating).reduce((a, b) => a + b) / reviews.length;
                  }
                  
                  return _buildBadge(
                    context,
                    Icons.star_rounded, 
                    '${averageRating.toStringAsFixed(1)} (${reviews.length} reviews)', 
                    Colors.orange.shade700, 
                    Colors.orange.withOpacity(0.1)
                  );
                },
              ),
              const SizedBox(width: 12),
              if (!room.isAvailable)
                _buildBadge(
                  context,
                  Icons.error_outline_rounded, 
                  'FULLY BOOKED',
                  Colors.red.shade700, 
                  Colors.red.withOpacity(0.1)
                )
              else
                _buildBadge(
                  context,
                  Icons.check_circle_outline_rounded, 
                  'AVAILABLE', 
                  Colors.green.shade700, 
                  Colors.green.withOpacity(0.1)
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton(BuildContext context, IconData icon, VoidCallback onTap, {Color? iconColor}) {
    final theme = Theme.of(context);
    return Container(
      decoration: BoxDecoration(
        color: theme.brightness == Brightness.dark 
            ? Colors.white.withOpacity(0.05) 
            : AppTheme.bgColor,
        borderRadius: BorderRadius.circular(14),
      ),
      child: IconButton(
        onPressed: onTap,
        icon: Icon(icon),
        color: iconColor ?? theme.textTheme.displayLarge?.color,
        iconSize: 20,
      ),
    );
  }

  Widget _buildBadge(BuildContext context, IconData icon, String label, Color textColor, Color bgColor) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: textColor),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              color: textColor,
              fontSize: 12,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.2,
            ),
          ),
        ],
      ),
    );
  }
}
