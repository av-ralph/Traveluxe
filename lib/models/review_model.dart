class Review {
  final String id;
  final String roomId;
  final String userName;
  final String? userProfileUrl;
  final double rating;
  final String comment;
  final DateTime createdAt;

  Review({
    required this.id,
    required this.roomId,
    required this.userName,
    this.userProfileUrl,
    required this.rating,
    required this.comment,
    required this.createdAt,
  });

  factory Review.fromJson(Map<String, dynamic> json) {
    // 1. Try to find user data in common Supabase join keys
    Map<String, dynamic>? userData;
    
    // Look for 'users', 'profiles', or any key that is a Map/List (the join)
    final possibleKeys = ['users', 'profiles', 'user', 'profile'];
    for (var key in possibleKeys) {
      if (json[key] != null) {
        if (json[key] is Map<String, dynamic>) {
          userData = json[key];
        } else if (json[key] is List && (json[key] as List).isNotEmpty) {
          userData = (json[key] as List).first;
        }
        if (userData != null) break;
      }
    }

    // 2. Extract user info with fallbacks
    final name = userData?['name'] ?? 
                 userData?['full_name'] ?? 
                 userData?['username'] ?? 
                 'Guest User';
                 
    final avatar = userData?['profile_url'] ?? 
                   userData?['avatar_url'] ?? 
                   userData?['image_url'];

    return Review(
      id: json['id']?.toString() ?? '',
      roomId: json['room_id']?.toString() ?? '',
      userName: name,
      userProfileUrl: avatar,
      rating: (json['rating'] ?? 0.0).toDouble(),
      comment: json['comment'] ?? '',
      createdAt: json['created_at'] != null 
          ? DateTime.parse(json['created_at']) 
          : DateTime.now(),
    );
  }
}
