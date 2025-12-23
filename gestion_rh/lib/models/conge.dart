class Conge {
  final int? id;
  final String type;
  final DateTime dateDebut;
  final DateTime dateFin;
  final int nbJours;
  final String etat;
  final int? userId; // Ajout de l'ID de l'utilisateur
  final Map<String, dynamic>? user; // Ajout des informations de l'utilisateur

  Conge({
    this.id,
    required this.type,
    required this.dateDebut,
    required this.dateFin,
    required this.nbJours,
    this.etat = "en attente",
    this.userId,
    this.user,
  });

  factory Conge.fromJson(Map<String, dynamic> json) {
    return Conge(
      id: json['id'],
      type: json['type'],
      dateDebut: DateTime.parse(json['dateDebut']),
      dateFin: DateTime.parse(json['dateFin']),
      nbJours: json['nbJours'],
      etat: json['etat'],
      userId: json['user_id'],
      user: json['user'],
    );
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {
      'type': type,
      'dateDebut': dateDebut.toIso8601String(),
      'dateFin': dateFin.toIso8601String(),
      'nbJours': nbJours,
      'etat': etat,
    };
    
    // N'inclure l'ID que s'il est défini
    if (id != null) {
      data['id'] = id;
    }
    
    // N'inclure l'ID de l'utilisateur que s'il est défini
    if (userId != null) {
      data['user_id'] = userId;
    }
    
    return data;
  }
}
