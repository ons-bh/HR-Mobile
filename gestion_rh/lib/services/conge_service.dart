import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/conge.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../utils/constants.dart';

class LeaveService {
  // Utilisation de l'URL de base depuis les constantes
  final String baseUrl = ApiConstants.baseUrl;
      
  // Méthode pour obtenir les en-têtes d'authentification
  Future<Map<String, String>> _getAuthHeaders({bool includeContentType = true}) async {
    final storage = FlutterSecureStorage();
    final token = await storage.read(key: ApiConstants.tokenKey);
    
    if (token == null) {
      throw Exception('Non authentifié');
    }
    
    final headers = {
      'Accept': 'application/json',
      'Authorization': 'Bearer $token'
    };
    
    if (includeContentType) {
      headers['Content-Type'] = 'application/json';
    }
    
    return headers;
  }

  // Méthode pour vérifier si le serveur est accessible
  Future<bool> checkServerConnection() async {
    try {
      // Essayer d'abord le point d'extrémité test-connection
      final testConnectionUrl = Uri.parse('$baseUrl/test-connection');
      print('Vérification de la connexion au serveur (test-connection): $testConnectionUrl');
      
      try {
        final response = await http.get(
          testConnectionUrl,
          headers: {'Accept': 'application/json'},
        ).timeout(const Duration(seconds: ApiConstants.requestTimeout));
        
        print('Statut de la réponse test-connection: ${response.statusCode}');
        print('Corps de la réponse test-connection: ${response.body}');
        
        if (response.statusCode == 200) {
          return true;
        }
      } catch (testConnectionError) {
        print('Erreur lors de la vérification test-connection: $testConnectionError');
        // Continuer avec health-check si test-connection échoue
      }
      
      // Essayer ensuite le point d'extrémité health-check
      final healthCheckUrl = Uri.parse('$baseUrl/health-check');
      print('Vérification de la connexion au serveur (health-check): $healthCheckUrl');
      
      try {
        final response = await http.get(
          healthCheckUrl,
          headers: {'Accept': 'application/json'},
        ).timeout(const Duration(seconds: ApiConstants.requestTimeout));
        
        print('Statut de la réponse health-check: ${response.statusCode}');
        print('Corps de la réponse health-check: ${response.body}');
        
        if (response.statusCode == 200) {
          return true;
        }
      } catch (healthCheckError) {
        print('Erreur lors de la vérification health-check: $healthCheckError');
        // Continuer avec la vérification de base si health-check échoue
      }
      
      // Si les deux échouent, essayer la racine de l'API
      final rootUrl = Uri.parse(baseUrl);
      print('Vérification de la connexion au serveur (racine): $rootUrl');
      
      final rootResponse = await http.get(
        rootUrl,
        headers: {'Accept': 'application/json'},
      ).timeout(const Duration(seconds: ApiConstants.requestTimeout));
      
      print('Statut de la réponse racine: ${rootResponse.statusCode}');
      print('Corps de la réponse racine: ${rootResponse.body}');
      
      // Considérer toute réponse comme un succès, même si ce n'est pas un 200
      // car cela signifie que le serveur est accessible
      return true;
    } catch (e) {
      print('Erreur de connexion au serveur: $e');
      return false;
    }
  }

  Future<bool> submitLeaveRequest(Conge conge) async {
    try {
      // Vérifier d'abord si le serveur est accessible
      print('Vérification de la connexion au serveur avant soumission...');
      final isConnected = await checkServerConnection();
      if (!isConnected) {
        print('Échec de la vérification de connexion au serveur');
        throw Exception('Impossible de se connecter au serveur. Veuillez vérifier votre connexion internet et que le serveur est en cours d\'exécution.');
      }
      print('Connexion au serveur vérifiée avec succès');
      
      
      final headers = await _getAuthHeaders();
      print('En-têtes d\'authentification: $headers');
      
      // Afficher les données envoyées pour le débogage
      final jsonData = conge.toJson();
      print('Données envoyées: ${jsonEncode(jsonData)}');
      
      // Vérifier l'URL complète
      final url = Uri.parse('$baseUrl/conges');
      print('URL de la requête: $url');
      
      final response = await http.post(
        url,
        headers: headers,
        body: jsonEncode(jsonData),
      ).timeout(const Duration(seconds: 30)); // Augmenter le timeout pour les réseaux lents
      
      // Afficher la réponse complète pour le débogage
      print('Statut de la réponse: ${response.statusCode}');
      print('En-têtes de la réponse: ${response.headers}');
      print('Corps de la réponse: ${response.body}');
      
      if (response.statusCode == 200 || response.statusCode == 201) {
        return true;
      } else if (response.statusCode == 401) {
        // Erreur d'authentification
        print('Erreur d\'authentification. Token invalide ou expiré.');
        throw Exception('Votre session a expiré. Veuillez vous reconnecter.');
      } else if (response.statusCode == 403) {
        // Erreur d'autorisation
        print('Erreur d\'autorisation. L\'utilisateur n\'a pas les droits nécessaires.');
        throw Exception('Vous n\'avez pas les droits nécessaires pour effectuer cette action.');
      } else if (response.statusCode == 422) {
        // Erreur de validation
        try {
          final errorData = jsonDecode(response.body);
          if (errorData.containsKey('errors')) {
            final errors = errorData['errors'];
            final errorMessages = errors.entries.map((e) => '${e.key}: ${e.value.join(', ')}').join('\n');
            throw Exception('Erreurs de validation:\n$errorMessages');
          } else {
            throw Exception('Erreur de validation des données');
          }
        } catch (e) {
          if (e is FormatException) {
            throw Exception('Erreur de validation des données');
          }
          rethrow;
        }
      } else if (response.statusCode == 500) {
        // Erreur serveur
        print('Erreur serveur interne. Vérifier les logs du serveur.');
        try {
          final errorData = jsonDecode(response.body);
          if (errorData.containsKey('message')) {
            throw Exception('Erreur serveur: ${errorData['message']}');
          } else {
            throw Exception('Une erreur est survenue sur le serveur. Veuillez contacter l\'administrateur.');
          }
        } catch (e) {
          if (e is FormatException) {
            throw Exception('Une erreur est survenue sur le serveur. Veuillez contacter l\'administrateur.');
          }
          rethrow;
        }
      } else {
        // Autres erreurs
        try {
          final errorData = jsonDecode(response.body);
          if (errorData.containsKey('message')) {
            throw Exception(errorData['message']);
          } else if (errorData.containsKey('errors')) {
            // Gérer les erreurs de validation
            final errors = errorData['errors'];
            final errorMessages = errors.entries.map((e) => '${e.key}: ${e.value.join(', ')}').join('\n');
            throw Exception('Erreurs de validation:\n$errorMessages');
          } else {
            throw Exception('Erreur lors de la soumission: ${response.body}');
          }
        } catch (e) {
          if (e is FormatException) {
            // Si le corps n'est pas du JSON valide
            throw Exception('Erreur ${response.statusCode}: ${response.reasonPhrase}\nCorps: ${response.body}');
          }
          rethrow;
        }
      }  
    } catch (e) {
      print('Erreur lors de la soumission de la demande: $e');
      rethrow;
    }
  }

