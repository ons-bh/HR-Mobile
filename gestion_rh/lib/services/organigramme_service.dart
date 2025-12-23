import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../models/employee_hierarchy.dart';
import '../services/api_service.dart';

class OrganigrammeService {
  final ApiService _apiService = ApiService();

  /// Récupère l'organigramme complet ou filtré par supérieur
  Future<List<OrganigrammeItem>> getOrganigramme({int? superiorId}) async {
    try {
      final String endpoint = superiorId != null 
          ? 'organigramme?superior_id=$superiorId' 
          : 'organigramme';
      
      final response = await _apiService.get(endpoint);
      
      if (response['success'] == true) {
        List<dynamic> data;
        
        // Vérifier si les données sont directement une liste ou contenues dans une clé 'data'
        if (response['data'] is List) {
          data = response['data'];
        } else if (response['data'] is Map && response['data'].containsKey('data')) {
          data = response['data']['data'];
        } else {
          // Si aucun format valide n'est trouvé, retourner une liste vide
          debugPrint('Format de données inattendu: ${response['data']}');
          return [];
        }
        
        return data.map((item) => OrganigrammeItem.fromJson(item)).toList();
      } else {
        throw Exception('Échec de la récupération de l\'organigramme: ${response['message']}');
      }
    } catch (e) {
      debugPrint('Erreur lors de la récupération de l\'organigramme: $e');
      rethrow;
    }
  }

  /// Ajoute un employé sous un supérieur
  Future<EmployeeHierarchy> addEmployeeToSuperior({
    required int superiorId,
    required int employeeId,
    String? role,
  }) async {
    try {
      final response = await _apiService.post(
        'organigramme',
        {
          'superior_id': superiorId,
          'employee_id': employeeId,
          'role': role,
        },
      );

      if (response['success'] == true) {
        Map<String, dynamic> data;
        
        // Vérifier si les données sont directement une map ou contenues dans une clé 'data'
        if (response['data'] is Map<String, dynamic>) {
          data = response['data'];
          // Vérifier si les données contiennent une autre clé 'data'
          if (data.containsKey('data') && data['data'] is Map<String, dynamic>) {
            data = data['data'];
          }
        } else {
          throw Exception('Format de données inattendu pour l\'ajout à l\'organigramme');
        }
        
        return EmployeeHierarchy(
          id: data['id'],
          superiorId: data['superior']['id'],
          employeeId: data['employee']['id'],
          superiorName: data['superior']['name'],
          employeeName: data['employee']['name'],
          role: data['role'],
        );
      } else {
        throw Exception('Échec de l\'ajout à l\'organigramme: ${response['message']}');
      }
    } catch (e) {
      debugPrint('Erreur lors de l\'ajout à l\'organigramme: $e');
      rethrow;
    }
  }

  /// Supprime une relation hiérarchique
  Future<bool> removeHierarchyRelation(int hierarchyId) async {
    try {
      final response = await _apiService.delete('hierarchies/$hierarchyId');
      
      // Vérifier si la réponse indique un succès
      if (response['success'] == true) {
        return true;
      } else {
        // Extraire le message d'erreur de la réponse
        String errorMessage = response['message'] ?? 'Erreur lors de la suppression de la relation';
        
        // Si le message est dans une structure imbriquée, essayer de l'extraire
        if (response.containsKey('data') && response['data'] is Map && response['data'].containsKey('message')) {
          errorMessage = response['data']['message'];
        }
        
        throw Exception(errorMessage);
      }
    } catch (e) {
      debugPrint('Erreur lors de la suppression de la relation: ${e.toString()}');
      return false;
    }
  }
}