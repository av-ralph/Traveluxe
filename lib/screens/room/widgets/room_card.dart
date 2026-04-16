import 'package:flutter/material.dart';
import 'package:hotel_booking/models/room_model.dart';
import 'package:hotel_booking/screens/room/presentations/room_details_screen.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:hotel_booking/utils/app_utils.dart';
import 'package:hotel_booking/providers/room_provider.dart';
import 'package:hotel_booking/providers/review_provider.dart';
import 'package:provider/provider.dart';
import 'package:hotel_booking/theme/app_theme.dart';

class RoomCard extends StatefulWidget {
  final Room room;
  final bool isRecommended;
  final bool isGrid;

  const RoomCard({
    super.key,
    required this.room,
    this.isRecommended = false,
    this.isGrid = false,
  });

  @override
  State<RoomCard> createState() => _RoomCardState();
}

class _RoomCardState extends State<RoomCard> {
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
    if (widget.isGrid) {
      return _buildGridCard(context);
    }
    return widget.isRecommended ? _buildRecommendedCard(context) : _buildNearbyCard(context);
  }

  Widget _buildGridCard(BuildContext context) {
    final theme = Theme.of(context);
    return GestureDetector(
      onTap: () => _navigateToDetails(context),
      child: Container(
        decoration: BoxDecoration(
          color: theme.cardColor,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 15,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
                  child: AspectRatio(
                    aspectRatio: 1.1,
                    child: CachedNetworkImage(
                      imageUrl: widget.room.imageUrl ?? '',
                      fit: BoxFit.cover,
                      placeholder: (context, url) => Container(color: theme.dividerColor.withOpacity(0.1)),
                      errorWidget: (context, url, error) => const Icon(Icons.error),
                    ),
                  ),
                ),
                if (!widget.room.isAvailable) _buildFullyBookedOverlay(radius: 24),
                Positioned(
                  top: 12,
                  right: 12,
                  child: _buildFavoriteIcon(context, size: 32, iconSize: 18),
                ),
                Positioned(
                  bottom: 12,
                  left: 12,
                  child: _buildDiscountTag(),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(14),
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
                            fontWeight: FontWeight.bold, 
                            fontSize: 15, 
                            letterSpacing: -0.2,
                            color: theme.textTheme.bodyLarge?.color,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      _buildRatingRow(context, _averageRating > 0 ? _averageRating.toStringAsFixed(1) : 'New'),
                    ],
                  ),
                  const SizedBox(height: 6),
                  _buildLocationRow(context, widget.room.location ?? 'Philippines'),
                  const SizedBox(height: 10),
                  RichText(
                    text: TextSpan(
                      children: [
                        TextSpan(
                          text: AppUtils.formatPrice(widget.room.price),
                          style: const TextStyle(
                            color: AppTheme.accentColor,
                            fontWeight: FontWeight.w900,
                            fontSize: 16,
                          ),
                        ),
                        TextSpan(
                          text: ' /Day',
                          style: TextStyle(
                            color: theme.brightness == Brightness.dark 
                                ? AppTheme.darkTextSecondary 
                                : Colors.grey.shade400, 
                            fontSize: 11, 
                            fontWeight: FontWeight.w500
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecommendedCard(BuildContext context) {
    final theme = Theme.of(context);
    return GestureDetector(
      onTap: () => _navigateToDetails(context),
      child: Container(
        width: 240,
        decoration: BoxDecoration(
          color: theme.cardColor,
          borderRadius: BorderRadius.circular(28),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(28),
                  child: CachedNetworkImage(
                    imageUrl: widget.room.imageUrl ?? '',
                    height: 160,
                    width: 240,
                    fit: BoxFit.cover,
                  ),
                ),
                if (!widget.room.isAvailable) _buildFullyBookedOverlay(radius: 28),
                Positioned(
                  top: 14,
                  right: 14,
                  child: _buildFavoriteIcon(context),
                ),
                Positioned(
                  bottom: 14,
                  left: 14,
                  child: _buildDiscountTag(),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(16),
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
                            fontWeight: FontWeight.bold, 
                            fontSize: 17, 
                            letterSpacing: -0.4,
                            color: theme.textTheme.bodyLarge?.color,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      _buildRatingRow(context, _averageRating > 0 ? _averageRating.toStringAsFixed(1) : 'New'),
                    ],
                  ),
                  const SizedBox(height: 6),
                  _buildLocationRow(context, widget.room.location ?? 'Philippines'),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        AppUtils.formatPrice(widget.room.price),
                        style: const TextStyle(
                          color: AppTheme.accentColor,
                          fontWeight: FontWeight.w900,
                          fontSize: 18,
                        ),
                      ),
                      Text(
                        '/ Day',
                        style: TextStyle(
                          color: theme.brightness == Brightness.dark 
                              ? AppTheme.darkTextSecondary 
                              : Colors.grey.shade400, 
                          fontSize: 12, 
                          fontWeight: FontWeight.w600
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
    );
  }

  Widget _buildNearbyCard(BuildContext context) {
    final theme = Theme.of(context);
    return GestureDetector(
      onTap: () => _navigateToDetails(context),
      child: Container(
        margin: const EdgeInsets.only(bottom: 18),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: theme.cardColor,
          borderRadius: BorderRadius.circular(28),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 15,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Row(
          children: [
            Stack(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: CachedNetworkImage(
                    imageUrl: widget.room.imageUrl ?? '',
                    height: 110,
                    width: 110,
                    fit: BoxFit.cover,
                  ),
                ),
                if (!widget.room.isAvailable) _buildFullyBookedOverlay(width: 110, height: 110, radius: 20, fontSize: 10),
                Positioned(
                  top: 8,
                  right: 8,
                  child: _buildFavoriteIcon(context, size: 26, iconSize: 14),
                ),
              ],
            ),
            const SizedBox(width: 18),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildDiscountTag(),
                      _buildRatingRow(context, _averageRating > 0 ? _averageRating.toStringAsFixed(1) : 'New'),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    widget.room.name,
                    style: TextStyle(
                      fontWeight: FontWeight.bold, 
                      fontSize: 17, 
                      letterSpacing: -0.3,
                      color: theme.textTheme.bodyLarge?.color,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 6),
                  _buildLocationRow(context, widget.room.location ?? 'Philippines'),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Text(
                        AppUtils.formatPrice(widget.room.price),
                        style: const TextStyle(
                          color: AppTheme.accentColor,
                          fontWeight: FontWeight.w900,
                          fontSize: 18,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '/ Day',
                        style: TextStyle(
                          color: theme.brightness == Brightness.dark 
                              ? AppTheme.darkTextSecondary 
                              : Colors.grey.shade400, 
                          fontSize: 12, 
                          fontWeight: FontWeight.w500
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
    );
  }

  Widget _buildFullyBookedOverlay({double? width, double? height, required double radius, double fontSize = 12}) {
    return Positioned.fill(
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: Colors.black.withOpacity(0.4),
          borderRadius: BorderRadius.circular(radius),
        ),
        child: Center(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            decoration: BoxDecoration(
              color: const Color(0xFFFFB000),
              borderRadius: BorderRadius.circular(8),
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 8)],
            ),
            child: Text(
              'FULLY BOOKED',
              style: TextStyle(color: Colors.black, fontWeight: FontWeight.w900, fontSize: fontSize, letterSpacing: 0.5),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRatingRow(BuildContext context, String rating) {
    final theme = Theme.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.star_rounded, color: Color(0xFFFFB000), size: 18),
        const SizedBox(width: 3),
        Text(
          rating, 
          style: TextStyle(
            fontSize: 13, 
            fontWeight: FontWeight.w800, 
            color: theme.textTheme.bodyLarge?.color,
          )
        ),
      ],
    );
  }

  Widget _buildLocationRow(BuildContext context, String location) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Icon(
          Icons.location_on_rounded, 
          color: theme.brightness == Brightness.dark 
              ? AppTheme.darkTextSecondary.withOpacity(0.5) 
              : Colors.grey.shade400, 
          size: 14
        ),
        const SizedBox(width: 4),
        Expanded(
          child: Text(
            location,
            style: TextStyle(
              color: theme.brightness == Brightness.dark 
                  ? AppTheme.darkTextSecondary 
                  : Colors.grey.shade500, 
              fontSize: 12, 
              fontWeight: FontWeight.w500
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  Widget _buildFavoriteIcon(BuildContext context, {double size = 36, double iconSize = 20}) {
    final theme = Theme.of(context);
    return Consumer<RoomProvider>(
      builder: (context, roomProvider, child) {
        final isFav = roomProvider.isFavorite(widget.room.id);
        return GestureDetector(
          onTap: () => roomProvider.toggleFavorite(widget.room.id),
          child: Container(
            height: size,
            width: size,
            decoration: BoxDecoration(
              color: theme.brightness == Brightness.dark 
                  ? AppTheme.darkSurfaceColor.withOpacity(0.9) 
                  : Colors.white.withOpacity(0.9),
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Center(
              child: Icon(
                isFav ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                color: isFav ? const Color(0xFFFF5A5F) : (theme.brightness == Brightness.dark ? Colors.white : const Color(0xFF2D3436)),
                size: iconSize,
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildDiscountTag() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFF2D3436).withOpacity(0.8),
        borderRadius: BorderRadius.circular(10),
      ),
      child: const Text(
        '10% Off',
        style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 0.5),
      ),
    );
  }

  void _navigateToDetails(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => RoomDetailsScreen(room: widget.room)),
    );
  }
}
