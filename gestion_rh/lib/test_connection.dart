import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'utils/constants.dart';

void main() {
  runApp(const TestConnectionApp());
}

class TestConnectionApp extends StatelessWidget {
  const TestConnectionApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Test Connexion API',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
      ),
      home: const TestConnectionScreen(),
    );
  }
}

class TestConnectionScreen extends StatefulWidget {
  const TestConnectionScreen({Key? key}) : super(key: key);

  @override
  State<TestConnectionScreen> createState() => _TestConnectionScreenState();
}

class _TestConnectionScreenState extends State<TestConnectionScreen> {
  String _connectionStatus = 'Pas encore testé';
  bool _isLoading = false;
  final TextEditingController _urlController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _urlController.text = ApiConstants.baseUrl;
  }

  @override
  void dispose() {
    _urlController.dispose();
    super.dispose();
  }

  Future<void> _testConnection() async {
    final url = _urlController.text.trim();
    if (url.isEmpty) {
      setState(() {
        _connectionStatus = 'Veuillez entrer une URL';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _connectionStatus = 'Test en cours...';
    });

    try {
      // Afficher l'URL complète pour le débogage
      print('Tentative de connexion à: $url');
      
      final response = await http.get(
        Uri.parse(url),
        headers: {'Accept': 'application/json'},
      ).timeout(Duration(seconds: ApiConstants.requestTimeout));
      
      // Afficher les détails de la réponse pour le débogage
      print('Statut de la réponse: ${response.statusCode}');
      print('En-têtes de la réponse: ${response.headers}');
      print('Corps de la réponse: ${response.body}');
      
      setState(() {
        _connectionStatus = 'Connexion réussie!\n'
            'Statut: ${response.statusCode}\n'
            'Corps: ${response.body.length > 100 ? '${response.body.substring(0, 100)}...' : response.body}';
      });
    } catch (e) {
      print('Erreur de connexion: $e');
      setState(() {
        _connectionStatus = 'Erreur de connexion: ${e.toString()}';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _testHealthCheck() async {
    final baseUrl = _urlController.text.trim();
    if (baseUrl.isEmpty) {
      setState(() {
        _connectionStatus = 'Veuillez entrer une URL de base';
      });
      return;
    }

    final url = '$baseUrl/health-check';
    setState(() {
      _isLoading = true;
      _connectionStatus = 'Test du health-check en cours...';
    });

    try {
      // Afficher l'URL complète pour le débogage
      print('Tentative de connexion à: $url');
      
      final response = await http.get(
        Uri.parse(url),
        headers: {'Accept': 'application/json'},
      ).timeout(Duration(seconds: ApiConstants.requestTimeout));
      
      // Afficher les détails de la réponse pour le débogage
      print('Statut de la réponse: ${response.statusCode}');
      print('En-têtes de la réponse: ${response.headers}');
      print('Corps de la réponse: ${response.body}');
      
      setState(() {
        _connectionStatus = 'Health-check réussi!\n'
            'Statut: ${response.statusCode}\n'
            'Corps: ${response.body}';
      });
    } catch (e) {
      print('Erreur lors du health-check: $e');
      setState(() {
        _connectionStatus = 'Erreur lors du health-check: ${e.toString()}';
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
        title: const Text('Test Connexion API'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _urlController,
              decoration: const InputDecoration(
                labelText: 'URL de l\'API',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _testConnection,
                    child: const Text('Tester la connexion'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _testHealthCheck,
                    child: const Text('Tester health-check'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            const Text(
              'Résultat:',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: _isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : SingleChildScrollView(
                        child: Text(_connectionStatus),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}