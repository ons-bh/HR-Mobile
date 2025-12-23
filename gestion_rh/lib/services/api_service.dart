import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../utils/constants.dart';

class ApiService {
  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  // Méthode pour obtenir les en-têtes d'authentification
  Future<Map<String, String>> _getHeaders() async {
    final token = await _storage.read(key: ApiConstants.tokenKey);
    final headers = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
    print('En-têtes d\'authentification: $headers');
    return headers;
  }

  // Méthode GET générique
  Future<Map<String, dynamic>> get(String endpoint) async {
    final url = Uri.parse('${ApiConstants.baseUrl}/$endpoint');
    print('GET request to: $url');
    
    try {
      final headers = await _getHeaders();
      final response = await http.get(
        url,
        headers: headers,
      ).timeout(Duration(seconds: ApiConstants.requestTimeout), onTimeout: () {
        throw Exception('La requête a pris trop de temps à s\'exécuter. Veuillez vérifier votre connexion internet.');
      });

      return _processResponse(response);
    } catch (e) {
      print('Erreur lors de la requête GET: ${e.toString()}');
      return {
        'success': false,
        'message': 'Erreur de connexion: ${e.toString()}',
        'data': {},
        'status_code': 0,
      };
    }
  }

  // Méthode POST générique
  Future<Map<String, dynamic>> post(String endpoint, Map<String, dynamic> data) async {
    final url = Uri.parse('${ApiConstants.baseUrl}/$endpoint');
    print('POST request to: $url');
    print('POST data: ${jsonEncode(data)}');
    
    try {
      final headers = await _getHeaders();
      final response = await http.post(
        url,
        headers: headers,
        body: jsonEncode(data),
      ).timeout(Duration(seconds: ApiConstants.requestTimeout), onTimeout: () {
        throw Exception('La requête a pris trop de temps à s\'exécuter. Veuillez vérifier votre connexion internet.');
      });

      return _processResponse(response);
    } catch (e) {
      print('Erreur lors de la requête POST: ${e.toString()}');
      return {
        'success': false,
        'message': 'Erreur de connexion: ${e.toString()}',
        'data': {},
        'status_code': 0,
      };
    }
  }

  // Méthode PUT générique
  Future<Map<String, dynamic>> put(String endpoint, Map<String, dynamic> data) async {
    final url = Uri.parse('${ApiConstants.baseUrl}/$endpoint');
    print('PUT request to: $url');
    print('PUT data: ${jsonEncode(data)}');
    
    try {
      final headers = await _getHeaders();
      final response = await http.put(
        url,
        headers: headers,
        body: jsonEncode(data),
      ).timeout(Duration(seconds: ApiConstants.requestTimeout), onTimeout: () {
        throw Exception('La requête a pris trop de temps à s\'exécuter. Veuillez vérifier votre connexion internet.');
      });

      return _processResponse(response);
    } catch (e) {
      print('Erreur lors de la requête PUT: ${e.toString()}');
      return {
        'success': false,
        'message': 'Erreur de connexion: ${e.toString()}',
        'data': {},
        'status_code': 0,
      };
    }
  }

  // Méthode DELETE générique
  Future<Map<String, dynamic>> delete(String endpoint) async {
    final url = Uri.parse('${ApiConstants.baseUrl}/$endpoint');
    print('DELETE request to: $url');
    
    try {
      final headers = await _getHeaders();
      final response = await http.delete(
        url,
        headers: headers,
      ).timeout(Duration(seconds: ApiConstants.requestTimeout), onTimeout: () {
        throw Exception('La requête a pris trop de temps à s\'exécuter. Veuillez vérifier votre connexion internet.');
      });

      return _processResponse(response);
    } catch (e) {
      print('Erreur lors de la requête DELETE: ${e.toString()}');
      return {
        'success': false,
        'message': 'Erreur de connexion: ${e.toString()}',
        'data': {},
        'status_code': 0,
      };
    }
  }

