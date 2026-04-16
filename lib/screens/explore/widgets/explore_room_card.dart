import 'package:flutter/material.dart';
import 'package:hotel_booking/models/room_model.dart';
import 'package:hotel_booking/providers/room_provider.dart';
import 'package:hotel_booking/providers/review_provider.dart';
import 'package:hotel_booking/screens/room/presentations/room_details_screen.dart';
import 'package:hotel_booking/theme/app_theme.dart';
import 'package:hotel_booking/utils/app_utils.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:provider/provider.dart';
import 'package:flutter/services.dart';

class ExploreRoomCard extends StatefulWidget {
  final Room room;
  const ExploreRoomCard({super.key, required this.room});

  @override
  State<ExploreRoomCard> createState() => _ExploreRoomCardState();
}

class _ExploreRoomCardState extends State<ExploreRoomCard> {
  double _averageRating = 0.0;

  @override
  void initState() {
    super.initState();
    _loadRating();
  }

  Future<void> _loadRating() async {
    try {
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
    } catch (e) {
      debugPrint('Error loading rating for card: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Consumer<RoomProvider>(
      builder: (context, provider, _) {
        final isFav = provider.isFavorite(widget.room.id);

        return GestureDetector(
          onTap: () => _navigateToDetails(context),
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              color: theme.cardColor,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.06),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                )
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Image Section with Overlays
                  Expanded(
                    flex: 11,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        Hero(
                          tag: 'explore_room_${widget.room.id}',
                          child: CachedNetworkImage(
                            imageUrl: widget.room.imageUrl ?? '',
                            fit: BoxFit.cover,
                            placeholder: (context, url) => Container(color: theme.dividerColor.withOpacity(0.1)),
                            errorWidget: (context, url, error) => Container(color: theme.dividerColor.withOpacity(0.1)),
                          ),
                        ),
                        
                        // Status Badge (Availability)
                        Positioned(
                          top: 12,
                          left: 12,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: widget.room.isAvailable
                                  ? const Color(0xFF4CAF50)
                                  : const Color(0xFFFFB000),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              widget.room.isAvailable ? 'AVAILABLE' : 'FULLY BOOKED',
                              style: const TextStyle(
                                color: Colors.black,
                                fontSize: 9,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ),
                        ),
                        // Favorite Button
                        Positioned(
                          top: 12,
                          right: 12,
                          child: GestureDetector(
                            onTap: () {
                              HapticFeedback.mediumImpact();
                              provider.toggleFavorite(widget.room.id);
                            },
                            child: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: theme.brightness == Brightness.dark 
                                    ? AppTheme.darkSurfaceColor.withOpacity(0.9) 
                                    : Colors.white.withOpacity(0.9),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                isFav ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                                color: isFav ? const Color(0xFFFF5A5F) : (theme.brightness == Brightness.dark ? Colors.white38 : Colors.grey),
                                size: 20,
                              ),
                            ),
                          ),
                        ),
                        // Price Tag
                        Positioned(
                          bottom: 12,
                          left: 12,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                            decoration: BoxDecoration(
                              color: theme.brightness == Brightness.dark ? AppTheme.darkSurfaceColor : Colors.white,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: RichText(
                              text: TextSpan(
                                children: [
                                  TextSpan(
                                    text: '₱${widget.room.price.toInt()}',
                                    style: TextStyle(
                                      color: theme.textTheme.bodyLarge?.color,
                                      fontWeight: FontWeight.w900,
                                      fontSize: 16,
                                    ),
                                  ),
                                  TextSpan(
                                    text: ' /night',
                                    style: TextStyle(
                                      color: theme.brightness == Brightness.dark ? AppTheme.darkTextSecondary : Colors.grey.shade600,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Details Section
                  Expanded(
                    flex: 9,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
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
                                    fontSize: 17,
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
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(Icons.star_rounded, color: Colors.orange, size: 14),
                                    const SizedBox(width: 2),
                                    Text(
                                      _averageRating > 0 ? _averageRating.toStringAsFixed(1) : 'New',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 11,
                                        color: Colors.orange,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              const Icon(Icons.location_on_rounded, size: 14, color: AppTheme.accentColor),
                              const SizedBox(width: 4),
                              Expanded(
                                child: Text(
                                  widget.room.location ?? "Philippines",
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: theme.brightness == Brightness.dark ? AppTheme.darkTextSecondary : Colors.grey.shade500,
                                    fontWeight: FontWeight.w500,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              )
                            ],
                          ),
                          const Spacer(),
                          Row(
                            children: [
                              _buildAmenityIcon(context, Icons.wifi_rounded),
                              _buildAmenityIcon(context, Icons.ac_unit_rounded),
                              _buildAmenityIcon(context, Icons.waves_rounded),
                              const Spacer(),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                                decoration: BoxDecoration(
                                  color: theme.brightness == Brightness.dark ? AppTheme.accentColor : const Color(0xFF1A1A1A),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Row(
                                  children: [
                                    Text(
                                      'View',
                                      style: TextStyle(
                                        color: theme.brightness == Brightness.dark ? Colors.black : Colors.white,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 12,
                                      ),
                                    ),
                                    const SizedBox(width: 4),
                                    Icon(
                                      Icons.arrow_forward_rounded, 
                                      size: 14, 
                                      color: theme.brightness == Brightness.dark ? Colors.black : Colors.white
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildAmenityIcon(BuildContext context, IconData icon) {
    final theme = Theme.of(context);
    return Container(
      margin: const EdgeInsets.only(right: 6),
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: theme.brightness == Brightness.dark ? Colors.white.withOpacity(0.05) : const Color(0xFFF5F5F5),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Icon(
        icon, 
        size: 14, 
        color: theme.brightness == Brightness.dark ? AppTheme.darkTextSecondary : Colors.grey.shade600
      ),
    );
  }

  void _navigateToDetails(BuildContext context) {
    HapticFeedback.lightImpact();
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => RoomDetailsScreen(room: widget.room)),
    );
  }
}
