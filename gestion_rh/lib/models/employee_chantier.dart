import 'package:flutter/foundation.dart';

class EmployeeChantier {
  final int id;
  final int employeeId;
  final int chantierId;
  final String employeeName;
  final DateTime dateAffectation;
  final DateTime? dateFinAffectation;
  final String role; // 'ouvrier', 'chef_equipe', 'superviseur', etc.

  EmployeeChantier({
    required this.id,
    required this.employeeId,
    required this.chantierId,
    required this.employeeName,
    required this.dateAffectation,
    this.dateFinAffectation,
    required this.role,
  });

  factory EmployeeChantier.fromJson(Map<String, dynamic> json) {
    return EmployeeChantier(
      id: json['id'],
      employeeId: json['employee_id'],
      chantierId: json['chantier_id'],
      employeeName: json['employee_name'],
      dateAffectation: DateTime.parse(json['date_affectation']),
      dateFinAffectation: json['date_fin_affectation'] != null 
          ? DateTime.parse(json['date_fin_affectation']) 
          : null,
      role: json['role'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'employee_id': employeeId,
      'chantier_id': chantierId,
      'employee_name': employeeName,
      'date_affectation': dateAffectation.toIso8601String(),
      'date_fin_affectation': dateFinAffectation?.toIso8601String(),
      'role': role,
    };
  }
}