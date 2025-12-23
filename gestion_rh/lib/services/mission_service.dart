import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../models/mission.dart';
import '../utils/constants.dart';

class MissionService {
  final String baseUrl = ApiConstants.baseUrl;
  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  // Méthode pour obtenir les en-têtes d'authentification
  Future<Map<String, String>> _getAuthHeaders({bool includeContentType = true}) async {
    final token = await _storage.read(key: ApiConstants.tokenKey);
    
    if (token == null) {
      throw Exception('Non authentifié');
    }
    
    final headers = {
      'Accept': 'application/json',
      if (includeContentType) 'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    };
    
    return headers;
  }

  // Méthode pour vérifier la connexion au serveur
  Future<bool> checkServerConnection() async {
    try {
      // Essayer plusieurs points d'extrémité pour vérifier la connexion
      final endpoints = [
        '$baseUrl/test-connection',
        '$baseUrl/health-check',
        baseUrl,
      ];

      for (final endpoint in endpoints) {
        try {
          final response = await http.get(Uri.parse(endpoint)).timeout(
                Duration(seconds: ApiConstants.requestTimeout),
              );

          if (response.statusCode == 200) {
            print('Connexion au serveur réussie via $endpoint');
            return true;
          }
        } catch (e) {
          print('Échec de la connexion à $endpoint: $e');
          // Continuer avec le prochain point d'extrémité
        }
      }

      print('Tous les points d\'extrémité ont échoué');
      return false;
    } catch (e) {
      print('Erreur lors de la vérification de la connexion: $e');
      return false;
    }
  }

  // Méthode pour récupérer la liste des missions
  Future<List<Mission>> fetchMissions() async {
    try {
      final headers = await _getAuthHeaders();
      final response = await http.get(
        Uri.parse('$baseUrl/missions'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.map((json) => Mission.fromJson(json)).toList();
      } else {
        throw Exception('Échec de la récupération des missions: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Erreur lors de la récupération des missions: $e');
    }
  }

  // Méthode pour soumettre un ordre de mission
  Future<bool> submitMission(Mission mission) async {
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
      final jsonData = mission.toJson();
      print('Données envoyées: ${jsonEncode(jsonData)}');
      
      // Vérifier l'URL complète
      final url = Uri.parse('$baseUrl/missions');
      print('URL de la requête: $url');
      
      final response = await http.post(
        url,
        headers: headers,
        body: jsonEncode(jsonData),
      ).timeout(Duration(seconds: ApiConstants.requestTimeout));
      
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
      print('Erreur lors de la soumission de la mission: $e');
      rethrow;
    }
  }

  // Méthode pour mettre à jour une mission
  Future<bool> updateMission(int id, Map<String, dynamic> data) async {
    try {
      // Vérifier d'abord si le serveur est accessible
      print('Vérification de la connexion au serveur avant mise à jour...');
      final isConnected = await checkServerConnection();
      if (!isConnected) {
        print('Échec de la vérification de connexion au serveur');
        throw Exception('Impossible de se connecter au serveur. Veuillez vérifier votre connexion internet et que le serveur est en cours d\'exécution.');
      }
      print('Connexion au serveur vérifiée avec succès');
      
      final headers = await _getAuthHeaders();
      print('En-têtes d\'authentification: $headers');
      
      // Afficher les données envoyées pour le débogage
      print('Données envoyées: ${jsonEncode(data)}');
      
      // Vérifier l'URL complète
      final url = Uri.parse('$baseUrl/missions/$id');
      print('URL de la requête: $url');
      
      final response = await http.put(
        url,
        headers: headers,
        body: jsonEncode(data),
      ).timeout(Duration(seconds: ApiConstants.requestTimeout));
      
      // Afficher la réponse complète pour le débogage
      print('Statut de la réponse: ${response.statusCode}');
      print('En-têtes de la réponse: ${response.headers}');
      print('Corps de la réponse: ${response.body}');
      
      if (response.statusCode == 200) {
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
            throw Exception('Erreur lors de la mise à jour: ${response.body}');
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
      print('Erreur lors de la mise à jour de la mission: $e');
      rethrow;
    }
  }

  // Méthode pour annuler une mission
  Future<bool> cancelMission(int id) async {
    try {
      // Vérifier d'abord si le serveur est accessible
      print('Vérification de la connexion au serveur avant annulation...');
      final isConnected = await checkServerConnection();
      if (!isConnected) {
        print('Échec de la vérification de connexion au serveur');
        throw Exception('Impossible de se connecter au serveur. Veuillez vérifier votre connexion internet et que le serveur est en cours d\'exécution.');
      }
      print('Connexion au serveur vérifiée avec succès');
      
      final headers = await _getAuthHeaders();
      print('En-têtes d\'authentification: $headers');
      
      // Vérifier l'URL complète
      final url = Uri.parse('$baseUrl/missions/$id/cancel');
      print('URL de la requête: $url');
      
      final response = await http.post(
        url,
        headers: headers,
      ).timeout(Duration(seconds: ApiConstants.requestTimeout));
      
      // Afficher la réponse complète pour le débogage
      print('Statut de la réponse: ${response.statusCode}');
      print('En-têtes de la réponse: ${response.headers}');
      print('Corps de la réponse: ${response.body}');
      
      if (response.statusCode == 200) {
        return true;
      } else if (response.statusCode == 401) {
        // Erreur d'authentification
        print('Erreur d\'authentification. Token invalide ou expiré.');
        throw Exception('Votre session a expiré. Veuillez vous reconnecter.');
      } else if (response.statusCode == 403) {
        // Erreur d'autorisation
        print('Erreur d\'autorisation. L\'utilisateur n\'a pas les droits nécessaires.');
        throw Exception('Vous n\'avez pas les droits nécessaires pour effectuer cette action.');
      } else {
        // Autres erreurs
        try {
          final errorData = jsonDecode(response.body);
          if (errorData.containsKey('message')) {
            throw Exception(errorData['message']);
          } else {
            throw Exception('Erreur lors de l\'annulation: ${response.body}');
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
      print('Erreur lors de l\'annulation de la mission: $e');
      rethrow;
    }
  }
}