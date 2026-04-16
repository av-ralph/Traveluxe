import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:hotel_booking/providers/room_provider.dart';
import 'package:hotel_booking/theme/app_theme.dart';

class FilterBottomSheet extends StatefulWidget {
  const FilterBottomSheet({super.key});

  @override
  State<FilterBottomSheet> createState() => _FilterBottomSheetState();
}

class _FilterBottomSheetState extends State<FilterBottomSheet> {
  double _currentPrice = 10000;
  int _currentCapacity = 1;

  @override
  void initState() {
    super.initState();
    final provider = context.read<RoomProvider>();
    _currentPrice = provider.maxPrice ?? 10000;
    _currentCapacity = provider.minCapacity ?? 1;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: theme.scaffoldBackgroundColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Filter',
                style: theme.textTheme.displayLarge?.copyWith(fontSize: 24),
              ),
              IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.close),
              ),
            ],
          ),
          const SizedBox(height: 24),
          
          Text(
            'Price Range (up to ₱${_currentPrice.toInt()})',
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          Slider(
            value: _currentPrice,
            min: 0,
            max: 10000,
            divisions: 20,
            activeColor: AppTheme.accentColor,
            label: '₱${_currentPrice.toInt()}',
            onChanged: (value) {
              setState(() {
                _currentPrice = value;
              });
            },
          ),
          
          const SizedBox(height: 24),
          
          Text(
            'Minimum Capacity ($_currentCapacity persons)',
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _buildCapacityButton(Icons.remove, () {
                if (_currentCapacity > 1) {
                  setState(() => _currentCapacity--);
                }
              }),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Text(
                  '$_currentCapacity',
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
              _buildCapacityButton(Icons.add, () {
                if (_currentCapacity < 10) {
                  setState(() => _currentCapacity++);
                }
              }),
            ],
          ),
          
          const SizedBox(height: 40),
          
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () {
                    context.read<RoomProvider>().clearFilters();
                    Navigator.pop(context);
                  },
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                  ),
                  child: const Text('Reset'),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: ElevatedButton(
                  onPressed: () {
                    final provider = context.read<RoomProvider>();
                    provider.setMaxPrice(_currentPrice);
                    provider.setMinCapacity(_currentCapacity);
                    Navigator.pop(context);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.accentColor,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                  ),
                  child: const Text('Apply'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _buildCapacityButton(IconData icon, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey.shade300),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, size: 20),
      ),
    );
  }
}
