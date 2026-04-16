import 'package:flutter/material.dart';
import 'package:hotel_booking/models/room_model.dart';
import 'package:hotel_booking/screens/room/widgets/room_card.dart';
import 'package:hotel_booking/theme/app_theme.dart';
import 'package:hotel_booking/utils/responsive.dart';

class RoomGrid extends StatelessWidget {
  final List<Room> rooms;
  final bool isGrid;

  const RoomGrid({
    super.key,
    required this.rooms,
    this.isGrid = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    if (rooms.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 48),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: theme.cardColor,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.03),
                      blurRadius: 10,
                    )
                  ]
                ),
                child: Icon(
                  Icons.hotel_outlined, 
                  size: 48, 
                  color: theme.brightness == Brightness.dark 
                      ? AppTheme.darkTextSecondary.withOpacity(0.2) 
                      : Colors.grey.withOpacity(0.4)
                ),
              ),
              const SizedBox(height: 20),
              Text(
                "No hotels available in this category",
                style: TextStyle(
                  fontSize: 16, 
                  fontWeight: FontWeight.w600,
                  color: theme.textTheme.bodyLarge?.color,
                  letterSpacing: -0.2,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                "Please try another selection",
                style: TextStyle(
                  fontSize: 14,
                  color: theme.brightness == Brightness.dark 
                      ? AppTheme.darkTextSecondary 
                      : Colors.grey.shade400,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        int crossAxisCount;
        double mainAxisExtent;

        if (constraints.maxWidth >= 1100) {
          crossAxisCount = isGrid ? 4 : 3;
          mainAxisExtent = isGrid ? 320 : 160;
        } else if (constraints.maxWidth >= 850) {
          crossAxisCount = isGrid ? 3 : 2;
          mainAxisExtent = isGrid ? 300 : 155;
        } else if (constraints.maxWidth >= 600) {
          crossAxisCount = isGrid ? 2 : 1;
          mainAxisExtent = isGrid ? 290 : 150;
        } else {
          crossAxisCount = isGrid ? 2 : 1;
          mainAxisExtent = isGrid ? 280 : 145;
        }

        return GridView.builder(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: rooms.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            mainAxisSpacing: 24, 
            crossAxisSpacing: 18,
            mainAxisExtent: mainAxisExtent,
          ),
          itemBuilder: (context, index) {
            return RoomCard(
              room: rooms[index],
              isRecommended: false,
              isGrid: isGrid,
            );
          },
        );
      },
    );
  }
}
