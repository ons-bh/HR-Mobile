import 'dart:io';
import 'package:flutter/foundation.dart';

class ApiConstants {
  // URL de base de l'API Laravel
  static String get baseUrl {
    if (kIsWeb) {
      return 'http://127.0.0.1:8000/api';
    } else if (Platform.isAndroid) {
      // Pour l'émulateur Android, utiliser 10.0.2.2 au lieu de localhost
      return 'http://10.0.2.2:8000/api';
    } else {
      // Pour iOS ou autres plateformes
      return 'http://127.0.0.1:8000/api';
    }
  }

  // Timeout pour les requêtes HTTP (en secondes)le
  static const int requestTimeout = 30;

  // Clés de stockage
  static const String tokenKey = 'auth_token';
  static const String userKey = 'user_data';
}
