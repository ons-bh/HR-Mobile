import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import '../models/chantier.dart';
import '../models/employee_chantier.dart';
import '../models/pointage.dart';
import '../services/api_service.dart';
import 'auth_provider.dart';
import '../utils/constants.dart';
import 'package:http/http.dart' as http;

class ChantierProvider with ChangeNotifier {
  List<Chantier> _chantiers = [];
  List<EmployeeChantier> _employeesChantier = [];
  List<Pointage> _pointages = [];
  bool _isLoading = false;
  String? _error;

  final ApiService _apiService = ApiService();

  ChantierProvider();

  List<Chantier> get chantiers => _chantiers;
  List<EmployeeChantier> get employeesChantier => _employeesChantier;
  List<Pointage> get pointages => _pointages;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // Vérifier la connectivité au serveur
  Future<bool> checkServerConnectivity() async {
    try {
      print('Vérification de la connectivité au serveur...');
      print('URL de test: ${ApiConstants.baseUrl}/test-connection');
      final response = await http.get(
        Uri.parse('${ApiConstants.baseUrl}/test-connection'),
        headers: {'Accept': 'application/json'},
      ).timeout(const Duration(seconds: 5));
      
      print('Statut de la réponse: ${response.statusCode}');
      print('Corps de la réponse: ${response.body}');
      return response.statusCode >= 200 && response.statusCode < 300;
    } catch (e) {
      print('Erreur de connectivité: $e');
      print('Détails de l\'erreur: ${e.toString()}');
      return false;
    }
  }

  // Récupérer la liste des chantiers
  Future<void> fetchChantiers() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      print('Tentative de récupération des chantiers...');
      
      // Vérifier d'abord la connectivité
      final isConnected = await checkServerConnectivity();
      if (!isConnected) {
        _error = 'Impossible de se connecter au serveur. Veuillez vérifier votre connexion réseau et l\'état du serveur.';
        print('Erreur de connectivité: $_error');
        _isLoading = false;
        notifyListeners();
        return;
      }
      
      final result = await _apiService.get('chantiers');
      print('Résultat de la requête: $result');

