import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:hotel_booking/models/room_model.dart';
import 'package:hotel_booking/providers/review_provider.dart';
import 'package:hotel_booking/providers/auth_provider.dart';
import 'package:hotel_booking/theme/app_theme.dart';
import 'package:intl/intl.dart';

class ReviewSection extends StatefulWidget {
  final Room room;

  const ReviewSection({super.key, required this.room});

  @override
  State<ReviewSection> createState() => _ReviewSectionState();
}

class _ReviewSectionState extends State<ReviewSection> {
  final _commentController = TextEditingController();
  double _userRating = 5.0;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<ReviewProvider>().loadReviews(widget.room.id);
      }
    });
  }

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  void _showAddReviewSheet(BuildContext context) {
    final theme = Theme.of(context);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: theme.cardColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
      builder: (context) => StatefulBuilder(
        builder: (context, setSheetState) => Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
            left: 24,
            right: 24,
            top: 32,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Rate Your Stay',
                    style: TextStyle(
                      fontSize: 22, 
                      fontWeight: FontWeight.bold, 
                      color: theme.textTheme.displayLarge?.color,
                      fontFamily: 'Playfair Display',
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: Icon(Icons.close_rounded, color: theme.textTheme.displayLarge?.color),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Center(child: _buildStarRatingSelector(context, setSheetState)),
              const SizedBox(height: 32),
              TextField(
                controller: _commentController,
                maxLines: 4,
                style: TextStyle(
                  fontSize: 15, 
                  fontWeight: FontWeight.w500,
                  color: theme.textTheme.bodyLarge?.color,
                ),
                decoration: InputDecoration(
                  hintText: 'Share your experience with this room...',
                  hintStyle: TextStyle(
                    color: theme.brightness == Brightness.dark 
                        ? AppTheme.darkTextSecondary.withOpacity(0.5) 
                        : Colors.grey.shade400
                  ),
                  filled: true,
                  fillColor: theme.brightness == Brightness.dark 
                      ? Colors.white.withOpacity(0.05) 
                      : AppTheme.bgColor,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(20),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding: const EdgeInsets.all(20),
                ),
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: _isSubmitting ? null : () => _handleReviewSubmit(setSheetState),
                style: ElevatedButton.styleFrom(
                  backgroundColor: theme.brightness == Brightness.dark ? AppTheme.accentColor : AppTheme.primaryColor,
                  minimumSize: const Size(double.infinity, 60),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                  elevation: 0,
                ),
                child: _isSubmitting
                    ? const SizedBox(height: 24, width: 24, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 3))
                    : const Text('SUBMIT REVIEW', style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1)),
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStarRatingSelector(BuildContext context, StateSetter setSheetState) {
    final theme = Theme.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (index) {
        final double starValue = index + 1.0;
        final bool isSelected = starValue <= _userRating;
        return GestureDetector(
          onTap: () => setSheetState(() => _userRating = starValue),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Icon(
              isSelected ? Icons.star_rounded : Icons.star_outline_rounded,
              color: isSelected 
                  ? Colors.orange 
                  : (theme.brightness == Brightness.dark ? Colors.white.withOpacity(0.1) : Colors.grey.shade300),
              size: 48,
            ),
          ),
        );
      }),
    );
  }

  Future<void> _handleReviewSubmit(StateSetter setSheetState) async {
    final comment = _commentController.text.trim();
    if (comment.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please share some feedback')),
      );
      return;
    }

    setSheetState(() => _isSubmitting = true);
    
    try {
      await context.read<ReviewProvider>().submitReview(
        widget.room.id,
        _userRating,
        comment,
      );
      
      if (mounted) {
        Navigator.pop(context);
        _commentController.clear();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Review submitted successfully!'), 
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${e.toString()}'),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    } finally {
      if (mounted) setSheetState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final provider = context.watch<ReviewProvider>();
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Guest Reviews', 
                style: TextStyle(
                  fontSize: 20, 
                  fontWeight: FontWeight.bold,
                  color: theme.textTheme.displayLarge?.color,
                  fontFamily: 'Playfair Display',
                )
              ),
              if (auth.isAuthenticated)
                TextButton.icon(
                  onPressed: () => _showAddReviewSheet(context),
                  icon: const Icon(Icons.edit_note_rounded, size: 18),
                  label: const Text('Write Review', style: TextStyle(fontWeight: FontWeight.bold)),
                  style: TextButton.styleFrom(
                    foregroundColor: AppTheme.accentColor,
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        if (provider.isLoading && provider.reviews.isEmpty)
          const Center(child: CircularProgressIndicator(color: AppTheme.accentColor))
        else if (provider.reviews.isEmpty)
          _buildEmptyState(context)
        else
          _buildReviewList(context, provider.reviews),
      ],
    );
  }

  Widget _buildReviewList(BuildContext context, List reviews) {
    final theme = Theme.of(context);
    return ListView.separated(
      shrinkWrap: true,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      physics: const NeverScrollableScrollPhysics(),
      itemCount: reviews.length,
      separatorBuilder: (context, index) => const SizedBox(height: 20),
      itemBuilder: (context, index) {
        final review = reviews[index];
        return Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: theme.cardColor,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: theme.dividerColor.withOpacity(0.1)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.02),
                blurRadius: 10,
                offset: const Offset(0, 4),
              )
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 22,
                    backgroundColor: AppTheme.accentColor.withOpacity(0.1),
                    child: Text(
                      review.userName[0].toUpperCase(), 
                      style: const TextStyle(color: AppTheme.accentColor, fontWeight: FontWeight.bold)
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          review.userName, 
                          style: TextStyle(
                            fontWeight: FontWeight.bold, 
                            fontSize: 15,
                            color: theme.textTheme.bodyLarge?.color,
                          )
                        ),
                        Text(
                          DateFormat('MMM dd, yyyy').format(review.createdAt),
                          style: TextStyle(
                            color: theme.brightness == Brightness.dark 
                                ? AppTheme.darkTextSecondary.withOpacity(0.5) 
                                : Colors.grey.shade400, 
                            fontSize: 12
                          ),
                        ),
                      ],
                    ),
                  ),
                  _buildStarRatingBadge(review.rating),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                review.comment,
                style: TextStyle(
                  color: theme.brightness == Brightness.dark 
                      ? AppTheme.darkTextSecondary 
                      : Colors.grey.shade700, 
                  fontSize: 14, 
                  height: 1.5
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildStarRatingBadge(double rating) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.orange.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          const Icon(Icons.star_rounded, size: 16, color: Colors.orange),
          const SizedBox(width: 4),
          Text(
            rating.toStringAsFixed(1),
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.orange),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 64),
        child: Column(
          children: [
            Icon(
              Icons.rate_review_outlined, 
              size: 64, 
              color: theme.brightness == Brightness.dark 
                  ? AppTheme.darkTextSecondary.withOpacity(0.1) 
                  : Colors.grey.shade200
            ),
            const SizedBox(height: 16),
            Text(
              'No reviews yet', 
              style: TextStyle(
                color: theme.brightness == Brightness.dark 
                    ? AppTheme.darkTextSecondary 
                    : Colors.grey.shade400, 
                fontWeight: FontWeight.bold, 
                fontSize: 16
              )
            ),
            const SizedBox(height: 4),
            Text(
              'Be the first to share your experience!', 
              style: TextStyle(
                color: theme.brightness == Brightness.dark 
                    ? AppTheme.darkTextSecondary.withOpacity(0.5) 
                    : Colors.grey.shade300, 
                fontSize: 13
              )
            ),
          ],
        ),
      ),
    );
  }
}
