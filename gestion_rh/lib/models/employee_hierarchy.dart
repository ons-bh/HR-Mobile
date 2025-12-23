import 'package:flutter/foundation.dart';

class EmployeeHierarchy {
  final int id;
  final int superiorId;
  final int employeeId;
  final String superiorName;
  final String employeeName;
  final String? role;

  EmployeeHierarchy({
    required this.id,
    required this.superiorId,
    required this.employeeId,
    required this.superiorName,
    required this.employeeName,
    this.role,
  });

  factory EmployeeHierarchy.fromJson(Map<String, dynamic> json) {
    return EmployeeHierarchy(
      id: json['id'],
      superiorId: json['superior_id'],
      employeeId: json['employee_id'],
      superiorName: json['superior_name'] ?? '',
      employeeName: json['employee_name'] ?? '',
      role: json['role'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'superior_id': superiorId,
      'employee_id': employeeId,
      'superior_name': superiorName,
      'employee_name': employeeName,
      'role': role,
    };
  }
}

class OrganigrammeItem {
  final int id;
  final String nom;
  final String role;
  final List<OrganigrammeEmployee> employes;

  OrganigrammeItem({
    required this.id,
    required this.nom,
    required this.role,
    required this.employes,
  });

  factory OrganigrammeItem.fromJson(Map<String, dynamic> json) {
    return OrganigrammeItem(
      id: json['id'],
      nom: json['nom'],
      role: json['role'] ?? '',
      employes: (json['employes'] as List<dynamic>?)
          ?.map((e) => OrganigrammeEmployee.fromJson(e))
          .toList() ?? [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nom': nom,
      'role': role,
      'employes': employes.map((e) => e.toJson()).toList(),
    };
  }
}

class OrganigrammeEmployee {
  final int id;
  final String nom;
  final String? role;

  OrganigrammeEmployee({
    required this.id,
    required this.nom,
    this.role,
  });

  factory OrganigrammeEmployee.fromJson(Map<String, dynamic> json) {
    return OrganigrammeEmployee(
      id: json['id'],
      nom: json['nom'],
      role: json['role'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nom': nom,
      'role': role,
    };
  }
}