# Gestion RH - Application Mobile

## Description

Cette application mobile Flutter est conçue pour fonctionner avec un backend Laravel. Elle permet aux utilisateurs de se connecter, de s'inscrire et d'accéder aux fonctionnalités de gestion des ressources humaines.

## Configuration

### Prérequis

- Flutter SDK (version 3.1.0 ou supérieure)
- Dart SDK (version 3.1.0 ou supérieure)
- Backend Laravel fonctionnel

### Installation

1. Clonez ce dépôt
2. Exécutez `flutter pub get` pour installer les dépendances
3. Configurez l'URL de l'API dans le fichier `lib/utils/constants.dart`

```dart
static const String baseUrl = 'http://10.0.2.2:8000/api'; // Pour l'émulateur Android
// ou
static const String baseUrl = 'http://192.168.1.X:8000/api'; // Pour un appareil physique (remplacez X par votre adresse IP locale)
```

4. Lancez l'application avec `flutter run`

## Architecture

L'application est structurée selon le modèle Provider pour la gestion d'état :

- **Models** : Définition des objets de données
- **Services** : Communication avec l'API
- **Providers** : Gestion de l'état de l'application
- **Screens** : Pages de l'application
- **Components** : Widgets réutilisables

## Fonctionnalités

### Authentification

- Connexion avec email et mot de passe
- Inscription avec nom, email et mot de passe
- Stockage sécurisé du token d'authentification
- Déconnexion

### Communication avec l'API Laravel

L'application utilise les endpoints suivants du backend Laravel :

- `POST /api/login` : Authentification
- `POST /api/register` : Inscription
- `GET /api/user` : Récupération des informations de l'utilisateur connecté

## Intégration avec Laravel

Le backend Laravel doit fournir les API suivantes :

1. **Authentification** : Endpoint pour la connexion et l'inscription qui retourne un token d'authentification
2. **Sanctum** : Utilisation de Laravel Sanctum pour l'authentification par token

## Développement futur

- Ajout de fonctionnalités de gestion des employés
- Gestion des congés
- Gestion des salaires
- Tableau de bord avec statistiques

## Ressources Flutter

- [Lab: Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Cookbook: Useful Flutter samples](https://docs.flutter.dev/cookbook)
- [Flutter documentation](https://docs.flutter.dev/)
