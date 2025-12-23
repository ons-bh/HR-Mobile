import 'package:flutter/foundation.dart';

class Pointage {
  final int id;
  final int employeeId;
  final int chantierId;
  final String employeeName;
  final String chantierName;
  final DateTime date;
  final String heureArrivee;
  final String? heureDepart;
  final String status; // 'present', 'absent', 'retard', 'conge'
  final String? notes;

  Pointage({
    required this.id,
    required this.employeeId,
    required this.chantierId,
    required this.employeeName,
    required this.chantierName,
    required this.date,
    required this.heureArrivee,
    this.heureDepart,
    required this.status,
    this.notes,
  });

  factory Pointage.fromJson(Map<String, dynamic> json) {
    return Pointage(
      id: json['id'],
      employeeId: json['user_id'] ?? json['employee_id'], // Accepte les deux formats pour la rétrocompatibilité
      chantierId: json['chantier_id'],
      employeeName: json['employee_name'],
      chantierName: json['chantier_name'],
      date: DateTime.parse(json['date']),
      heureArrivee: json['heure_arrivee'],
      heureDepart: json['heure_depart'],
      status: json['status'],
      notes: json['notes'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': employeeId, // Changé de 'employee_id' à 'user_id' pour correspondre au backend
      'chantier_id': chantierId,
      'employee_name': employeeName,
      'chantier_name': chantierName,
      'date': date.toIso8601String(),
      'heure_arrivee': heureArrivee,
      'heure_depart': heureDepart,
      'status': status,
      'notes': notes,
    };
  }
}