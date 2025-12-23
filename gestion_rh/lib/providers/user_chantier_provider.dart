import 'package:flutter/material.dart';
import '../models/user.dart';
import '../services/user_service.dart';

class UserChantierProvider with ChangeNotifier {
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
    try {
      _isLoading = true;
      notifyListeners();
      
      final users = await _userService.getUsers();
      if (users.isEmpty) {
        print('Aucun utilisateur retourné par le service');
      }
      _users = users.where((user) => user.status == 'active').toList();
      _error = null;
    } catch (e) {
      _error = e.toString();
      print('Erreur dans UserChantierProvider.fetchUsers: $_error');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
  
  // Méthode pour réinitialiser les erreurs
  void resetError() {
    _error = null;
    notifyListeners();
  }
}