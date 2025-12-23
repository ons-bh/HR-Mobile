import 'package:flutter/material.dart';
import '../models/conge.dart';
import '../services/conge_service.dart';

class CongeProvider extends ChangeNotifier {
  final LeaveService _leaveService = LeaveService();
  List<Conge> _conges = [];
  bool _isLoading = false;
  String? _errorMessage;
  Map<String, dynamic>? _stats;

  // Getters
  List<Conge> get conges => _conges;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  Map<String, dynamic>? get stats => _stats;

  // Méthode pour récupérer la liste des congés
  Future<bool> fetchConges() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await _leaveService.fetchLeaves();
      _conges = result;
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

  // Méthode pour soumettre une demande de congé
  Future<bool> submitLeaveRequest(Conge conge) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await _leaveService.submitLeaveRequest(conge);

      // Rafraîchir la liste des congés après une soumission réussie
      await fetchConges();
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

  // Méthode pour obtenir les congés par statut
  List<Conge> getCongesByStatus(String status) {
    return _conges.where((conge) => conge.etat == status).toList();
  }

  // Méthode pour calculer le nombre total de jours de congé pris
  int getTotalLeaveDays() {
    return _conges.fold(0, (sum, conge) => sum + conge.nbJours);
  }

  // Méthode pour calculer le nombre de jours de congé par statut
  int getLeaveDaysByStatus(String status) {
    return _conges
        .where((conge) => conge.etat == status)
        .fold(0, (sum, conge) => sum + conge.nbJours);
  }

  // Méthode pour mettre à jour un congé
  Future<bool> updateLeave(int id, Map<String, dynamic> data) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await _leaveService.updateLeave(id, data);

      if (result) {
        // Rafraîchir la liste des congés après une mise à jour réussie
        await fetchConges();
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

  // Méthode pour supprimer un congé
  Future<bool> deleteLeave(int id) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await _leaveService.deleteLeave(id);

      if (result) {
        // Rafraîchir la liste des congés après une suppression réussie
        await fetchConges();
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

  // Méthode pour récupérer les statistiques des congés (admin uniquement)
  Future<bool> fetchLeaveStats() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await _leaveService.fetchLeaveStats();
      _stats = result;
      _isLoading = false;
      notifyListeners();
      return true;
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
