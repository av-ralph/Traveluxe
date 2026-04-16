import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:hotel_booking/models/room_model.dart';
import 'package:hotel_booking/providers/favorite_provider.dart';
import 'package:hotel_booking/utils/responsive.dart';
import 'favorite_item_card.dart';

class FavoriteList extends StatelessWidget {
  final List<Room> rooms;

  const FavoriteList({super.key, required this.rooms});

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: () => context.read<FavoriteProvider>().fetchFavorites(),
      child: LayoutBuilder(
        builder: (context, constraints) {
          if (Responsive.isDesktop(context) || constraints.maxWidth > 800) {
            return GridView.builder(
              padding: const EdgeInsets.all(24),
              itemCount: rooms.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 24,
                crossAxisSpacing: 24,
                mainAxisExtent: 420,
              ),
              itemBuilder: (context, index) {
                return FavoriteItemCard(room: rooms[index]);
              },
            );
          }
          
          return ListView.separated(
            padding: const EdgeInsets.all(20),
            itemCount: rooms.length,
            separatorBuilder: (context, index) => const SizedBox(height: 16),
            itemBuilder: (context, index) {
              return FavoriteItemCard(room: rooms[index]);
            },
          );
        },
      ),
    );
  }
}