      if (result['success']) {
        final data = result['data'];
        try {
          if (data != null) {
            // Vérifier si data est une liste directement
            if (data is List) {
              _chantiers = data
                  .map((item) => Chantier.fromJson(item))
                  .toList();
            } 
            // Vérifier si data est un Map avec une clé 'data' qui contient une liste
            else if (data is Map && data.containsKey('data') && data['data'] is List) {
              _chantiers = (data['data'] as List)
                  .map((item) => Chantier.fromJson(item))
                  .toList();
            } else {
              _error = 'Format de données incorrect';
              print('Format de données incorrect: $data');
            }
            print('Chantiers récupérés avec succès: ${_chantiers.length} chantiers');
          } else {
            _error = 'Données nulles reçues';
            print('Données nulles reçues');
          }
        } catch (e) {
          _error = 'Erreur lors du traitement des données: ${e.toString()}';
          print('Erreur de traitement: $_error');
        }
      } else {
        _error = result['message'] ?? 'Erreur lors de la récupération des chantiers';
        print('Erreur API: $_error');
      }
    } catch (e) {
      _error = 'Erreur de connexion: $e';
      print('Exception lors de la récupération des chantiers: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Récupérer les employés d'un chantier spécifique
  Future<void> fetchEmployeesChantier(int chantierId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final result = await _apiService.get('chantiers/$chantierId/employees');

      if (result['success']) {
        final data = result['data'];
        try {
          if (data != null) {
            // Vérifier si data est une liste directement
            if (data is List) {
              _employeesChantier = data
                  .map((item) => EmployeeChantier.fromJson(item))
                  .toList();
            } 
            // Vérifier si data est un Map avec une clé 'data' qui contient une liste
            else if (data is Map && data.containsKey('data') && data['data'] is List) {
              _employeesChantier = (data['data'] as List)
                  .map((item) => EmployeeChantier.fromJson(item))
                  .toList();
            } else {
              _error = 'Format de données incorrect pour les employés';
              print('Format de données incorrect pour les employés: $data');
            }
          } else {
            _error = 'Données nulles reçues pour les employés';
            print('Données nulles reçues pour les employés');
          }
        } catch (e) {
          _error = 'Erreur lors du traitement des données des employés: ${e.toString()}';
          print('Erreur de traitement des employés: $_error');
        }
      } else {
        _error = result['message'] ?? 'Erreur lors de la récupération des employés du chantier';
      }
    } catch (e) {
      _error = 'Erreur de connexion: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Récupérer les pointages d'un chantier pour une date spécifique
  Future<void> fetchPointages(int chantierId, DateTime date) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final formattedDate = '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
      final result = await _apiService.get('chantiers/$chantierId/pointages?date=$formattedDate');

      if (result['success']) {
        final data = result['data'];
        try {
          if (data != null) {
            // Vérifier si data est une liste directement
            if (data is List) {
              _pointages = data
                  .map((item) => Pointage.fromJson(item))
                  .toList();
            } 
            // Vérifier si data est un Map avec une clé 'data' qui contient une liste
            else if (data is Map && data.containsKey('data') && data['data'] is List) {
              _pointages = (data['data'] as List)
                  .map((item) => Pointage.fromJson(item))
                  .toList();
            } else {
              _error = 'Format de données incorrect pour les pointages';
              print('Format de données incorrect pour les pointages: $data');
            }
          } else {
            _error = 'Données nulles reçues pour les pointages';
            print('Données nulles reçues pour les pointages');
          }
        } catch (e) {
          _error = 'Erreur lors du traitement des données des pointages: ${e.toString()}';
          print('Erreur de traitement des pointages: $_error');
        }
      } else {
        _error = result['message'] ?? 'Erreur lors de la récupération des pointages';
      }
    } catch (e) {
      _error = 'Erreur de connexion: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Récupérer les pointages d'un employé pour une date spécifique
  Future<List<Pointage>> fetchPointagesForEmployee({required int employeeId, required String date}) async {
    try {
      final result = await _apiService.get('pointages?user_id=$employeeId&date=$date');

      if (result['success']) {
        final data = result['data'];
        if (data != null) {
          // Vérifier si data est une liste directement
          if (data is List) {
            return data.map((item) => Pointage.fromJson(item)).toList();
          } 
          // Vérifier si data est un Map avec une clé 'data' qui contient une liste
          else if (data is Map && data.containsKey('data') && data['data'] is List) {
            return (data['data'] as List).map((item) => Pointage.fromJson(item)).toList();
          }
        }
      }
      return [];
    } catch (e) {
      print('Erreur lors de la récupération des pointages pour l\'employé: $e');
      return [];
    }
  }

  // Enregistrer un pointage
  Future<bool> savePointage(Pointage pointage) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final result = await _apiService.post('pointages', pointage.toJson());

      if (result['success']) {
        // Mettre à jour la liste des pointages
        await fetchPointages(pointage.chantierId, pointage.date);
        return true;
      } else {
        _error = result['message'] ?? 'Erreur lors de l\'enregistrement du pointage';
        return false;
      }
    } catch (e) {
      _error = 'Erreur de connexion: $e';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Mettre à jour un pointage existant
  Future<bool> updatePointage(Pointage pointage) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final result = await _apiService.put('pointages/${pointage.id}', pointage.toJson());

      if (result['success']) {
        // Mettre à jour la liste des pointages
        await fetchPointages(pointage.chantierId, pointage.date);
        return true;
      } else {
        _error = result['message'] ?? 'Erreur lors de la mise à jour du pointage';
        return false;
      }
    } catch (e) {
      _error = 'Erreur de connexion: $e';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Affecter un employé à un chantier
  Future<bool> assignEmployeeToChantier({
    required int chantierId,
    required int userId,
    required String dateAffectation,
    String? dateFinAffectation,
    required String role,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    print('Début de l\'affectation - chantierId: $chantierId, userId: $userId, dateAffectation: $dateAffectation, role: $role');

    try {
      final Map<String, dynamic> data = {
        'user_id': userId,
        'date_affectation': dateAffectation,
        'role': role,
      };

      if (dateFinAffectation != null) {
        data['date_fin_affectation'] = dateFinAffectation;
        print('Date de fin d\'affectation définie: $dateFinAffectation');
      }

      print('Envoi des données: ${jsonEncode(data)}');
      final result = await _apiService.post('chantiers/$chantierId/employees', data);
      print('Réponse reçue: ${jsonEncode(result)}');

      if (result['success']) {
        print('Affectation réussie!');
        // Mettre à jour la liste des employés du chantier
        await fetchEmployeesChantier(chantierId);
        return true;
      } else {
        _error = result['message'] ?? 'Erreur lors de l\'affectation de l\'employé au chantier';
        print('Échec de l\'affectation: $_error');
        print('Code de statut: ${result['status_code']}');
        return false;
      }
    } catch (e) {
      _error = 'Erreur de connexion: $e';
      print('Exception lors de l\'affectation: $e');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
      print('Fin de la tentative d\'affectation');
    }
  }

  // Supprimer un employé d'un chantier
  Future<bool> removeEmployeeFromChantier(int chantierId, int employeeId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final result = await _apiService.delete('chantiers/$chantierId/employees/$employeeId');

      if (result['success']) {
        // Mettre à jour la liste des employés du chantier
        await fetchEmployeesChantier(chantierId);
        return true;
      } else {
        _error = result['message'] ?? 'Erreur lors de la suppression de l\'employé du chantier';
        return false;
      }
    } catch (e) {
      _error = 'Erreur de connexion: $e';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
  
  // Ajouter un nouveau chantier
  Future<bool> addChantier({
    required String nom,
    required String description,
    required String location,
    required DateTime dateDebut,
    DateTime? dateFin,
    required String status,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final Map<String, dynamic> data = {
        'nom': nom,
        'description': description,
        'location': location,
        'date_debut': '${dateDebut.year}-${dateDebut.month.toString().padLeft(2, '0')}-${dateDebut.day.toString().padLeft(2, '0')}',
        'status': status,
      };

      if (dateFin != null) {
        data['date_fin'] = '${dateFin.year}-${dateFin.month.toString().padLeft(2, '0')}-${dateFin.day.toString().padLeft(2, '0')}';
      }

      final result = await _apiService.post('chantiers', data);

      if (result['success']) {
        // Mettre à jour la liste des chantiers
        await fetchChantiers();
        return true;
      } else {
        _error = result['message'] ?? 'Erreur lors de la création du chantier';
        return false;
      }
    } catch (e) {
      _error = 'Erreur de connexion: $e';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}