  // Méthode pour traiter la réponse
  Map<String, dynamic> _processResponse(http.Response response) {
    print('Traitement de la réponse - Status: ${response.statusCode}');
    print('Headers: ${response.headers}');
    print('Body: ${response.body}');
    
    try {
      // Vérifier si le corps de la réponse est vide
      if (response.body.isEmpty) {
        print('Corps de la réponse vide');
        return {
          'success': response.statusCode >= 200 && response.statusCode < 300,
          'status_code': response.statusCode,
          'data': {},
          'message': 'Aucune donnée retournée',
        };
      }
      
      // Essayer de décoder le JSON
      final responseData = jsonDecode(response.body);
      final bool isSuccess = response.statusCode >= 200 && response.statusCode < 300;
      
      // Gérer les différents codes de statut
      String message;
      if (isSuccess) {
        // Extraire le message de succès
        if (responseData is Map && responseData.containsKey('message')) {
          message = responseData['message'];
        } else {
          message = 'Succès';
        }
      } else if (response.statusCode == 401) {
        message = 'Session expirée. Veuillez vous reconnecter.';
        // Supprimer le token car il est invalide
        deleteToken();
      } else if (response.statusCode == 403) {
        message = 'Accès refusé. Vous n\'avez pas les permissions nécessaires.';
      } else if (response.statusCode == 404) {
        message = 'Ressource non trouvée.';
      } else if (response.statusCode == 422) {
        // Erreurs de validation
        if (responseData is Map) {
          if (responseData.containsKey('errors')) {
            final errors = responseData['errors'];
            message = errors.entries.map((e) => '${e.key}: ${e.value.join(', ')}').join('\n');
          } else if (responseData.containsKey('message')) {
            message = responseData['message'];
          } else {
            message = 'Erreur de validation des données';
          }
        } else {
          message = 'Erreur de validation des données';
        }
      } else if (response.statusCode == 500) {
        message = 'Erreur serveur. Veuillez réessayer plus tard.';
      } else {
        // Extraire le message d'erreur
        if (responseData is Map && responseData.containsKey('message')) {
          message = responseData['message'];
        } else {
          message = 'Erreur inconnue';
        }
      }
      
      print('Réponse traitée: Success=${isSuccess}, Message=${message}');
      
      // Extraire les données correctement
      dynamic data;
      if (responseData is Map) {
        // Si la réponse est une Map, vérifier s'il y a une clé 'data'
        if (responseData.containsKey('data')) {
          data = responseData['data'];
          // Vérifier si data est également une Map avec une clé 'data'
          if (data is Map && data.containsKey('data')) {
            data = data['data'];
          }
        } else {
          // Si pas de clé 'data', utiliser la réponse complète comme données
          data = responseData;
        }
      } else if (responseData is List) {
        // Si la réponse est une liste, l'utiliser directement
        data = responseData;
      } else {
        // Pour tout autre type de données
        data = responseData;
      }
      
      return {
        'success': isSuccess,
        'status_code': response.statusCode,
        'data': data,
        'message': message,
      };
    } catch (e) {
      print('Erreur lors du traitement de la réponse: ${e.toString()}');
      return {
        'success': false,
        'status_code': response.statusCode,
        'message': 'Erreur de traitement de la réponse: ${e.toString()}',
        'data': {}
      };
    }
  }

  // Méthode pour sauvegarder le token
  Future<void> saveToken(String token) async {
    await _storage.write(key: ApiConstants.tokenKey, value: token);
    print('Token sauvegardé avec succès');
  }

  // Méthode pour récupérer le token
  Future<String?> getToken() async {
    final token = await _storage.read(key: ApiConstants.tokenKey);
    print('Token récupéré: ${token != null ? 'Présent' : 'Absent'}');
    return token;
  }

  // Méthode pour supprimer le token
  Future<void> deleteToken() async {
    await _storage.delete(key: ApiConstants.tokenKey);
    print('Token supprimé avec succès');
  }
}