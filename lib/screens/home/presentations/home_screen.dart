import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:hotel_booking/models/room_model.dart';
import 'package:hotel_booking/models/category_model.dart';
import 'package:hotel_booking/providers/room_provider.dart';
import 'package:hotel_booking/providers/auth_provider.dart';
import 'package:hotel_booking/screens/room/widgets/room_card.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:hotel_booking/theme/app_theme.dart';
import 'package:hotel_booking/utils/responsive.dart';

// Import the modular widgets
import 'package:hotel_booking/screens/home/widgets/banner_carousel.dart';
import 'package:hotel_booking/screens/home/widgets/category.dart';
import 'package:hotel_booking/screens/home/widgets/room_grid.dart';
import 'package:hotel_booking/screens/home/widgets/filter_bottom_sheet.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _searchController = TextEditingController();
  List<Category> _categories = [];

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      context.read<RoomProvider>().loadRooms();
      _fetchCategories();
    });
  }

  Future<void> _fetchCategories() async {
    try {
      final response = await Supabase.instance.client.from('categories').select();
      final data = response as List;
      if (!mounted) return;
      setState(() {
        _categories = data.map((e) => Category.fromJson(e)).toList();
      });
    } catch (e) {
      debugPrint("Error fetching categories: $e");
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _refreshPage() async {
    await context.read<RoomProvider>().loadRooms();
    await _fetchCategories();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDesktop = Responsive.isDesktop(context);
    
    return Scaffold(
      backgroundColor: theme.colorScheme.background,
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          onRefresh: _refreshPage,
          color: AppTheme.accentColor,
          displacement: 20,
          child: CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              // 1. Header
              SliverToBoxAdapter(child: _buildHeader(context)),
              
              // 2. Search Bar & Banner
              SliverToBoxAdapter(
                child: isDesktop 
                  ? Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            flex: 1,
                            child: Column(
                              children: [
                                _buildSearchBar(context, horizontalPadding: 0),
                                const SizedBox(height: 20),
                                if (_categories.isNotEmpty) _buildCategorySelector(),
                              ],
                            ),
                          ),
                          const SizedBox(width: 32),
                          const Expanded(
                            flex: 2,
                            child: BannerCarousel(),
                          ),
                        ],
                      ),
                    )
                  : Column(
                      children: [
                        _buildSearchBar(context),
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 8),
                          child: BannerCarousel(),
                        ),
                        if (_categories.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 16, bottom: 8),
                            child: _buildCategorySelector(),
                          ),
                      ],
                    ),
              ),

              // 5. Main Content
              Consumer<RoomProvider>(
                builder: (context, roomProvider, child) {
                  // IF LOADING
                  if (roomProvider.isLoading && roomProvider.rooms.isEmpty) {
                    return const SliverFillRemaining(
                      hasScrollBody: false,
                      child: Center(
                        child: SpinKitThreeBounce(
                          color: AppTheme.accentColor,
                          size: 32.0,
                        ),
                      ),
                    );
                  }

                  final allRooms = roomProvider.rooms;
                  
                  // IF EMPTY
                  if (allRooms.isEmpty) {
                    return SliverFillRemaining(
                      hasScrollBody: false,
                      child: _buildEmptyState(),
                    );
                  }

                  // IF DATA
                  return SliverToBoxAdapter(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 24),
                        _buildSectionHeader(context, "Popular Destinations", () {}),
                        _buildRecommendedList(allRooms),
                        
                        const SizedBox(height: 32),
                        
                        _buildSectionHeader(context, "Nearby Stays", () {}),
                        RoomGrid(rooms: allRooms, isGrid: true),
                        
                        const SizedBox(height: 100),
                      ],
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCategorySelector() {
    return Consumer<RoomProvider>(
      builder: (context, roomProvider, _) {
        return CategorySelector(
          categories: _categories,
          selectedCategoryId: roomProvider.selectedCategoryId,
          onCategorySelected: (id) {
            roomProvider.setSelectedCategory(id);
          },
        );
      },
    );
  }

  Widget _buildHeader(BuildContext context) {
    final isDesktop = Responsive.isDesktop(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(24, isDesktop ? 40 : 20, 24, 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Consumer<AuthProvider>(
              builder: (context, auth, _) {
                final userName = auth.isAuthenticated 
                    ? auth.appUser?.fullName.split(' ')[0] ?? 'Guest'
                    : 'Explorer';
                
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      auth.isAuthenticated ? 'Hello, $userName!' : 'Explore the world',
                      style: Theme.of(context).textTheme.displayLarge?.copyWith(
                        fontSize: isDesktop ? 36 : 26,
                        height: 1.2,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        const Icon(Icons.location_on, color: AppTheme.accentColor, size: 14),
                        const SizedBox(width: 4),
                        Text(
                          'Philippines',
                          style: TextStyle(
                            fontSize: isDesktop ? 16 : 13,
                            color: Theme.of(context).brightness == Brightness.dark 
                                ? AppTheme.darkTextSecondary 
                                : Colors.grey.shade600,
                            fontWeight: FontWeight.w500,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ],
                    ),
                  ],
                );
              }
            ),
          ),
          _buildProfileOrNotification(context),
        ],
      ),
    );
  }

  Widget _buildProfileOrNotification(BuildContext context) {
    final theme = Theme.of(context);
    final isDesktop = Responsive.isDesktop(context);
    final iconSize = isDesktop ? 60.0 : 50.0;
    
    return Consumer<AuthProvider>(
      builder: (context, auth, _) {
        if (auth.isAuthenticated && auth.appUser?.profileUrl != null) {
          return Container(
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: AppTheme.accentColor.withOpacity(0.3), width: 2),
            ),
            child: CircleAvatar(
              radius: isDesktop ? 28 : 22,
              backgroundImage: NetworkImage(auth.appUser!.profileUrl!),
            ),
          );
        }
        
        return Container(
          width: iconSize,
          height: iconSize,
          decoration: BoxDecoration(
            color: theme.cardColor,
            borderRadius: BorderRadius.circular(15),
            border: Border.all(color: theme.dividerColor.withOpacity(0.1)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.04),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Icon(
                Icons.notifications_none_rounded, 
                color: theme.textTheme.bodyLarge?.color, 
                size: isDesktop ? 30 : 26
              ),
              Positioned(
                right: isDesktop ? 18 : 14,
                top: isDesktop ? 18 : 14,
                child: Container(
                  height: 9,
                  width: 9,
                  decoration: BoxDecoration(
                    color: AppTheme.accentColor,
                    shape: BoxShape.circle,
                    border: Border.all(color: theme.cardColor, width: 2),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSearchBar(BuildContext context, {double horizontalPadding = 24}) {
    final theme = Theme.of(context);
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: horizontalPadding, vertical: 15),
      child: Material(
        color: Colors.transparent,
        child: Container(
          height: 60,
          decoration: BoxDecoration(
            color: theme.cardColor,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 25,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: TextField(
            controller: _searchController,
            cursorColor: AppTheme.accentColor,
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
            decoration: InputDecoration(
              hintText: 'Where are you going?',
              hintStyle: TextStyle(
                color: theme.brightness == Brightness.dark 
                    ? AppTheme.darkTextSecondary.withOpacity(0.5) 
                    : Colors.grey.shade400, 
                fontSize: 14, 
                fontWeight: FontWeight.w400
              ),
              prefixIcon: const Icon(Icons.search_rounded, color: AppTheme.accentColor, size: 26),
              suffixIcon: GestureDetector(
                onTap: () {
                  showModalBottomSheet(
                    context: context,
                    isScrollControlled: true,
                    backgroundColor: Colors.transparent,
                    builder: (context) => const FilterBottomSheet(),
                  );
                },
                child: Container(
                  margin: const EdgeInsets.all(10),
                  width: 40,
                  decoration: BoxDecoration(
                    color: theme.brightness == Brightness.dark 
                        ? AppTheme.accentColor 
                        : AppTheme.primaryColor,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.tune_rounded, color: Colors.white, size: 20),
                ),
              ),
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(vertical: 20),
            ),
            onChanged: (value) {
              context.read<RoomProvider>().setSearchQuery(value);
            },
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title, VoidCallback onSeeAll) {
    final theme = Theme.of(context);
    final isDesktop = Responsive.isDesktop(context);
    
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: isDesktop ? 28 : 22,
              fontWeight: FontWeight.bold,
              color: theme.textTheme.displayLarge?.color,
              letterSpacing: -0.5,
            ),
          ),
          GestureDetector(
            onTap: onSeeAll,
            child: Text(
              'See all',
              style: TextStyle(
                color: AppTheme.accentColor, 
                fontWeight: FontWeight.w700,
                fontSize: isDesktop ? 16 : 14,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecommendedList(List<Room> rooms) {
    final recommended = rooms.take(10).toList();
    final isDesktop = Responsive.isDesktop(context);
    final isTablet = Responsive.isTablet(context);
    
    double listHeight = 330;
    double cardWidth = 240;
    
    if (isDesktop) {
      listHeight = 400;
      cardWidth = 320;
    } else if (isTablet) {
      listHeight = 350;
      cardWidth = 280;
    }
    
    return SizedBox(
      height: listHeight,
      child: ListView.builder(
        padding: const EdgeInsets.only(left: 24, right: 8),
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        itemCount: recommended.length,
        itemBuilder: (context, index) {
          return Padding(
            padding: const EdgeInsets.only(right: 20, bottom: 15),
            child: SizedBox(
              width: cardWidth,
              child: RoomCard(
                room: recommended[index],
                isRecommended: true,
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildEmptyState() {
    final theme = Theme.of(context);
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: theme.cardColor,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.search_off_rounded, 
              size: 80, 
              color: theme.brightness == Brightness.dark 
                  ? AppTheme.darkTextSecondary.withOpacity(0.2) 
                  : Colors.grey.shade200
            ),
          ),
          const SizedBox(height: 24),
          Text(
            "No results found", 
            style: TextStyle(
              fontSize: 18, 
              fontWeight: FontWeight.bold,
              color: theme.textTheme.bodyLarge?.color,
            )
          ),
          const SizedBox(height: 32),
          TextButton(
            onPressed: () {
              _searchController.clear();
              context.read<RoomProvider>().clearFilters();
            },
            child: const Text("Clear all filters", style: TextStyle(color: AppTheme.accentColor)),
          ),
        ],
      ),
    );
  }
}
