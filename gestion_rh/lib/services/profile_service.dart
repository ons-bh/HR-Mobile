import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../models/user.dart';
import '../models/user_details.dart';
import 'api_service.dart';
import '../utils/constants.dart';

class ProfileService {
  final ApiService _apiService = ApiService();

  // Méthode pour récupérer le profil de l'utilisateur
  Future<Map<String, dynamic>> getProfile() async {
    try {
      final result = await _apiService.get('profile');

      if (result['success']) {
        final responseData = result['data'];
        final user = User.fromJson(responseData);
        
        return {
          'success': true,
          'user': user,
          'message': 'Profil récupéré avec succès',
        };
      } else {
        return {
          'success': false,
          'message': result['message'],
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Erreur lors de la récupération du profil: ${e.toString()}',
      };
    }
  }

  // Méthode pour mettre à jour le profil de l'utilisateur
  Future<Map<String, dynamic>> updateProfile(Map<String, dynamic> profileData) async {
    try {
      final result = await _apiService.post('profile', profileData);

      if (result['success']) {
        final responseData = result['data'];
        final user = User.fromJson(responseData['user']);
        
        return {
          'success': true,
          'user': user,
          'message': responseData['message'] ?? 'Profil mis à jour avec succès',
        };
      } else {
        return {
          'success': false,
          'message': result['message'],
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Erreur lors de la mise à jour du profil: ${e.toString()}',
      };
    }
  }

  // Méthode pour mettre à jour la photo de profil
  Future<Map<String, dynamic>> updateProfilePhoto(File photoFile) async {
    try {
      // Créer une requête multipart
      final request = http.MultipartRequest(
        'POST',
        Uri.parse('${ApiConstants.baseUrl}/profile/photo'),
      );

      // Ajouter le token d'authentification
      final token = await _apiService.getToken();
      request.headers.addAll({
        'Authorization': 'Bearer $token',
        'Accept': 'application/json',
      });

      // Ajouter le fichier photo
      request.files.add(await http.MultipartFile.fromPath(
        'photo',
        photoFile.path,
      ));

      // Envoyer la requête
      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      // Traiter la réponse
      final responseData = jsonDecode(response.body);
      final bool isSuccess = response.statusCode >= 200 && response.statusCode < 300;

      if (isSuccess) {
        return {
          'success': true,
          'photo_url': responseData['photo_url'],
          'message': responseData['message'] ?? 'Photo de profil mise à jour avec succès',
        };
      } else {
        return {
          'success': false,
          'message': responseData['message'] ?? 'Erreur lors de la mise à jour de la photo',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Erreur lors de la mise à jour de la photo: ${e.toString()}',
      };
    }
  }
}