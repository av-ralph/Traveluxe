class AppUser {
  final String id; // This will map to auth_id
  final String email;
  final String fullName;
  final bool isAdmin;
  final String? profileUrl;
  final String status;

  AppUser({
    required this.id,
    required this.email,
    required this.fullName,
    required this.isAdmin,
    this.profileUrl,
    required this.status,
  });

  factory AppUser.fromJson(Map<String, dynamic> json) {
    return AppUser(
      id: json['auth_id']?.toString() ?? '',
      email: json['email'] ?? '',
      fullName: json['name'] ?? '',
      isAdmin: json['is_admin'] == true,
      profileUrl: json['profile_url'],
      status: json['status'] ?? 'Active',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'auth_id': id,
      'email': email,
      'name': fullName,
      'is_admin': isAdmin,
      'profile_url': profileUrl,
      'status': status,
    };
  }
}
