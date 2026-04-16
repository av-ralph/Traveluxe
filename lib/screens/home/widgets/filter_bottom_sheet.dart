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
  RangeValues _currentPriceRange = const RangeValues(0, 10000);
  int _currentCapacity = 1;
  String? _selectedBedType;
  List<String> _selectedAmenities = [];

  final List<String> _bedTypes = [
    '1 King Bed',
    '1 Queen Bed',
    '2 Double Beds',
    '1 Single Bed',
  ];

  final List<String> _amenities = [
    'WiFi',
    'Pool',
    'Gym',
    'Kitchen',
    'Parking',
    'AC',
    'TV',
    'Breakfast',
  ];

  @override
  void initState() {
    super.initState();
    final provider = context.read<RoomProvider>();
    _currentPriceRange = RangeValues(
      provider.minPrice ?? 0,
      provider.maxPrice ?? 10000,
    );
    _currentCapacity = provider.minCapacity ?? 1;
    _selectedBedType = provider.selectedBedType;
    _selectedAmenities = List.from(provider.selectedAmenities);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      decoration: BoxDecoration(
        color: theme.scaffoldBackgroundColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 20),
                decoration: BoxDecoration(
                  color: Colors.grey.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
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
            
            _buildSectionTitle('Price Range'),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('₱${_currentPriceRange.start.toInt()}'),
                Text('₱${_currentPriceRange.end.toInt()}'),
              ],
            ),
            RangeSlider(
              values: _currentPriceRange,
              min: 0,
              max: 10000,
              divisions: 20,
              activeColor: AppTheme.accentColor,
              labels: RangeLabels(
                '₱${_currentPriceRange.start.toInt()}',
                '₱${_currentPriceRange.end.toInt()}',
              ),
              onChanged: (values) {
                setState(() {
                  _currentPriceRange = values;
                });
              },
            ),
            
            const SizedBox(height: 24),
            
            _buildSectionTitle('Bed Type'),
            const SizedBox(height: 12),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: _bedTypes.map((type) {
                final isSelected = _selectedBedType == type;
                return ChoiceChip(
                  label: Text(type),
                  selected: isSelected,
                  onSelected: (selected) {
                    setState(() {
                      _selectedBedType = selected ? type : null;
                    });
                  },
                  selectedColor: AppTheme.accentColor.withOpacity(0.2),
                  labelStyle: TextStyle(
                    color: isSelected ? AppTheme.accentColor : theme.textTheme.bodyLarge?.color,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  ),
                );
              }).toList(),
            ),

            const SizedBox(height: 24),
            
            _buildSectionTitle('Amenities'),
            const SizedBox(height: 12),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: _amenities.map((amenity) {
                final isSelected = _selectedAmenities.contains(amenity);
                return FilterChip(
                  label: Text(amenity),
                  selected: isSelected,
                  onSelected: (selected) {
                    setState(() {
                      if (selected) {
                        _selectedAmenities.add(amenity);
                      } else {
                        _selectedAmenities.remove(amenity);
                      }
                    });
                  },
                  selectedColor: AppTheme.accentColor.withOpacity(0.2),
                  checkmarkColor: AppTheme.accentColor,
                  labelStyle: TextStyle(
                    color: isSelected ? AppTheme.accentColor : theme.textTheme.bodyLarge?.color,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  ),
                );
              }).toList(),
            ),
            
            const SizedBox(height: 24),
            
            _buildSectionTitle('Minimum Capacity'),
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
                    '$_currentCapacity Persons',
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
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
                      side: BorderSide(color: Colors.grey.shade300),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                    ),
                    child: const Text('Reset', style: TextStyle(color: Colors.grey)),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      final provider = context.read<RoomProvider>();
                      provider.setPriceRange(_currentPriceRange.start, _currentPriceRange.end);
                      provider.setMinCapacity(_currentCapacity);
                      provider.setBedType(_selectedBedType);
                      
                      // Update amenities in provider
                      // Since RoomProvider has toggleAmenity, we clear and add what's selected
                      // or better, add a method to set all amenities
                      provider.clearAmenities(); // I should add this method
                      for (var amenity in _selectedAmenities) {
                        provider.toggleAmenity(amenity);
                      }
                      
                      Navigator.pop(context);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.accentColor,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                      elevation: 0,
                    ),
                    child: const Text('Apply Filter'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
    );
  }

  Widget _buildCapacityButton(IconData icon, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey.shade300),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, size: 20),
      ),
    );
  }
}
