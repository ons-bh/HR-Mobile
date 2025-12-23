import 'package:flutter/material.dart';
import '../models/employee_hierarchy.dart';
import '../services/organigramme_service.dart';

class OrganigrammeProvider with ChangeNotifier {
  final OrganigrammeService _organigrammeService = OrganigrammeService();
  
  List<OrganigrammeItem> _organigramme = [];
  bool _isLoading = false;
  String? _error;
  int? _selectedSuperiorId;
  
  // Getters
  List<OrganigrammeItem> get organigramme => _organigramme;
  bool get isLoading => _isLoading;
  String? get error => _error;
  int? get selectedSuperiorId => _selectedSuperiorId;
  
  // Méthodes
  Future<void> fetchOrganigramme({int? superiorId}) async {
    _isLoading = true;
    _error = null;
    _selectedSuperiorId = superiorId;
    notifyListeners();
    
    try {
      print('Fetching organigramme with superiorId: $superiorId');
      _organigramme = await _organigrammeService.getOrganigramme(superiorId: superiorId);
      print('Organigramme fetched successfully. Items count: ${_organigramme.length}');
      
      // Vérifier si l'organigramme est vide
      if (_organigramme.isEmpty) {
        print('Warning: Organigramme is empty');
      } else {
        // Afficher les premiers éléments pour le débogage
        for (var i = 0; i < _organigramme.length && i < 3; i++) {
          print('Item $i: ${_organigramme[i].nom}, Employés: ${_organigramme[i].employes.length}');
        }
      }
      
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      print('Error fetching organigramme: $e');
      _isLoading = false;
      _error = e.toString();
      notifyListeners();
    }
  }
  
  Future<bool> addEmployeeToSuperior({
    required int superiorId,
    required int employeeId,
    String? role,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    
    try {
      await _organigrammeService.addEmployeeToSuperior(
        superiorId: superiorId,
        employeeId: employeeId,
        role: role,
      );
      
      // Rafraîchir l'organigramme après l'ajout
      await fetchOrganigramme(superiorId: _selectedSuperiorId);
      return true;
    } catch (e) {
      _isLoading = false;
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }
  
  Future<bool> removeHierarchyRelation(int hierarchyId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    
    try {
      final result = await _organigrammeService.removeHierarchyRelation(hierarchyId);
      
      // Rafraîchir l'organigramme après la suppression
      await fetchOrganigramme(superiorId: _selectedSuperiorId);
      return result;
    } catch (e) {
      _isLoading = false;
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }
  
  // Méthode pour filtrer l'organigramme par supérieur
  void filterBySuperior(int? superiorId) {
    fetchOrganigramme(superiorId: superiorId);
  }
  
  // Méthode pour réinitialiser les filtres
  void resetFilters() {
    fetchOrganigramme();
  }
}