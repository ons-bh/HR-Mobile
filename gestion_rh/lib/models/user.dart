import 'user_details.dart';

class User {
  final int? id;
  final String name;
  final String email;
  final String? token;
  final String? profilePhotoUrl;
  final UserDetails? details;
  final String role;
  final bool status;

  User({
    this.id,
    required this.name,
    required this.email,
    this.token,
    this.profilePhotoUrl,
    this.details,
    this.role = 'user',
    this.status = true,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'],
      name: json['name'],
      email: json['email'],
      token: json['token'],
      profilePhotoUrl: json['profile_photo_url'],
      details: json['user_details'] != null ? UserDetails.fromJson(json['user_details']) : null,
      role: json['role'] ?? 'user',
      status: json['status'] ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'token': token,
      'profile_photo_url': profilePhotoUrl,
      'user_details': details?.toJson(),
      'role': role,
      'status': status,
    };
  }
}