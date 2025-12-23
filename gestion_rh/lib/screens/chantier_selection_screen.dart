import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../providers/chantier_provider.dart';
import '../models/chantier.dart';
import '../models/user.dart';
import 'employee_list_screen.dart';

class ChantierSelectionScreen extends StatefulWidget {
  final User user;
  static const routeName = '/chantier-selection';

  const ChantierSelectionScreen({Key? key, required this.user}) : super(key: key);

  @override
  State<ChantierSelectionScreen> createState() => _ChantierSelectionScreenState();
}

class _ChantierSelectionScreenState extends State<ChantierSelectionScreen> {
  @override
  void initState() {
    super.initState();
    // Charger les chantiers au démarrage
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<ChantierProvider>(context, listen: false).fetchChantiers();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Sélectionner un chantier pour ${widget.user.name}'),
        backgroundColor: Theme.of(context).primaryColor,
        elevation: 0,
      ),
      body: Consumer<ChantierProvider>(
        builder: (context, chantierProvider, child) {
          if (chantierProvider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (chantierProvider.error != null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Erreur: ${chantierProvider.error}',
                    style: const TextStyle(color: Colors.red),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => chantierProvider.fetchChantiers(),
                    child: const Text('Réessayer'),
                  ),
                ],
              ),
            );
          }

          if (chantierProvider.chantiers.isEmpty) {
            return const Center(
              child: Text('Aucun chantier disponible'),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: chantierProvider.chantiers.length,
            itemBuilder: (context, index) {
              final chantier = chantierProvider.chantiers[index];
              return _buildChantierCard(context, chantier);
            },
          );
        },
      ),
    );
  }

  Widget _buildChantierCard(BuildContext context, Chantier chantier) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: () {
          // Naviguer vers l'écran d'affectation avec l'ID du chantier sélectionné
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => EmployeeListScreen(
                chantierId: chantier.id,
              ),
            ),
          );
        },
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                chantier.nom,
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              if (chantier.description != null && chantier.description!.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(
                    chantier.description!,
                    style: TextStyle(color: Colors.grey[600]),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              Row(
                children: [
                  FaIcon(FontAwesomeIcons.locationDot, size: 14, color: Colors.grey[600]),
                  const SizedBox(width: 8),
                  Text(
                    chantier.location ?? 'Emplacement non spécifié',
                    style: TextStyle(color: Colors.grey[600]),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  ElevatedButton.icon(
                    onPressed: () {
                      // Naviguer vers l'écran d'affectation avec l'ID du chantier sélectionné
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => EmployeeListScreen(
                            chantierId: chantier.id,
                          ),
                        ),
                      ).then((_) {
                        // Retourner à l'écran de gestion des utilisateurs après l'affectation
                        Navigator.pop(context);
                      });
                    },
                    icon: const Icon(Icons.assignment_ind),
                    label: const Text('Affecter'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Theme.of(context).primaryColor,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}