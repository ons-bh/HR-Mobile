import 'dart:io';
import 'package:flutter/material.dart';
import '../models/user.dart';
import '../models/user_details.dart';
import '../services/profile_service.dart';

class ProfileProvider extends ChangeNotifier {
  final ProfileService _profileService = ProfileService();
  User? _user;
  bool _isLoading = false;
  String? _errorMessage;

  // Getters
  User? get user => _user;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  UserDetails? get userDetails => _user?.details;

  // Méthode pour initialiser le profil avec un utilisateur existant
  void initWithUser(User user) {
    _user = user;
    notifyListeners();
  }

  // Méthode pour récupérer le profil de l'utilisateur
  Future<bool> fetchProfile() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await _profileService.getProfile();

      if (result['success']) {
        _user = result['user'];
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _errorMessage = result['message'];
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = 'Une erreur est survenue: ${e.toString()}';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Méthode pour mettre à jour le profil de l'utilisateur
  Future<bool> updateProfile(Map<String, dynamic> profileData) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await _profileService.updateProfile(profileData);

      if (result['success']) {
        _user = result['user'];
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _errorMessage = result['message'];
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = 'Une erreur est survenue: ${e.toString()}';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Méthode pour mettre à jour la photo de profil
  Future<bool> updateProfilePhoto(File photoFile) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await _profileService.updateProfilePhoto(photoFile);

      if (result['success']) {
        // Mettre à jour l'URL de la photo de profil
        if (_user != null) {
          _user = User(
            id: _user!.id,
            name: _user!.name,
            email: _user!.email,
            token: _user!.token,
            profilePhotoUrl: result['photo_url'],
            details: _user!.details,
          );
        }
        
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _errorMessage = result['message'];
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = 'Une erreur est survenue: ${e.toString()}';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Méthode pour effacer les erreurs
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}