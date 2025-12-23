import 'dart:convert';
import '../models/user.dart';
import 'api_service.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:flutter_facebook_auth/flutter_facebook_auth.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';
import 'package:flutter/foundation.dart';

class AuthService {
  final ApiService _apiService = ApiService();

  // Méthode pour se connecter
  Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      final result = await _apiService.post('login', {
        'email': email,
        'password': password,
      });

      if (result['success'] == true) {
        // Correction: comparaison explicite
        // Connexion réussie
        final responseData = result['data'];
        final user = User.fromJson(responseData['user']);
        final token = responseData['token'];

        // Sauvegarder le token
        await _apiService.saveToken(token);

        return {
          'success': true,
          'user': user,
          'token': token,
          'message': 'Connexion réussie',
        };
      } else {
        // Erreur de connexion
        return {
          'success': false,
          'message': result['message'] ?? 'Erreur de connexion inconnue',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Erreur de connexion: ${e.toString()}',
      };
    }
  }

  // Méthode pour s'inscrire
  Future<Map<String, dynamic>> register(
      String name, String email, String password) async {
    try {
      final result = await _apiService.post('register', {
        'name': name,
        'email': email,
        'password': password,
      });

      if (result['success'] == true) {
        // Correction: comparaison explicite
        // Inscription réussie
        final responseData = result['data'];
        final user = User.fromJson(responseData['user']);
        final token = responseData['token'];

        // Sauvegarder le token
        await _apiService.saveToken(token);

        return {
          'success': true,
          'user': user,
          'token': token,
          'message': 'Inscription réussie',
        };
      } else {
        // Erreur d'inscription
        return {
          'success': false,
          'message': result['message'] ?? 'Erreur d\'inscription inconnue',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Erreur d\'inscription: ${e.toString()}',
      };
    }
  }

  // Méthode pour changer le mot de passe
  Future<Map<String, dynamic>> changePassword(
      String currentPassword, String newPassword) async {
    try {
      final result = await _apiService.post('password/change', {
        'current_password': currentPassword,
        'password': newPassword,
        'password_confirmation': newPassword,
      });

      if (result['success'] == true) {
        // Correction: comparaison explicite
        return {
          'success': true,
          'message':
              result['data']?['message'] ?? 'Mot de passe modifié avec succès',
        };
      } else {
        return {
          'success': false,
          'message':
              result['message'] ?? 'Erreur lors du changement de mot de passe',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Erreur lors du changement de mot de passe: ${e.toString()}',
      };
    }
  }

  // Méthode pour se déconnecter
  Future<void> logout() async {
    try {
      // Appeler l'API pour se déconnecter côté serveur
      await _apiService.post('logout', {});
    } catch (e) {
      // En cas d'erreur, on continue quand même la déconnexion locale
      debugPrint('Erreur lors de la déconnexion: ${e.toString()}');
    } finally {
      // Supprimer le token local dans tous les cas
      await _apiService.deleteToken();
    }
  }

  // Méthode pour récupérer l'utilisateur actuel
  Future<User?> getCurrentUser() async {
    try {
      final result = await _apiService.get('user');
      
      if (result['success'] == true) {
        final userData = result['data'];
        return User.fromJson(userData);
      } else {
        throw Exception(result['message'] ?? 'Erreur lors de la récupération de l\'utilisateur');
      }
    } catch (e) {
      debugPrint('Erreur lors de la récupération de l\'utilisateur: ${e.toString()}');
      return null;
    }
  }

  // Méthode pour mettre à jour les informations de l'utilisateur
  Future<User> updateUserInfo(Map<String, dynamic> userData) async {
    try {
      final result = await _apiService.put('user/profile', userData);
      
      if (result['success'] == true) {
        final updatedUserData = result['data'];
        return User.fromJson(updatedUserData);
      } else {
        throw Exception(result['message'] ?? 'Erreur lors de la mise à jour du profil');
      }
    } catch (e) {
      debugPrint('Erreur lors de la mise à jour du profil: ${e.toString()}');
      rethrow;
    }
  }

  // Méthode pour se connecter avec Google
  Future<Map<String, dynamic>> signInWithGoogle() async {
    try {
      final GoogleSignIn googleSignIn = GoogleSignIn();

      // Se déconnecter d'abord pour éviter les conflits
      await googleSignIn.signOut();

      final GoogleSignInAccount? googleUser = await googleSignIn.signIn();

      if (googleUser == null) {
        return {
          'success': false,
          'message': 'Connexion Google annulée',
        };
      }

      final GoogleSignInAuthentication googleAuth =
          await googleUser.authentication;

      // Vérifier que le token existe
      if (googleAuth.idToken == null) {
        return {
          'success': false,
          'message': 'Token Google invalide',
        };
      }

      // Envoyer le token à l'API pour authentification
      final result = await _apiService.post('auth/google', {
        'id_token': googleAuth.idToken,
      });

      if (result['success'] == true) {
        // Correction: comparaison explicite
        final responseData = result['data'];
        final user = User.fromJson(responseData['user']);
        final token = responseData['token'];

        // Sauvegarder le token
        await _apiService.saveToken(token);

        return {
          'success': true,
          'user': user,
          'token': token,
          'message': 'Connexion Google réussie',
        };
      } else {
        return {
          'success': false,
          'message': result['message'] ?? 'Erreur de connexion Google',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Erreur de connexion Google: ${e.toString()}',
      };
    }
  }

  // Méthode pour se connecter avec Facebook
  Future<Map<String, dynamic>> signInWithFacebook() async {
    try {
      final LoginResult result = await FacebookAuth.instance.login();

      if (result.status == LoginStatus.success) {
        final AccessToken? accessToken = result.accessToken;

        if (accessToken == null) {
          return {
            'success': false,
            'message': 'Token Facebook invalide',
          };
        }

        // Envoyer le token à l'API pour authentification
        final apiResult = await _apiService.post('auth/facebook', {
          'access_token': accessToken.token,
        });

        if (apiResult['success'] == true) {
          // Correction: comparaison explicite
          final responseData = apiResult['data'];
          final user = User.fromJson(responseData['user']);
          final token = responseData['token'];

          // Sauvegarder le token
          await _apiService.saveToken(token);

          return {
            'success': true,
            'user': user,
            'token': token,
            'message': 'Connexion Facebook réussie',
          };
        } else {
          return {
            'success': false,
            'message': apiResult['message'] ?? 'Erreur de connexion Facebook',
          };
        }
      } else if (result.status == LoginStatus.cancelled) {
        return {
          'success': false,
          'message': 'Connexion Facebook annulée',
        };
      } else {
        return {
          'success': false,
          'message':
              'Erreur de connexion Facebook: ${result.message ?? 'Erreur inconnue'}',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Erreur de connexion Facebook: ${e.toString()}',
      };
    }
  }

  // Méthode pour se connecter avec Apple
  Future<Map<String, dynamic>> signInWithApple() async {
    try {
      final credential = await SignInWithApple.getAppleIDCredential(
        scopes: [
          AppleIDAuthorizationScopes.email,
          AppleIDAuthorizationScopes.fullName,
        ],
      );

      // Vérifier que les tokens existent
      if (credential.identityToken == null ||
          credential.authorizationCode == null) {
        return {
          'success': false,
          'message': 'Tokens Apple invalides',
        };
      }

      // Envoyer le token à l'API pour authentification
      final result = await _apiService.post('auth/apple', {
        'id_token': credential.identityToken,
        'authorization_code': credential.authorizationCode,
      });

      if (result['success'] == true) {
        // Correction: comparaison explicite
        final responseData = result['data'];
        final user = User.fromJson(responseData['user']);
        final token = responseData['token'];

        // Sauvegarder le token
        await _apiService.saveToken(token);

        return {
          'success': true,
          'user': user,
          'token': token,
          'message': 'Connexion Apple réussie',
        };
      } else {
        return {
          'success': false,
          'message': result['message'] ?? 'Erreur de connexion Apple',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Erreur de connexion Apple: ${e.toString()}',
      };
    }
  }

  // Méthode pour vérifier si l'utilisateur est connecté
  Future<bool> isLoggedIn() async {
    final token = await _apiService.getToken();
    return token != null && token.isNotEmpty;
  }
}
