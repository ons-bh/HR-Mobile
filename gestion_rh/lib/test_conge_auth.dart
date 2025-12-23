import 'package:flutter/material.dart';
import 'services/conge_service.dart';
import 'models/conge.dart';

void main() {
  runApp(const TestCongeAuth());
}

class TestCongeAuth extends StatelessWidget {
  const TestCongeAuth({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Test Authentification Congé',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      home: const TestCongeAuthPage(),
    );
  }
}

class TestCongeAuthPage extends StatefulWidget {
  const TestCongeAuthPage({Key? key}) : super(key: key);

  @override
  State<TestCongeAuthPage> createState() => _TestCongeAuthPageState();
}

class _TestCongeAuthPageState extends State<TestCongeAuthPage> {
  final LeaveService _leaveService = LeaveService();
  String _result = 'Aucun test effectué';
  bool _isLoading = false;

  Future<void> _testSubmitLeaveRequest() async {
    setState(() {
      _isLoading = true;
      _result = 'Test en cours...';
    });

    try {
      // Création d'un congé de test
      final conge = Conge(
        type: 'Congé test',
        dateDebut: DateTime.now(),
        dateFin: DateTime.now().add(const Duration(days: 5)),
        nbJours: 5,
      );

      // Envoi de la demande
      final result = await _leaveService.submitLeaveRequest(conge);

      setState(() {
        _result = 'Test réussi! Résultat: $result';
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _result = 'Erreur: ${e.toString()}';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Test Authentification Congé'),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ElevatedButton(
                onPressed: _isLoading ? null : _testSubmitLeaveRequest,
                child: _isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text('Tester la soumission de congé'),
              ),
              const SizedBox(height: 20),
              Text(
                'Résultat:',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(_result),
              ),
            ],
          ),
        ),
      ),
    );
  }
}