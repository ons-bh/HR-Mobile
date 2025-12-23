class Avance {
  final int? id;
  final String type;
  final DateTime date;
  final double montant;
  final String etat;
  final int? userId;
  final Map<String, dynamic>? user;

  Avance({
    this.id,
    required this.type,
    required this.date,
    required this.montant,
    this.etat = "en attente",
    this.userId,
    this.user,
  });

  factory Avance.fromJson(Map<String, dynamic> json) {
    return Avance(
      id: json['id'],
      type: json['type'],
      date: DateTime.parse(json['date']),
      montant: double.parse(json['montant'].toString()),
      etat: json['etat'],
      userId: json['user_id'],
      user: json['user'],
    );
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {
      'type': type,
      'date': date.toIso8601String(),
      'montant': montant,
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