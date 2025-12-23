import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

void main() {
  runApp(const TestApiApp());
}

class TestApiApp extends StatelessWidget {
  const TestApiApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Test API',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
      ),
      home: const TestApiScreen(),
    );
  }
}

class TestApiScreen extends StatefulWidget {
  const TestApiScreen({Key? key}) : super(key: key);

  @override
  State<TestApiScreen> createState() => _TestApiScreenState();
}

class _TestApiScreenState extends State<TestApiScreen> {
  final TextEditingController _urlController = TextEditingController();
  String _result = '';
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    // Utiliser l'URL pour l'émulateur Android
    _urlController.text = 'http://10.0.2.2:8000/api/test-connection';
  }

  @override
  void dispose() {
    _urlController.dispose();
    super.dispose();
  }

  Future<void> _testApi() async {
    final url = _urlController.text.trim();
    if (url.isEmpty) {
      setState(() {
        _result = 'Veuillez entrer une URL';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _result = 'Test en cours...';
    });

    try {
      print('Tentative de connexion à: $url');
      
      final response = await http.get(
        Uri.parse(url),
        headers: {'Accept': 'application/json'},
      ).timeout(const Duration(seconds: 30));
      
      print('Statut de la réponse: ${response.statusCode}');
      print('En-têtes de la réponse: ${response.headers}');
      print('Corps de la réponse: ${response.body}');
      
      setState(() {
        _result = 'Statut: ${response.statusCode}\n';
        
        if (response.body.isNotEmpty) {
          try {
            final jsonResponse = jsonDecode(response.body);
            _result += 'Corps JSON: ${jsonEncode(jsonResponse)}';
          } catch (e) {
            _result += 'Corps (non-JSON): ${response.body}';
          }
        } else {
          _result += 'Corps vide';
        }
      });
    } catch (e) {
      print('Erreur: $e');
      setState(() {
        _result = 'Erreur: ${e.toString()}';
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
        title: const Text('Test API'),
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
                labelText: 'URL',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _isLoading ? null : _testApi,
              child: const Text('Tester l\'API'),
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
                        child: Text(_result),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}