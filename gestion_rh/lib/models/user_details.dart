class UserDetails {
  final int? id;
  final int? userId;
  final String? phoneNumber;
  final String? address;

  final String? position;

  UserDetails({
    this.id,
    this.userId,
    this.phoneNumber,
    this.address,
    this.position,
  });

  factory UserDetails.fromJson(Map<String, dynamic> json) {
    return UserDetails(
      id: json['id'],
      userId: json['user_id'],
      phoneNumber: json['phone_number'],
      address: json['address'],
      position: json['position'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'phone_number': phoneNumber,
      'address': address,
      'position': position,
    };
  }

  UserDetails copyWith({
    int? id,
    int? userId,
    String? phoneNumber,
    String? address,
    String? position,
  }) {
    return UserDetails(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      address: address ?? this.address,
      position: position ?? this.position,
    );
  }
}
