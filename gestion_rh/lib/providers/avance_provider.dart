import 'package:flutter/material.dart';
import '../models/avance.dart';
import '../services/avance_service.dart';

class AvanceProvider extends ChangeNotifier {
  final AvanceService _avanceService = AvanceService();
  List<Avance> _avances = [];
  bool _isLoading = false;
  String? _errorMessage;
  Map<String, dynamic>? _stats;

  // Getters
  List<Avance> get avances => _avances;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  Map<String, dynamic>? get stats => _stats;

  // Méthode pour récupérer la liste des avances
  Future<bool> fetchAvances() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await _avanceService.fetchAvances();
      _avances = result;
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

  // Méthode pour soumettre une demande d'avance
  Future<bool> submitAvanceRequest(Avance avance) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await _avanceService.submitAvanceRequest(avance);
      
      // Rafraîchir la liste des avances après une soumission réussie
      await fetchAvances();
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

  // Méthode pour obtenir les avances par statut
  List<Avance> getAvancesByStatus(String status) {
    return _avances.where((avance) => avance.etat == status).toList();
  }

  // Méthode pour calculer le montant total des avances
  double getTotalAvanceAmount() {
    return _avances.fold(0.0, (sum, avance) => sum + avance.montant);
  }

  // Méthode pour calculer le montant des avances par statut
  double getAvanceAmountByStatus(String status) {
    return _avances
        .where((avance) => avance.etat == status)
        .fold(0.0, (sum, avance) => sum + avance.montant);
  }
  
  // Méthode pour mettre à jour une avance
  Future<bool> updateAvance(int id, Map<String, dynamic> data) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    
    try {
      final result = await _avanceService.updateAvance(id, data);
      
      if (result) {
        // Rafraîchir la liste des avances après une mise à jour réussie
        await fetchAvances();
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

  // Méthode pour calculer les statistiques des avances
  void calculateStats() {
    final totalAvances = _avances.length;
    final pendingAvances = getAvancesByStatus('en attente').length;
    final approvedAvances = getAvancesByStatus('approuvé').length;
    final rejectedAvances = getAvancesByStatus('rejeté').length;
    
    final totalAmount = getTotalAvanceAmount();
    final pendingAmount = getAvanceAmountByStatus('en attente');
    final approvedAmount = getAvanceAmountByStatus('approuvé');
    final rejectedAmount = getAvanceAmountByStatus('rejeté');
    
    _stats = {
      'totalAvances': totalAvances,
      'pendingAvances': pendingAvances,
      'approvedAvances': approvedAvances,
      'rejectedAvances': rejectedAvances,
      'totalAmount': totalAmount,
      'pendingAmount': pendingAmount,
      'approvedAmount': approvedAmount,
      'rejectedAmount': rejectedAmount,
    };
    
    notifyListeners();
  }

  // Méthode pour réinitialiser les erreurs
  void resetError() {
    _errorMessage = null;
    notifyListeners();
  }
}