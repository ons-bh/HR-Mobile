import 'package:flutter/material.dart';
import '../models/mission.dart';
import '../services/mission_service.dart';

class MissionProvider extends ChangeNotifier {
  final MissionService _missionService = MissionService();
  List<Mission> _missions = [];
  bool _isLoading = false;
  String? _errorMessage;
  Map<String, dynamic>? _stats;

  // Getters
  List<Mission> get missions => _missions;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  Map<String, dynamic>? get stats => _stats;

  // Méthode pour récupérer la liste des missions
  Future<bool> fetchMissions() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await _missionService.fetchMissions();
      _missions = result;
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Une erreur est survenue: ${e.toString()}';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Méthode pour soumettre un ordre de mission
  Future<bool> submitMission(Mission mission) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await _missionService.submitMission(mission);
      
      // Rafraîchir la liste des missions après une soumission réussie
      await fetchMissions();
      return true;
    } catch (e) {
      String errorMsg = e.toString();
      // Supprimer le préfixe "Exception: " si présent
      if (errorMsg.startsWith('Exception: ')) {
        errorMsg = errorMsg.substring('Exception: '.length);
      }
      
      _errorMessage = errorMsg;
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Méthode pour obtenir les missions par statut
  List<Mission> getMissionsByStatus(String status) {
    return _missions.where((mission) => mission.etat == status).toList();
  }

  // Méthode pour mettre à jour une mission
  Future<bool> updateMission(int id, Map<String, dynamic> data) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    
    try {
      final result = await _missionService.updateMission(id, data);
      
      if (result) {
        // Rafraîchir la liste des missions après une mise à jour réussie
        await fetchMissions();
        return true;
      }
      return false;
    } catch (e) {
      String errorMsg = e.toString();
      if (errorMsg.startsWith('Exception: ')) {
        errorMsg = errorMsg.substring('Exception: '.length);
      }
      
      _errorMessage = errorMsg;
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Méthode pour calculer les statistiques des missions
  void calculateStats() {
    final totalMissions = _missions.length;
    final pendingMissions = getMissionsByStatus('en attente').length;
    final approvedMissions = getMissionsByStatus('approuvé').length;
    final rejectedMissions = getMissionsByStatus('rejeté').length;
    final completedMissions = getMissionsByStatus('terminé').length;
    
    _stats = {
      'totalMissions': totalMissions,
      'pendingMissions': pendingMissions,
      'approvedMissions': approvedMissions,
      'rejectedMissions': rejectedMissions,
      'completedMissions': completedMissions,
    };
    
    notifyListeners();
  }

  // Méthode pour réinitialiser les erreurs
  void resetError() {
    _errorMessage = null;
    notifyListeners();
  }

  // Méthode pour annuler une mission
  Future<bool> cancelMission(int id) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    
    try {
      final result = await _missionService.cancelMission(id);
      
      if (result) {
        // Rafraîchir la liste des missions après une annulation réussie
        await fetchMissions();
        return true;
      }
      return false;
    } catch (e) {
      String errorMsg = e.toString();
      if (errorMsg.startsWith('Exception: ')) {
        errorMsg = errorMsg.substring('Exception: '.length);
      }
      
      _errorMessage = errorMsg;
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }
}