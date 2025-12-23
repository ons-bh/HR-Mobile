import 'package:flutter/material.dart';
import '../models/user.dart';
import '../services/user_service.dart';

class UserManagementProvider with ChangeNotifier {
  final UserService _userService = UserService();
  
  List<User> _users = [];
  bool _isLoading = false;
  String? _error;
  
  // Getters
  List<User> get users => _users;
  bool get isLoading => _isLoading;
  String? get error => _error;
  
  // Méthode pour récupérer tous les utilisateurs
  Future<void> fetchUsers() async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    
    try {
      _users = await _userService.getUsers();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }
  
  // Méthode pour récupérer un utilisateur par son ID
  Future<User?> fetchUserById(int id) async {
    try {
      return await _userService.getUserById(id);
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return null;
    }
  }
  
  // Méthode pour créer un nouvel utilisateur
  Future<bool> createUser(Map<String, dynamic> userData) async {
    _isLoading = true;
    notifyListeners();
    
    try {
      final newUser = await _userService.createUser(userData);
      _users.add(newUser);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }
  
  // Méthode pour mettre à jour un utilisateur
  Future<bool> updateUser(int id, Map<String, dynamic> userData) async {
    _isLoading = true;
    notifyListeners();
    
    try {
      final updatedUser = await _userService.updateUser(id, userData);
      final index = _users.indexWhere((user) => user.id == id);
      if (index != -1) {
        _users[index] = updatedUser;
      }
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }
  
  // Méthode pour supprimer un utilisateur
  Future<bool> deleteUser(int id) async {
    _isLoading = true;
    notifyListeners();
    
    try {
      final success = await _userService.deleteUser(id);
      if (success) {
        _users.removeWhere((user) => user.id == id);
      }
      _isLoading = false;
      notifyListeners();
      return success;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }
  
  // Méthode pour changer le statut d'un utilisateur
  Future<bool> toggleUserStatus(int id) async {
    try {
      final success = await _userService.toggleUserStatus(id);
      if (success) {
        // Mettre à jour la liste des utilisateurs
        await fetchUsers();
      }
      return success;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }
  
  // Méthode pour réinitialiser les erreurs
  void resetError() {
    _error = null;
    notifyListeners();
  }
}