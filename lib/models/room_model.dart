class Room {
  final String id;
  final String name;
  final String description;
  final double price;
  final int capacity;
  final String? imageUrl;
  final List<String> imageUrls;
  final List<String> amenities;
  final DateTime createdAt;
  final String? categoryId;
  final String? location;
  final double? latitude;
  final double? longitude;
  final String bedType;
  final String roomSize;
  final bool isAvailable;
  final bool isAutoAvailability;

  Room({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.capacity,
    this.imageUrl,
    required this.imageUrls,
    required this.amenities,
    required this.createdAt,
    this.categoryId,
    this.location,
    this.latitude,
    this.longitude,
    required this.bedType,
    required this.roomSize,
    this.isAvailable = true,
    this.isAutoAvailability = true,
  });

  factory Room.fromJson(Map<String, dynamic> json) {
    return Room(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? 'Unknown Room',
      description: json['description']?.toString() ?? '',
      price: (json['price_per_night'] ?? json['price'] ?? 0).toDouble(),
      capacity: int.tryParse(json['capacity']?.toString() ?? '2') ?? 2,
      bedType: json['bed_type']?.toString() ?? '1 King Bed',
      roomSize: json['room_size']?.toString() ?? '400 sqft',
      imageUrl: json['image_url']?.toString(),
      imageUrls: List<String>.from(json['image_urls'] ?? []),
      amenities: List<String>.from(json['amenities'] ?? []),
      createdAt: json['created_at'] != null 
          ? DateTime.parse(json['created_at']) 
          : DateTime.now(),
      categoryId: json['category_id']?.toString(),
      location: json['location']?.toString(),
      latitude: json['latitude'] != null ? double.tryParse(json['latitude'].toString()) : null,
      longitude: json['longitude'] != null ? double.tryParse(json['longitude'].toString()) : null,
      isAvailable: json['is_available'] ?? true,
      isAutoAvailability: json['is_auto_availability'] ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'price_per_night': price,
      'capacity': capacity,
      'bed_type': bedType,
      'room_size': roomSize,
      'image_url': imageUrl,
      'image_urls': imageUrls,
      'amenities': amenities,
      'created_at': createdAt.toIso8601String(),
      'category_id': categoryId,
      'location': location,
      'latitude': latitude,
      'longitude': longitude,
      'is_available': isAvailable,
      'is_auto_availability': isAutoAvailability,
    };
  }
}
