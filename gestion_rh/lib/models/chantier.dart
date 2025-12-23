import 'package:flutter/foundation.dart';

class Chantier {
  final int id;
  final String nom;
  final DateTime dateDebut;
  final DateTime? dateFin;
  final String? description;
  final String? location;
  final String status; // 'en_cours', 'terminé', 'planifié'

  Chantier({
    required this.id,
    required this.nom,
    required this.dateDebut,
    this.dateFin,
    this.description,
    this.location,
    required this.status,
  });

  factory Chantier.fromJson(Map<String, dynamic> json) {
    return Chantier(
      id: json['id'],
      nom: json['nom'],
      dateDebut: DateTime.parse(json['dateDebut']),
      dateFin: json['dateFin'] != null ? DateTime.parse(json['dateFin']) : null,
      description: json['description'],
      location: json['location'],
      status: json['status'] != null ? json['status'] : 'en_cours',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nom': nom,
      'dateDebut': dateDebut.toIso8601String(),
      'dateFin': dateFin?.toIso8601String(),
      'description': description,
      'location': location,
      'status': status,
    };
  }
}