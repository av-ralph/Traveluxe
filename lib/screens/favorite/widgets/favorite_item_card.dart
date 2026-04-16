import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:hotel_booking/models/room_model.dart';
import 'package:hotel_booking/providers/favorite_provider.dart';
import 'package:hotel_booking/providers/review_provider.dart';
import 'package:hotel_booking/utils/app_utils.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:hotel_booking/screens/room/presentations/room_details_screen.dart';
import 'package:hotel_booking/theme/app_theme.dart';

class FavoriteItemCard extends StatefulWidget {
  final Room room;

  const FavoriteItemCard({super.key, required this.room});

  @override
  State<FavoriteItemCard> createState() => _FavoriteItemCardState();
}

class _FavoriteItemCardState extends State<FavoriteItemCard> {
  double _averageRating = 0.0;

  @override
  void initState() {
    super.initState();
    _loadRating();
  }

  Future<void> _loadRating() async {
    final reviewProvider = context.read<ReviewProvider>();
    await reviewProvider.loadReviews(widget.room.id);
    
    if (mounted) {
      final reviews = reviewProvider.reviews;
      if (reviews.isNotEmpty) {
        setState(() {
          _averageRating = reviews.map((r) => r.rating).reduce((a, b) => a + b) / reviews.length;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => RoomDetailsScreen(room: widget.room)),
      ),
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          color: theme.cardColor,
          borderRadius: BorderRadius.circular(28),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Stack(
                children: [
                  Hero(
                    tag: 'fav_room_${widget.room.id}',
                    child: CachedNetworkImage(
                      imageUrl: widget.room.imageUrl ?? '',
                      height: 200,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      placeholder: (context, url) => Container(color: theme.dividerColor.withOpacity(0.1)),
                      errorWidget: (context, url, error) => Container(
                        height: 200,
                        color: theme.dividerColor.withOpacity(0.1),
                        child: Icon(Icons.hotel_rounded, color: theme.brightness == Brightness.dark ? Colors.white24 : Colors.grey, size: 40),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 16,
                    left: 16,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: widget.room.isAvailable 
                            ? const Color(0xFF4CAF50).withOpacity(0.9) 
                            : const Color(0xFFFFB000).withOpacity(0.9),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        widget.room.isAvailable ? 'AVAILABLE' : 'FULLY BOOKED',
                        style: TextStyle(
                          color: widget.room.isAvailable ? Colors.white : Colors.black,
                          fontSize: 10,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 16,
                    right: 16,
                    child: GestureDetector(
                      onTap: () {
                        context.read<FavoriteProvider>().toggleFavorite(widget.room);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text("${widget.room.name} removed from wishlist"),
                            action: SnackBarAction(
                              label: 'UNDO',
                              textColor: AppTheme.accentColor,
                              onPressed: () => context.read<FavoriteProvider>().toggleFavorite(widget.room),
                            ),
                            behavior: SnackBarBehavior.floating,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            backgroundColor: theme.brightness == Brightness.dark ? AppTheme.darkSurfaceColor : AppTheme.primaryColor,
                          ),
                        );
                      },
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: theme.brightness == Brightness.dark 
                              ? AppTheme.darkSurfaceColor.withOpacity(0.9) 
                              : Colors.white.withOpacity(0.9),
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.1),
                              blurRadius: 8,
                            )
                          ],
                        ),
                        child: const Icon(Icons.favorite_rounded, color: Color(0xFFFF5A5F), size: 22),
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 16,
                    left: 16,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: theme.brightness == Brightness.dark ? AppTheme.darkSurfaceColor : Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 8,
                          )
                        ],
                      ),
                      child: Text(
                        '${AppUtils.formatPrice(widget.room.price)}/night',
                        style: TextStyle(
                          color: theme.textTheme.bodyLarge?.color,
                          fontWeight: FontWeight.w900,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            widget.room.name,
                            style: TextStyle(
                              fontWeight: FontWeight.w800, 
                              fontSize: 20,
                              letterSpacing: -0.5,
                              color: theme.textTheme.displayLarge?.color,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.orange.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.star_rounded, color: Colors.orange, size: 16),
                              const SizedBox(width: 4),
                              Text(
                                _averageRating > 0 ? _averageRating.toStringAsFixed(1) : 'New',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFFE67E22),
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(Icons.location_on_rounded, size: 16, color: AppTheme.accentColor),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            widget.room.location ?? 'Philippines',
                            style: TextStyle(
                              color: theme.brightness == Brightness.dark 
                                  ? AppTheme.darkTextSecondary 
                                  : Colors.grey.shade600,
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
