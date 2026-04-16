import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hotel_booking/models/room_model.dart';
import 'package:hotel_booking/screens/auth/presentations/login_screen.dart';
import 'package:hotel_booking/utils/constants.dart';
import 'package:hotel_booking/utils/app_routes.dart';
import 'package:hotel_booking/utils/app_utils.dart';
import 'package:provider/provider.dart';
import 'package:hotel_booking/providers/auth_provider.dart';
import 'package:hotel_booking/providers/booking_provider.dart';
import 'package:hotel_booking/providers/room_provider.dart';
import 'package:hotel_booking/providers/review_provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:share_plus/share_plus.dart';
import 'package:hotel_booking/theme/app_theme.dart';
import 'package:hotel_booking/utils/responsive.dart';
import '../widgets/gallery_section.dart';
import '../widgets/about_section.dart';
import '../widgets/review_section.dart';
import '../widgets/room_header.dart';
import '../widgets/booking_bottom_bar.dart';

class RoomDetailsScreen extends StatefulWidget {
  final Room room;

  const RoomDetailsScreen({super.key, required this.room});

  @override
  State<RoomDetailsScreen> createState() => _RoomDetailsScreenState();
}

class _RoomDetailsScreenState extends State<RoomDetailsScreen> with SingleTickerProviderStateMixin {
  DateTime? _checkIn;
  DateTime? _checkOut;
  late TabController _tabController;
  bool _isValidating = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _tabController.addListener(() {
      if (!_tabController.indexIsChanging) {
        setState(() {});
      }
    });
    
