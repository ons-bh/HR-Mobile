class Employee {
  final int id;
  final String name;
  final String email;
  final String? position;
  final String? department;

  Employee({
    required this.id,
    required this.name,
    required this.email,
    this.position,
    this.department,
  });

  factory Employee.fromJson(Map<String, dynamic> json) {
    return Employee(
      id: json['id'],
      name: json['name'],
      email: json['email'],
      position: json['position'],
      department: json['department'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'position': position,
      'department': department,
    };
  }
}