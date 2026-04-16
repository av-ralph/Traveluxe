import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hotel_booking/screens/home/presentations/home_screen.dart';
import 'package:hotel_booking/screens/explore/presentations/explore_screen.dart';
import 'package:hotel_booking/screens/favorite/presentations/favorite_screen.dart';
import 'package:hotel_booking/screens/profile/presentations/profile_screen.dart';
import 'package:hotel_booking/theme/app_theme.dart';
import 'package:hotel_booking/l10n/app_localizations.dart';
import 'package:hotel_booking/utils/responsive.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;
  late PageController _pageController;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: _currentIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _onPageChanged(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  void _onItemTapped(int index) {
    if ((_currentIndex - index).abs() > 1) {
      _pageController.jumpToPage(index);
    } else {
      _pageController.animateToPage(
        index,
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeOutQuint,
      );
    }
    HapticFeedback.lightImpact();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final isDesktop = Responsive.isDesktop(context);
    
    return Scaffold(
      extendBody: !isDesktop, // Content flows behind the floating nav bar on mobile
      backgroundColor: theme.colorScheme.background,
      body: Row(
        children: [
          if (isDesktop)
            _buildNavigationRail(context, l10n),
          Expanded(
            child: PageView(
              controller: _pageController,
              onPageChanged: _onPageChanged,
              physics: const NeverScrollableScrollPhysics(),
              children: const [
                HomeScreen(),
                ExploreScreen(),
                FavoriteScreen(),
                ProfileScreen(),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: isDesktop ? null : _buildFloatingNavBar(context, l10n),
    );
  }

  Widget _buildNavigationRail(BuildContext context, AppLocalizations l10n) {
    final theme = Theme.of(context);
    final activeColor = theme.brightness == Brightness.dark ? AppTheme.accentColor : AppTheme.primaryColor;
    
    return NavigationRail(
      selectedIndex: _currentIndex,
      onDestinationSelected: _onItemTapped,
      labelType: NavigationRailLabelType.all,
      backgroundColor: theme.cardColor,
      selectedIconTheme: IconThemeData(color: activeColor),
      unselectedIconTheme: IconThemeData(color: theme.brightness == Brightness.dark ? AppTheme.darkTextSecondary : Colors.grey),
      selectedLabelTextStyle: TextStyle(color: activeColor, fontWeight: FontWeight.bold),
      unselectedLabelTextStyle: TextStyle(color: theme.brightness == Brightness.dark ? AppTheme.darkTextSecondary : Colors.grey),
      leading: Padding(
        padding: const EdgeInsets.symmetric(vertical: 24),
        child: Image.asset('assets/img/icon.png', height: 40), // Assuming there is an icon
      ),
      destinations: [
        NavigationRailDestination(
          icon: const Icon(Icons.home_outlined),
          selectedIcon: const Icon(Icons.home_rounded),
          label: Text(l10n.home),
        ),
        NavigationRailDestination(
          icon: const Icon(Icons.explore_outlined),
          selectedIcon: const Icon(Icons.explore_rounded),
          label: Text(l10n.explore),
        ),
        NavigationRailDestination(
          icon: const Icon(Icons.favorite_outline_rounded),
          selectedIcon: const Icon(Icons.favorite_rounded),
          label: Text(l10n.favorites),
        ),
        NavigationRailDestination(
          icon: const Icon(Icons.person_outline_rounded),
          selectedIcon: const Icon(Icons.person_rounded),
          label: Text(l10n.profile),
        ),
      ],
    );
  }

  Widget _buildFloatingNavBar(BuildContext context, AppLocalizations l10n) {
    final theme = Theme.of(context);
    final size = MediaQuery.of(context).size;
    final isTablet = Responsive.isTablet(context);
    
    // Adjust width for tablets
    final double navBarWidth = isTablet ? 450 : size.width - 48;
    final double itemWidth = navBarWidth / 4;

    return Align(
      alignment: Alignment.bottomCenter,
      heightFactor: 1.0,
      child: Container(
        height: 70,
        width: navBarWidth,
        margin: EdgeInsets.fromLTRB(24, 0, 24, MediaQuery.of(context).padding.bottom + (isTablet ? 20 : 15)),
        child: Stack(
          children: [
            // Nav Bar Background
            Container(
              decoration: BoxDecoration(
                color: theme.cardColor,
                borderRadius: BorderRadius.circular(30),
                border: Border.all(color: theme.dividerColor.withOpacity(0.05)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 30,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
            ),
            
            // Animated Indicator
            AnimatedPositioned(
              duration: const Duration(milliseconds: 400),
              curve: Curves.easeOutBack,
              left: itemWidth * _currentIndex + (itemWidth - 56) / 2,
              top: 9,
              child: Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: (theme.brightness == Brightness.dark ? AppTheme.accentColor : AppTheme.primaryColor).withOpacity(0.08),
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
            ),

            // Nav Items
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildNavItem(context, 0, Icons.home_rounded, l10n.home),
                _buildNavItem(context, 1, Icons.explore_rounded, l10n.explore),
                _buildNavItem(context, 2, Icons.favorite_rounded, l10n.favorites),
                _buildNavItem(context, 3, Icons.person_rounded, l10n.profile),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNavItem(BuildContext context, int index, IconData icon, String label) {
    final theme = Theme.of(context);
    final bool isSelected = _currentIndex == index;
    final Color activeColor = theme.brightness == Brightness.dark ? AppTheme.accentColor : AppTheme.primaryColor;
    final Color inactiveColor = theme.brightness == Brightness.dark ? AppTheme.darkTextSecondary : Colors.grey.shade700;
    
    return Expanded(
      child: InkWell(
        onTap: () => _onItemTapped(index),
        splashColor: Colors.transparent,
        highlightColor: Colors.transparent,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedScale(
              duration: const Duration(milliseconds: 300),
              scale: isSelected ? 1.2 : 1.0,
              child: Icon(
                icon,
                color: isSelected ? activeColor : inactiveColor,
                size: 26,
              ),
            ),
            const SizedBox(height: 4),
            AnimatedOpacity(
              duration: const Duration(milliseconds: 200),
              opacity: isSelected ? 1.0 : 0.0,
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  color: activeColor,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
