import 'package:flutter/material.dart';
import 'package:hotel_booking/models/room_model.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:hotel_booking/theme/app_theme.dart';
import 'date_selection_section.dart';

class AboutSection extends StatelessWidget {
  final Room room;
  final DateTime? checkIn;
  final DateTime? checkOut;
  final Function(DateTime?, DateTime?) onDatesSelected;

  const AboutSection({
    super.key,
    required this.room,
    this.checkIn,
    this.checkOut,
    required this.onDatesSelected,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // About section
          _buildSectionHeader(context, 'About This Stay'),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: theme.cardColor,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: theme.dividerColor.withOpacity(0.1)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.02),
                  blurRadius: 15,
                  offset: const Offset(0, 8),
                )
              ],
            ),
            child: Text(
              room.description,
              style: TextStyle(
                fontSize: 15,
                height: 1.7,
                color: theme.brightness == Brightness.dark 
                    ? AppTheme.darkTextSecondary 
                    : Colors.grey.shade700,
                letterSpacing: 0.2,
              ),
            ),
          ),
          const SizedBox(height: 32),

          // Amenities section
          _buildSectionHeader(context, 'Exclusive Amenities'),
          const SizedBox(height: 16),
          if (room.amenities.isNotEmpty)
            GridView.builder(
              shrinkWrap: true,
              padding: EdgeInsets.zero,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 14,
                mainAxisSpacing: 14,
                childAspectRatio: 3.2,
              ),
              itemCount: room.amenities.length,
              itemBuilder: (context, index) {
                final amenity = room.amenities[index];
                return Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    color: theme.cardColor,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: theme.dividerColor.withOpacity(0.08)),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.03),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Icon(
                        _getAmenityIcon(amenity),
                        size: 18,
                        color: AppTheme.accentColor,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          amenity,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: theme.textTheme.bodyLarge?.color,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                );
              },
            )
          else
            _buildEmptyState(context, 'No amenities listed'),
          
          const SizedBox(height: 32),

          // Date selection section
          DateSelectionSection(
            checkIn: checkIn,
            checkOut: checkOut,
            onDatesSelected: onDatesSelected,
          ),
          
          const SizedBox(height: 32),

          // Location section
          _buildSectionHeader(context, 'The Location'),
          const SizedBox(height: 16),
          _buildMapCard(context),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.only(left: 4),
            child: Row(
              children: [
                const Icon(Icons.location_on_rounded, size: 14, color: AppTheme.accentColor),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    room.location ?? 'Philippines',
                    style: TextStyle(
                      color: theme.brightness == Brightness.dark 
                          ? AppTheme.darkTextSecondary 
                          : Colors.grey.shade500,
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMapCard(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      height: 220,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: theme.dividerColor.withOpacity(0.1)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 20,
            offset: const Offset(0, 10),
          )
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: FlutterMap(
          options: MapOptions(
            initialCenter: LatLng(
              room.latitude ?? 14.5995,
              room.longitude ?? 120.9842,
            ),
            initialZoom: 15,
            interactionOptions: const InteractionOptions(
              flags: 239,
            ),
            onTap: (_, __) async {
              final lat = room.latitude ?? 14.5995;
              final lng = room.longitude ?? 120.9842;
              final url = 'https://www.google.com/maps/search/?api=1&query=$lat,$lng';
              if (await canLaunchUrl(Uri.parse(url))) {
                await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
              }
            },
          ),
          children: [
            TileLayer(
              urlTemplate: theme.brightness == Brightness.dark
                  ? 'https://{s}.basemaps.cartocdn.com/dark_all/{z}/{x}/{y}{r}.png'
                  : 'https://{s}.tile.openstreetmap.fr/hot/{z}/{x}/{y}.png',
              subdomains: const ['a', 'b', 'c'],
              userAgentPackageName: 'com.hotelbooking.app',
            ),
            MarkerLayer(
              markers: [
                Marker(
                  point: LatLng(
                    room.latitude ?? 14.5995,
                    room.longitude ?? 120.9842,
                  ),
                  width: 40,
                  height: 40,
                  child: const Icon(Icons.location_on_rounded, color: AppTheme.accentColor, size: 40),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title) {
    final theme = Theme.of(context);
    return Text(
      title,
      style: TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.bold,
        color: theme.textTheme.displayLarge?.color,
        fontFamily: 'Playfair Display',
        letterSpacing: 0.5,
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context, String message) {
    final theme = Theme.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: theme.dividerColor.withOpacity(0.1)),
      ),
      child: Center(
        child: Text(
          message,
          style: TextStyle(
            color: theme.brightness == Brightness.dark 
                ? AppTheme.darkTextSecondary.withOpacity(0.5) 
                : Colors.grey.shade400, 
            fontSize: 14
          ),
        ),
      ),
    );
  }

  IconData _getAmenityIcon(String amenity) {
    switch (amenity.toLowerCase()) {
      case 'wifi': return Icons.wifi_rounded;
      case 'parking': return Icons.local_parking_rounded;
      case 'pool': return Icons.pool_rounded;
      case 'gym': return Icons.fitness_center_rounded;
      case 'restaurant': return Icons.restaurant_rounded;
      case 'spa': return Icons.spa_rounded;
      case 'bar': return Icons.local_bar_rounded;
      case 'laundry': return Icons.local_laundry_service_rounded;
      case 'air conditioning': return Icons.ac_unit_rounded;
      case 'tv': return Icons.tv_rounded;
      case 'kitchen': return Icons.kitchen_rounded;
      case 'balcony': return Icons.balcony_rounded;
      case 'pet friendly': return Icons.pets_rounded;
      default: return Icons.check_circle_outline_rounded;
    }
  }
}