    Future.microtask(() => 
      context.read<ReviewProvider>().loadReviews(widget.room.id)
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _proceedToBooking() async {
    final authProvider = context.read<AuthProvider>();
    
    if (!authProvider.isAuthenticated) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(AppConstants.errorAuthRequired),
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppTheme.primaryColor,
        ),
      );
      await Navigator.pushNamed(context, AppRoutes.login);
      return;
    }

    if (_checkIn == null || _checkOut == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select stay dates'),
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppTheme.accentColor,
        ),
      );
      return;
    }

    setState(() => _isValidating = true);
    try {
      final isOverlap = await context.read<BookingProvider>().checkOverlap(
        widget.room.id,
        _checkIn!,
        _checkOut!,
      );

      if (!mounted) return;

      if (isOverlap) {
        setState(() => _isValidating = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('These dates are no longer available.'),
            behavior: SnackBarBehavior.floating,
            backgroundColor: Colors.redAccent,
          ),
        );
        return;
      }

      await Navigator.pushNamed(
        context,
        AppRoutes.checkout,
        arguments: {
          'room': widget.room,
          'checkIn': _checkIn!,
          'checkOut': _checkOut!,
        },
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            behavior: SnackBarBehavior.floating,
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isValidating = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDesktop = Responsive.isDesktop(context);
    
    return Scaffold(
      backgroundColor: theme.colorScheme.background,
      body: Stack(
        children: [
          if (isDesktop)
            _buildDesktopLayout(context)
          else
            _buildMobileLayout(context),
            
          if (_isValidating)
            Positioned.fill(
              child: Container(
                color: theme.primaryColor.withOpacity(0.4),
                child: const Center(
                  child: CircularProgressIndicator(color: AppTheme.accentColor),
                ),
              ),
            ),
        ],
      ),
      bottomNavigationBar: isDesktop ? null : BookingBottomBar(
        room: widget.room,
        checkIn: _checkIn,
        checkOut: _checkOut,
        isValidating: _isValidating,
        onBookNow: _proceedToBooking,
      ),
    );
  }

  Widget _buildMobileLayout(BuildContext context) {
    return NestedScrollView(
      headerSliverBuilder: (context, innerBoxIsScrolled) {
        return [
          _buildSliverAppBar(),
        ];
      },
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          children: [
            RoomHeader(
              room: widget.room,
              onShare: () async {
                final shareText = 'Check out this amazing room: ${widget.room.name} at ${widget.room.location ?? 'Philippines'}. Price: ${AppUtils.formatPrice(widget.room.price)}/night. Book now on Traveluxe!';
                await Share.share(shareText);
              },
              onFavorite: () => context.read<RoomProvider>().toggleFavorite(widget.room.id),
            ),
            const SizedBox(height: 16),
            _buildTabSection(context),
            const SizedBox(height: 120),
          ],
        ),
      ),
    );
  }

  Widget _buildDesktopLayout(BuildContext context) {
    final theme = Theme.of(context);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Left: Image and details
            Expanded(
              flex: 3,
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        _buildHeaderButton(context, Icons.arrow_back_ios_new_rounded, () => Navigator.pop(context)),
                        const SizedBox(width: 16),
                        Text(
                          widget.room.name,
                          style: theme.textTheme.displayLarge?.copyWith(fontSize: 32, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(32),
                      child: CachedNetworkImage(
                        imageUrl: widget.room.imageUrl ?? '',
                        height: 500,
                        width: double.infinity,
                        fit: BoxFit.cover,
                      ),
                    ),
                    const SizedBox(height: 24),
                    _buildTabSection(context),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 32),
            // Right: Booking info
            Expanded(
              flex: 1,
              child: Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: theme.cardColor,
                  borderRadius: BorderRadius.circular(32),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                    )
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    RoomHeader(
                      room: widget.room,
                      onShare: () async {
                        final shareText = 'Check out this amazing room: ${widget.room.name} at ${widget.room.location ?? 'Philippines'}. Price: ${AppUtils.formatPrice(widget.room.price)}/night. Book now on Traveluxe!';
                        await Share.share(shareText);
                      },
                      onFavorite: () => context.read<RoomProvider>().toggleFavorite(widget.room.id),
                    ),
                    const Divider(height: 48),
                    BookingBottomBar(
                      room: widget.room,
                      checkIn: _checkIn,
                      checkOut: _checkOut,
                      isValidating: _isValidating,
                      onBookNow: _proceedToBooking,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSliverAppBar() {
    final theme = Theme.of(context);
    return SliverAppBar(
      expandedHeight: 380,
      pinned: true,
      elevation: 0,
      stretch: true,
      backgroundColor: theme.brightness == Brightness.dark ? theme.colorScheme.background : Colors.white,
      leading: Padding(
        padding: const EdgeInsets.all(10.0),
        child: _buildHeaderButton(
          context,
          Icons.arrow_back_ios_new_rounded,
          () => Navigator.pop(context),
        ),
      ),
      flexibleSpace: FlexibleSpaceBar(
        stretchModes: const [
          StretchMode.zoomBackground,
          StretchMode.blurBackground,
        ],
        background: Stack(
          fit: StackFit.expand,
          children: [
            CachedNetworkImage(
              imageUrl: widget.room.imageUrl ?? '',
              fit: BoxFit.cover,
              placeholder: (context, url) => Container(color: theme.dividerColor.withOpacity(0.1)),
              errorWidget: (context, url, error) => const Icon(Icons.error),
            ),
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      Colors.black.withOpacity(0.5),
                    ],
                  ),
                ),
              ),
            ),
            _buildImageStrip(),
          ],
        ),
      ),
    );
  }

  Widget _buildImageStrip() {
    final List<String> images = widget.room.imageUrls.isNotEmpty 
        ? widget.room.imageUrls 
        : (widget.room.imageUrl != null ? [widget.room.imageUrl!] : []);

    if (images.isEmpty) return const SizedBox.shrink();

    return Positioned(
      bottom: 24,
      left: 0,
      right: 0,
      child: SizedBox(
        height: 64,
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 24),
          itemCount: images.length,
          itemBuilder: (context, index) {
            final imageUrl = images[index];
            final isLocal = !imageUrl.startsWith('http');
            return GestureDetector(
              onTap: () => _tabController.animateTo(1),
              child: Container(
                width: 64,
                margin: const EdgeInsets.only(right: 12),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.white.withOpacity(0.8), width: 2),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.3),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    )
                  ],
                  image: DecorationImage(
                    image: isLocal 
                        ? FileImage(File(imageUrl)) 
                        : CachedNetworkImageProvider(imageUrl) as ImageProvider,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildHeaderButton(BuildContext context, IconData icon, VoidCallback onTap) {
    final theme = Theme.of(context);
    return Container(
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
      child: IconButton(
        icon: Icon(
          icon, 
          color: theme.brightness == Brightness.dark ? Colors.white : AppTheme.textPrimary, 
          size: 18
        ),
        onPressed: onTap,
      ),
    );
  }

  Widget _buildTabSection(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(32),
          topRight: Radius.circular(32),
          bottomLeft: Radius.circular(32),
          bottomRight: Radius.circular(32),
        ),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: TabBar(
              controller: _tabController,
              labelColor: AppTheme.accentColor,
              unselectedLabelColor: theme.brightness == Brightness.dark 
                  ? AppTheme.darkTextSecondary 
                  : Colors.grey.shade400,
              indicatorColor: AppTheme.accentColor,
              indicatorSize: TabBarIndicatorSize.label,
              indicatorWeight: 3,
              labelStyle: const TextStyle(
                fontWeight: FontWeight.bold, 
                fontSize: 16,
                letterSpacing: 0.5,
              ),
              dividerColor: Colors.transparent,
              tabs: const [
                Tab(text: 'About'),
                Tab(text: 'Gallery'),
                Tab(text: 'Review'),
              ],
            ),
          ),
          Divider(height: 1, color: theme.dividerColor.withOpacity(0.1)),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: _buildTabContent(),
          ),
        ],
      ),
    );
  }

  Widget _buildTabContent() {
    switch (_tabController.index) {
      case 0:
        return AboutSection(
          room: widget.room,
          checkIn: _checkIn,
          checkOut: _checkOut,
          onDatesSelected: (checkIn, checkOut) {
            setState(() {
              _checkIn = checkIn;
              _checkOut = checkOut;
            });
          },
        );
      case 1:
        return GallerySection(
          room: widget.room,
          onImageAdded: (_) {},
        );
      case 2:
        return ReviewSection(room: widget.room);
      default:
        return const SizedBox();
    }
  }
}