  Future<List<Conge>> fetchLeaves() async {
    try {
      final headers = await _getAuthHeaders(includeContentType: false);
      
      final response = await http.get(
        Uri.parse('$baseUrl/conges'),
        headers: headers,
      );
      
      if (response.statusCode == 200) {
        List<dynamic> data = jsonDecode(response.body);
        return data.map((e) => Conge.fromJson(e)).toList();
      }
      
      // Essayer de décoder le message d'erreur
      try {
        final errorData = jsonDecode(response.body);
        throw Exception(errorData['message'] ?? 'Erreur lors de la récupération des congés');
      } catch (e) {
        throw Exception('Erreur ${response.statusCode}: ${response.reasonPhrase}');
      }
    } catch (e) {
      print('Erreur lors de la récupération des congés: $e');
      rethrow;
    }
  }
  
  // Méthode pour récupérer un congé spécifique
  Future<Conge> fetchLeave(int id) async {
    try {
      final headers = await _getAuthHeaders(includeContentType: false);
      
      final response = await http.get(
        Uri.parse('$baseUrl/conges/$id'),
        headers: headers,
      );
      
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return Conge.fromJson(data);
      }
      
      // Essayer de décoder le message d'erreur
      try {
        final errorData = jsonDecode(response.body);
        throw Exception(errorData['message'] ?? 'Erreur lors de la récupération du congé');
      } catch (e) {
        throw Exception('Erreur ${response.statusCode}: ${response.reasonPhrase}');
      }
    } catch (e) {
      print('Erreur lors de la récupération du congé: $e');
      rethrow;
    }
  }
  
  // Méthode pour mettre à jour un congé
  Future<bool> updateLeave(int id, Map<String, dynamic> data) async {
    try {
      final headers = await _getAuthHeaders();
      
      final response = await http.put(
        Uri.parse('$baseUrl/conges/$id'),
        headers: headers,
        body: jsonEncode(data),
      );
      
      if (response.statusCode == 200) {
        return true;
      }
      
      // Essayer de décoder le message d'erreur
      try {
        final errorData = jsonDecode(response.body);
        throw Exception(errorData['message'] ?? 'Erreur lors de la mise à jour du congé');
      } catch (e) {
        throw Exception('Erreur ${response.statusCode}: ${response.reasonPhrase}');
      }
    } catch (e) {
      print('Erreur lors de la mise à jour du congé: $e');
      rethrow;
    }
  }
  
  // Méthode pour supprimer un congé
  Future<bool> deleteLeave(int id) async {
    try {
      final headers = await _getAuthHeaders();
      
      final response = await http.delete(
        Uri.parse('$baseUrl/conges/$id'),
        headers: headers,
      );
      
      if (response.statusCode == 200 || response.statusCode == 204) {
        return true;
      }
      
      // Essayer de décoder le message d'erreur
      try {
        final errorData = jsonDecode(response.body);
        throw Exception(errorData['message'] ?? 'Erreur lors de la suppression du congé');
      } catch (e) {
        throw Exception('Erreur ${response.statusCode}: ${response.reasonPhrase}');
      }
    } catch (e) {
      print('Erreur lors de la suppression du congé: $e');
      rethrow;
    }
  }
  
  // Méthode pour récupérer les statistiques des congés (admin uniquement)
  Future<Map<String, dynamic>> fetchLeaveStats() async {
    try {
      final headers = await _getAuthHeaders(includeContentType: false);
      
      final response = await http.get(
        Uri.parse('$baseUrl/conges/stats'),
        headers: headers,
      );
      
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }
      
      // Essayer de décoder le message d'erreur
      try {
        final errorData = jsonDecode(response.body);
        throw Exception(errorData['message'] ?? 'Erreur lors de la récupération des statistiques');
      } catch (e) {
        throw Exception('Erreur ${response.statusCode}: ${response.reasonPhrase}');
      }
    } catch (e) {
      print('Erreur lors de la récupération des statistiques: $e');
      rethrow;
    }
  }
}
