import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import 'package:hotel_booking/providers/room_provider.dart';
import 'package:hotel_booking/models/room_model.dart';
import 'package:hotel_booking/theme/app_theme.dart';
import 'package:hotel_booking/screens/explore/widgets/explore_room_card.dart';
import 'package:hotel_booking/utils/responsive.dart';
import 'package:hotel_booking/screens/home/widgets/filter_bottom_sheet.dart';

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> with TickerProviderStateMixin {
  final _searchController = TextEditingController();
  final MapController _mapController = MapController();
  final PageController _pageController = PageController(viewportFraction: 0.82);

  final LatLng _initialPosition = const LatLng(14.5995, 120.9842);
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    Future.microtask(() async {
      final provider = context.read<RoomProvider>();
      await provider.loadRooms();
      
      _searchController.text = provider.searchQuery;

      if (provider.rooms.isNotEmpty) {
        final first = provider.rooms.first;
        _animatedMapMove(
          LatLng(first.latitude ?? 14.5995, first.longitude ?? 120.9842),
          14.5,
        );
      }
    });
  }

  void _animatedMapMove(LatLng destLocation, double destZoom) {
    final latTween = Tween<double>(
        begin: _mapController.camera.center.latitude, end: destLocation.latitude);
    final lngTween = Tween<double>(
        begin: _mapController.camera.center.longitude, end: destLocation.longitude);
    final zoomTween = Tween<double>(
        begin: _mapController.camera.zoom, end: destZoom);

    final controller = AnimationController(
        duration: const Duration(milliseconds: 800), vsync: this);
    final animation = CurvedAnimation(parent: controller, curve: Curves.fastOutSlowIn);

    controller.addListener(() {
      _mapController.move(
          LatLng(latTween.evaluate(animation), lngTween.evaluate(animation)),
          zoomTween.evaluate(animation));
    });

    animation.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        controller.dispose();
      } else if (status == AnimationStatus.dismissed) {
        controller.dispose();
      }
    });

    controller.forward();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _mapController.dispose();
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = Responsive.isDesktop(context);
    
    return Scaffold(
      extendBodyBehindAppBar: true,
      body: isDesktop ? _buildDesktopLayout() : _buildMobileLayout(),
    );
  }

  Widget _buildDesktopLayout() {
    final theme = Theme.of(context);
    return Row(
      children: [
        Container(
          width: 400,
          color: theme.colorScheme.background,
          child: Column(
            children: [
              _buildSearchBar(context, isFloating: false),
              Expanded(
                child: Consumer<RoomProvider>(
                  builder: (context, provider, _) {
                    if (provider.rooms.isEmpty) return _buildEmptyState();

                    return ListView.builder(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      itemCount: provider.rooms.length,
                      itemBuilder: (context, index) {
                        final room = provider.rooms[index];
                        final isSelected = index == _selectedIndex;
                        return GestureDetector(
                          onTap: () {
                            setState(() => _selectedIndex = index);
                            _animatedMapMove(
                              LatLng(room.latitude ?? 14.5995, room.longitude ?? 120.9842),
                              14.5,
                            );
                          },
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 300),
                            decoration: BoxDecoration(
                              border: Border.all(
                                color: isSelected ? AppTheme.accentColor : Colors.transparent,
                                width: 2,
                              ),
                              borderRadius: BorderRadius.circular(24),
                            ),
                            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                            child: SizedBox(
                              height: 250,
                              child: ExploreRoomCard(room: room),
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: Stack(
            children: [
              _buildMap(),
              _buildLocationButton(context, bottom: 40),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildMobileLayout() {
    final theme = Theme.of(context);
    return Stack(
      children: [
        _buildMap(),
        Positioned(
          bottom: 0,
          left: 0,
          right: 0,
          height: 350,
          child: IgnorePointer(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                  colors: [
                    theme.brightness == Brightness.dark 
                        ? Colors.black.withOpacity(0.5) 
                        : Colors.black.withOpacity(0.2),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
        ),
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: _buildSearchBar(context, isFloating: true),
        ),
        _buildLocationButton(context, bottom: 390),
        _buildCarousel(),
        Consumer<RoomProvider>(
          builder: (context, provider, _) {
            if (provider.rooms.isEmpty) {
              return Positioned(
                bottom: 150,
                left: 20,
                right: 20,
                child: _buildEmptyState(),
              );
            }
            return const SizedBox();
          },
        ),
      ],
    );
  }

  Widget _buildMap() {
    final theme = Theme.of(context);
    return FlutterMap(
      mapController: _mapController,
      options: MapOptions(
        initialCenter: _initialPosition,
        initialZoom: 13,
        interactionOptions: const InteractionOptions(
          flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
        ),
      ),
      children: [
        TileLayer(
          urlTemplate: theme.brightness == Brightness.dark
              ? 'https://{s}.basemaps.cartocdn.com/dark_all/{z}/{x}/{y}{r}.png'
              : 'https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png',
          userAgentPackageName: 'com.hotelbooking.app',
        ),
        _buildMarkers(),
      ],
    );
  }

  Widget _buildMarkers() {
    final theme = Theme.of(context);
    return Consumer<RoomProvider>(
      builder: (context, provider, _) {
        return MarkerLayer(
          markers: provider.rooms
              .asMap()
              .entries
              .map((entry) {
            int index = entry.key;
            Room room = entry.value;
            final isSelected = index == _selectedIndex;
            final position = LatLng(
                room.latitude ?? 14.5995, room.longitude ?? 120.9842);

            return Marker(
              point: position,
              width: isSelected ? 160 : 90,
              height: 50,
              alignment: Alignment.center,
              child: GestureDetector(
                onTap: () {
                  HapticFeedback.mediumImpact();
                  setState(() => _selectedIndex = index);
                  if (!Responsive.isDesktop(context)) {
                    _pageController.animateToPage(
                      index,
                      duration: const Duration(milliseconds: 600),
                      curve: Curves.easeOutQuart,
                    );
                  }
                  _animatedMapMove(position, _mapController.camera.zoom);
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeOutBack,
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: isSelected 
                        ? AppTheme.accentColor 
                        : theme.cardColor,
                    borderRadius: BorderRadius.circular(25),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(isSelected ? 0.3 : 0.1),
                        blurRadius: 12,
                        offset: const Offset(0, 6),
                      )
                    ],
                    border: Border.all(
                      color: isSelected ? Colors.white.withOpacity(0.5) : theme.dividerColor.withOpacity(0.1),
                      width: isSelected ? 2 : 1,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (isSelected) ...[
                        const Icon(Icons.star_rounded, color: Colors.white, size: 16),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            room.name,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 6),
                          child: Text('|', style: TextStyle(color: Colors.white54)),
                        ),
                      ],
                      Text(
                        '₱${room.price.toInt()}',
                        style: TextStyle(
                          color: isSelected ? Colors.white : theme.textTheme.bodyLarge?.color,
                          fontWeight: FontWeight.w900,
                          fontSize: isSelected ? 14 : 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }).toList(),
        );
      },
    );
  }

  Widget _buildSearchBar(BuildContext context, {required bool isFloating}) {
    final theme = Theme.of(context);
    return Consumer<RoomProvider>(
      builder: (context, provider, _) {
        return Container(
          margin: EdgeInsets.symmetric(
            horizontal: isFloating ? 20 : 0, 
            vertical: isFloating ? 0 : 20
          ),
          child: SafeArea(
            top: isFloating,
            bottom: false,
            child: Container(
              height: 58,
              decoration: BoxDecoration(
                color: theme.cardColor,
                borderRadius: BorderRadius.circular(24),
                boxShadow: isFloating ? [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.08),
                    blurRadius: 25,
                    offset: const Offset(0, 10),
                  )
                ] : [],
                border: isFloating ? null : Border.all(color: theme.dividerColor.withOpacity(0.1)),
              ),
              child: TextField(
                controller: _searchController,
                onChanged: (value) => provider.setSearchQuery(value),
                style: TextStyle(color: theme.textTheme.bodyLarge?.color),
                decoration: InputDecoration(
                  hintText: "Where to next?",
                  hintStyle: TextStyle(
                    color: theme.brightness == Brightness.dark 
                        ? AppTheme.darkTextSecondary.withOpacity(0.5) 
                        : Colors.grey.shade400, 
                    fontWeight: FontWeight.w500
                  ),
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  prefixIcon: const Icon(Icons.search_rounded, color: AppTheme.accentColor, size: 26),
                  suffixIcon: Padding(
                    padding: const EdgeInsets.only(right: 8.0),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        IconButton(
                          onPressed: () {
                            showModalBottomSheet(
                              context: context,
                              isScrollControlled: true,
                              backgroundColor: Colors.transparent,
                              builder: (context) => const FilterBottomSheet(),
                            );
                          },
                          icon: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: theme.brightness == Brightness.dark 
                                  ? Colors.white.withOpacity(0.05) 
                                  : AppTheme.bgColor,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Icon(
                              Icons.tune_rounded, 
                              color: provider.isFilterActive ? AppTheme.accentColor : theme.textTheme.bodyLarge?.color,
                              size: 20
                            ),
                          ),
                        ),
                        if (provider.isFilterActive)
                          Positioned(
                            top: 12,
                            right: 12,
                            child: Container(
                              width: 8,
                              height: 8,
                              decoration: const BoxDecoration(
                                color: AppTheme.accentColor,
                                shape: BoxShape.circle,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  contentPadding: const EdgeInsets.symmetric(vertical: 18),
                ),
              ),
            ),
          ),
        );
      }
    );
  }

  Widget _buildCarousel() {
    return Positioned(
      bottom: 125,
      left: 0,
      right: 0,
      child: Consumer<RoomProvider>(
        builder: (context, provider, _) {
          if (provider.rooms.isEmpty) return const SizedBox();

          return SizedBox(
            height: 245,
            child: PageView.builder(
              controller: _pageController,
              itemCount: provider.rooms.length,
              clipBehavior: Clip.none,
              onPageChanged: (index) {
                HapticFeedback.selectionClick();
                setState(() => _selectedIndex = index);
                final room = provider.rooms[index];
                _animatedMapMove(
                  LatLng(room.latitude ?? 14.5995, room.longitude ?? 120.9842),
                  _mapController.camera.zoom,
                );
              },
              itemBuilder: (context, index) {
                return AnimatedOpacity(
                  duration: const Duration(milliseconds: 300),
                  opacity: _selectedIndex == index ? 1.0 : 0.7,
                  child: ExploreRoomCard(room: provider.rooms[index]),
                );
              },
            ),
          );
        },
      ),
    );
  }

  Widget _buildLocationButton(BuildContext context, {required double bottom}) {
    final theme = Theme.of(context);
    return Positioned(
      bottom: bottom,
      right: 20,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            HapticFeedback.lightImpact();
            _animatedMapMove(_initialPosition, 14);
          },
          borderRadius: BorderRadius.circular(18),
          child: Container(
            height: 52,
            width: 52,
            decoration: BoxDecoration(
              color: theme.cardColor,
              borderRadius: BorderRadius.circular(18),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.12),
                  blurRadius: 15,
                  offset: const Offset(0, 5),
                )
              ],
            ),
            child: Icon(
              Icons.my_location_rounded, 
              color: theme.brightness == Brightness.dark ? AppTheme.accentColor : AppTheme.primaryColor,
              size: 24
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: theme.cardColor.withOpacity(0.9),
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 20,
            offset: const Offset(0, 10),
          )
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.search_off_rounded, size: 64, color: Colors.grey.shade400),
          const SizedBox(height: 16),
          const Text(
            "No results found",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          const Text(
            "Try adjusting your filters or search query",
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey),
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: () {
              _searchController.clear();
              context.read<RoomProvider>().clearFilters();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.accentColor,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: const Text("Clear all"),
          ),
        ],
      ),
    );
  }
}
