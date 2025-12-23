import 'dart:convert';
import '../models/user.dart';
import 'api_service.dart';

class UserService {
  final ApiService _apiService = ApiService();

  /// Récupère la liste de tous les utilisateurs
  Future<List<User>> getUsers() async {
    try {
      final result = await _apiService.get('users');
      
      if (result['success'] == true) {
        // Vérifier si result['data'] est une Map ou une List
        if (result['data'] is Map<String, dynamic>) {
          // Si c'est une Map, vérifier s'il y a une clé 'users' ou similaire
          final Map<String, dynamic> dataMap = result['data'];
          if (dataMap.containsKey('users')) {
            final List<dynamic> usersData = dataMap['users'];
            return usersData.map((userData) => User.fromJson(userData)).toList();
          } else {
            // Si pas de clé 'users', essayer de trouver une liste dans les valeurs
            for (var key in dataMap.keys) {
              if (dataMap[key] is List) {
                final List<dynamic> usersData = dataMap[key];
                return usersData.map((userData) => User.fromJson(userData)).toList();
              }
            }
            // Si aucune liste trouvée, retourner une liste vide
            print('Aucune liste d\'utilisateurs trouvée dans les données: ${dataMap}');
            return [];
          }
        } else if (result['data'] is List) {
          // Si c'est déjà une liste, l'utiliser directement
          final List<dynamic> usersData = result['data'];
          return usersData.map((userData) => User.fromJson(userData)).toList();
        } else {
          // Type inattendu
          print('Type de données inattendu: ${result['data'].runtimeType}');
          return [];
        }
      } else {
        throw Exception(result['message'] ?? 'Erreur lors de la récupération des utilisateurs');
      }
    } catch (e) {
      throw Exception('Erreur lors de la récupération des utilisateurs: ${e.toString()}');
    }
  }

  /// Récupère un utilisateur par son ID
  Future<User> getUserById(int id) async {
    try {
      final result = await _apiService.get('users/$id');
      
      if (result['success'] == true) {
        final userData = result['data'];
        return User.fromJson(userData);
      } else {
        throw Exception(result['message'] ?? 'Erreur lors de la récupération de l\'utilisateur');
      }
    } catch (e) {
      throw Exception('Erreur lors de la récupération de l\'utilisateur: ${e.toString()}');
    }
  }

  /// Crée un nouvel utilisateur
  Future<User> createUser(Map<String, dynamic> userData) async {
    try {
      final result = await _apiService.post('users', userData);
      
      if (result['success'] == true) {
        final newUserData = result['data'];
        return User.fromJson(newUserData);
      } else {
        throw Exception(result['message'] ?? 'Erreur lors de la création de l\'utilisateur');
      }
    } catch (e) {
      throw Exception('Erreur lors de la création de l\'utilisateur: ${e.toString()}');
    }
  }

  /// Met à jour un utilisateur existant
  Future<User> updateUser(int id, Map<String, dynamic> userData) async {
    try {
      final result = await _apiService.put('users/$id', userData);
      
      if (result['success'] == true) {
        final updatedUserData = result['data'];
        return User.fromJson(updatedUserData);
      } else {
        throw Exception(result['message'] ?? 'Erreur lors de la mise à jour de l\'utilisateur');
      }
    } catch (e) {
      throw Exception('Erreur lors de la mise à jour de l\'utilisateur: ${e.toString()}');
    }
  }

  /// Supprime un utilisateur
  Future<bool> deleteUser(int id) async {
    try {
      final result = await _apiService.delete('users/$id');
      
      if (result['success'] == true) {
        return true;
      } else {
        throw Exception(result['message'] ?? 'Erreur lors de la suppression de l\'utilisateur');
      }
    } catch (e) {
      throw Exception('Erreur lors de la suppression de l\'utilisateur: ${e.toString()}');
    }
  }

  /// Change le statut d'un utilisateur (actif/inactif)
  Future<bool> toggleUserStatus(int id) async {
    try {
      final result = await _apiService.put('users/$id/toggle-status', {});
      
      if (result['success'] == true) {
        return true;
      } else {
        throw Exception(result['message'] ?? 'Erreur lors du changement de statut de l\'utilisateur');
      }
    } catch (e) {
      throw Exception('Erreur lors du changement de statut de l\'utilisateur: ${e.toString()}');
    }
  }
}