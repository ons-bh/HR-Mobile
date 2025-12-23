import 'package:flutter/material.dart';
import 'package:gestion_rh/services/conge_service.dart';
import 'package:gestion_rh/models/conge.dart';

void main() {
  runApp(const TestServerConnectionApp());
}

class TestServerConnectionApp extends StatelessWidget {
  const TestServerConnectionApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Test Connexion Serveur',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
      ),
      home: const TestServerConnectionScreen(),
    );
  }
}

class TestServerConnectionScreen extends StatefulWidget {
  const TestServerConnectionScreen({Key? key}) : super(key: key);

  @override
  State<TestServerConnectionScreen> createState() => _TestServerConnectionScreenState();
}

class _TestServerConnectionScreenState extends State<TestServerConnectionScreen> {
  final LeaveService _leaveService = LeaveService();
  String _connectionStatus = 'Pas encore testé';
  String _requestStatus = 'Pas encore testé';
  bool _isLoading = false;

  Future<void> _testServerConnection() async {
    setState(() {
      _isLoading = true;
      _connectionStatus = 'Test en cours...';
    });

    try {
      final isConnected = await _leaveService.checkServerConnection();
      setState(() {
        _connectionStatus = isConnected 
            ? 'Connexion réussie! Le serveur est accessible.' 
            : 'Échec de connexion. Le serveur n\'est pas accessible.';
      });
    } catch (e) {
      setState(() {
        _connectionStatus = 'Erreur lors du test de connexion: ${e.toString()}';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _testSubmitRequest() async {
    setState(() {
      _isLoading = true;
      _requestStatus = 'Envoi de la demande test en cours...';
    });

    try {
      // Création d'un objet congé de test
      final conge = Conge(
        type: 'Congé annuel',
        dateDebut: DateTime.now().add(const Duration(days: 7)),
        dateFin: DateTime.now().add(const Duration(days: 14)),
        nbJours: 5,
      );

      // Envoi de la demande au serveur
      final result = await _leaveService.submitLeaveRequest(conge);
      setState(() {
        _requestStatus = result 
            ? 'Demande envoyée avec succès!' 
            : 'Échec de l\'envoi de la demande.';
      });
    } catch (e) {
      setState(() {
        _requestStatus = 'Erreur lors de l\'envoi: ${e.toString()}';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Test Connexion Serveur'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Test de connexion au serveur',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              'Ce test vérifie si l\'application peut se connecter au serveur backend.',
              style: TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 16),
            Card(
              elevation: 2,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Statut de connexion:',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Text(_connectionStatus),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _isLoading ? null : _testServerConnection,
                        child: _isLoading
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              )
                            : const Text('Tester la connexion'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'Test d\'envoi de demande',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              'Ce test envoie une demande de congé fictive au serveur.',
              style: TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 16),
            Card(
              elevation: 2,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Statut de la demande:',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Text(_requestStatus),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _isLoading ? null : _testSubmitRequest,
                        child: _isLoading
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              )
                            : const Text('Envoyer une demande test'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}