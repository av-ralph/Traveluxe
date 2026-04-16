import 'dart:io';
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:image_picker/image_picker.dart';
import 'package:hotel_booking/models/room_model.dart';
import 'package:hotel_booking/theme/app_theme.dart';

class GallerySection extends StatefulWidget {
  final Room room;
  final Function(String) onImageAdded;

  const GallerySection({
    super.key,
    required this.room,
    required this.onImageAdded,
  });

  @override
  State<GallerySection> createState() => _GallerySectionState();
}

class _GallerySectionState extends State<GallerySection> {
  final ImagePicker _picker = ImagePicker();
  List<String> _userAddedImages = [];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final List<String> images = [
      ...widget.room.imageUrls.isNotEmpty
          ? widget.room.imageUrls
          : (widget.room.imageUrl != null ? [widget.room.imageUrl!] : []),
      ..._userAddedImages,
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header with title and add photo button
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Gallery',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: theme.textTheme.displayLarge?.color,
                      fontFamily: 'Playfair Display',
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${images.length} photos available',
                    style: TextStyle(
                      color: theme.brightness == Brightness.dark 
                          ? AppTheme.darkTextSecondary 
                          : Colors.grey[500],
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
              TextButton.icon(
                onPressed: () async {
                  try {
                    final XFile? image = await _picker.pickImage(
                      source: ImageSource.gallery,
                      imageQuality: 70,
                    );
                    if (image != null && mounted) {
                      setState(() {
                        _userAddedImages.add(image.path);
                      });
                      widget.onImageAdded(image.path);
                      if (mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: const Text('Photo added to view'),
                            behavior: SnackBarBehavior.floating,
                            backgroundColor: theme.brightness == Brightness.dark ? AppTheme.accentColor : AppTheme.primaryColor,
                          ),
                        );
                      }
                    }
                  } catch (e) {
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Error: $e'),
                          backgroundColor: Colors.redAccent,
                        ),
                      );
                    }
                  }
                },
                icon: const Icon(
                  Icons.add_a_photo_outlined,
                  color: AppTheme.accentColor,
                  size: 18,
                ),
                label: const Text(
                  'Add Photo',
                  style: TextStyle(
                    color: AppTheme.accentColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  backgroundColor: AppTheme.accentColor.withOpacity(0.1),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          if (images.isEmpty)
            _buildEmptyState(context)
          else
            GridView.builder(
              key: const ValueKey('gallery_grid'),
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                childAspectRatio: 1,
              ),
              itemCount: images.length,
              itemBuilder: (context, index) {
                final imageUrl = images[index];
                final isLocal = !imageUrl.startsWith('http');
                return _buildGalleryItem(context, imageUrl, isLocal);
              },
            ),
        ],
      ),
    );
  }

  Widget _buildGalleryItem(BuildContext context, String imageUrl, bool isLocal) {
    final theme = Theme.of(context);
    return GestureDetector(
      onTap: () => _showFullScreenImage(context, imageUrl, isLocal),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: isLocal
              ? Image.file(
                  File(imageUrl),
                  fit: BoxFit.cover,
                )
              : CachedNetworkImage(
                  imageUrl: imageUrl,
                  fit: BoxFit.cover,
                  placeholder: (context, url) => Container(color: theme.dividerColor.withOpacity(0.1)),
                  errorWidget: (context, url, error) => const Icon(Icons.error),
                ),
        ),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 48),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: theme.dividerColor.withOpacity(0.1)),
      ),
      child: Column(
        children: [
          Icon(
            Icons.photo_library_outlined, 
            size: 48, 
            color: theme.brightness == Brightness.dark ? Colors.white24 : Colors.grey.shade300
          ),
          const SizedBox(height: 16),
          Text(
            'No photos available', 
            style: TextStyle(
              color: theme.brightness == Brightness.dark ? AppTheme.darkTextSecondary : Colors.grey.shade400
            )
          ),
        ],
      ),
    );
  }

  void _showFullScreenImage(BuildContext context, String imageUrl, bool isLocal) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.all(16),
        child: Stack(
          alignment: Alignment.topRight,
          children: [
            InteractiveViewer(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: isLocal
                    ? Image.file(File(imageUrl), fit: BoxFit.contain)
                    : CachedNetworkImage(imageUrl: imageUrl, fit: BoxFit.contain),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: CircleAvatar(
                backgroundColor: Colors.black.withOpacity(0.5),
                child: IconButton(
                  icon: const Icon(Icons.close, color: Colors.white),
                  onPressed: () => Navigator.pop(context),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
