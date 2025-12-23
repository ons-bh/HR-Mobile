class Mission {
  final int? id;
  final String titre;
  final String description;
  final String lieu;
  final DateTime dateDebut;
  final DateTime dateFin;
  final String etat;
  final int? userId;
  final Map<String, dynamic>? user;

  Mission({
    this.id,
    required this.titre,
    required this.description,
    required this.lieu,
    required this.dateDebut,
    required this.dateFin,
    this.etat = "en attente",
    this.userId,
    this.user,
  });

  factory Mission.fromJson(Map<String, dynamic> json) {
    return Mission(
      id: json['id'],
      titre: json['titre'],
      description: json['description'],
      lieu: json['lieu'],
      dateDebut: DateTime.parse(json['dateDebut']),
      dateFin: DateTime.parse(json['dateFin']),
      etat: json['etat'],
      userId: json['user_id'],
      user: json['user'],
    );
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {
      'titre': titre,
      'description': description,
      'lieu': lieu,
      'dateDebut': dateDebut.toIso8601String().split('T')[0],
      'dateFin': dateFin.toIso8601String().split('T')[0],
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