import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:intl/intl.dart';
import '../providers/chantier_provider.dart';
import '../models/chantier.dart';
import 'chantier_detail_screen.dart';

class ChantierListScreen extends StatefulWidget {
  const ChantierListScreen({Key? key}) : super(key: key);

  @override
  State<ChantierListScreen> createState() => _ChantierListScreenState();
}

class _ChantierListScreenState extends State<ChantierListScreen> {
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
        title: const Text('Liste des Chantiers'),
        backgroundColor: Theme.of(context).primaryColor,
        elevation: 0,
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          _showAddChantierDialog(context);
        },
        backgroundColor: Theme.of(context).primaryColor,
        child: const Icon(Icons.add),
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

  // Afficher la boîte de dialogue pour ajouter un nouveau chantier
  void _showAddChantierDialog(BuildContext context) {
    final TextEditingController nomController = TextEditingController();
    final TextEditingController descriptionController = TextEditingController();
    final TextEditingController locationController = TextEditingController();
    DateTime dateDebut = DateTime.now();
    DateTime? dateFin;
    String status = 'planifié';
    
    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (builderContext, setDialogState) => AlertDialog(
          title: const Text('Ajouter un nouveau chantier'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: nomController,
                  decoration: const InputDecoration(
                    labelText: 'Nom du chantier*',
                    hintText: 'Entrez le nom du chantier',
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: descriptionController,
                  decoration: const InputDecoration(
                    labelText: 'Description*',
                    hintText: 'Entrez une description',
                  ),
                  maxLines: 3,
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: locationController,
                  decoration: const InputDecoration(
                    labelText: 'Emplacement*',
                    hintText: 'Entrez l\'emplacement',
                  ),
                ),
                const SizedBox(height: 16),
                const Text('Date de début:'),
                const SizedBox(height: 8),
                InkWell(
                  onTap: () async {
                    final DateTime? picked = await showDatePicker(
                      context: builderContext,
                      initialDate: dateDebut,
                      firstDate: DateTime(2020),
                      lastDate: DateTime(2030),
                    );
                    if (picked != null && picked != dateDebut) {
                      setDialogState(() {
                        dateDebut = picked;
                      });
                    }
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          DateFormat('dd/MM/yyyy').format(dateDebut),
                          style: const TextStyle(fontSize: 16),
                        ),
                        const Icon(Icons.calendar_today),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Checkbox(
                      value: dateFin != null,
                      onChanged: (value) {
                        setDialogState(() {
                          dateFin = value! ? DateTime.now().add(const Duration(days: 30)) : null;
                        });
                      },
                    ),
                    const Text('Définir une date de fin'),
                  ],
                ),
                if (dateFin != null) ...[  
                  const SizedBox(height: 8),
                  InkWell(
                    onTap: () async {
                      final DateTime? picked = await showDatePicker(
                        context: builderContext,
                        initialDate: dateFin!,
                        firstDate: DateTime(2020),
                        lastDate: DateTime(2030),
                      );
                      if (picked != null && picked != dateFin) {
                        setDialogState(() {
                          dateFin = picked;
                        });
                      }
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            DateFormat('dd/MM/yyyy').format(dateFin!),
                            style: const TextStyle(fontSize: 16),
                          ),
                          const Icon(Icons.calendar_today),
                        ],
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 16),
                const Text('Statut:'),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  value: status,
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                  ),
                  items: const [
                    DropdownMenuItem(value: 'planifié', child: Text('Planifié')),
                    DropdownMenuItem(value: 'en_cours', child: Text('En cours')),
                    DropdownMenuItem(value: 'terminé', child: Text('Terminé')),
                  ],
                  onChanged: (value) {
                    setDialogState(() {
                      status = value!;
                    });
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Annuler'),
            ),
            ElevatedButton(
              onPressed: () async {
                // Vérifier que les champs obligatoires sont remplis
                if (nomController.text.isEmpty ||
                    descriptionController.text.isEmpty ||
                    locationController.text.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Veuillez remplir tous les champs obligatoires'),
                      backgroundColor: Colors.red,
                    ),
                  );
                  return;
                }
                
                final chantierProvider = Provider.of<ChantierProvider>(context, listen: false);
                final success = await chantierProvider.addChantier(
                  nom: nomController.text,
                  description: descriptionController.text,
                  location: locationController.text,
                  dateDebut: dateDebut,
                  dateFin: dateFin,
                  status: status,
                );
                
                Navigator.of(ctx).pop();
                
                // Afficher un message de confirmation
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      success
                          ? 'Chantier ajouté avec succès'
                          : 'Erreur lors de l\'ajout du chantier: ${chantierProvider.error}',
                    ),
                    backgroundColor: success ? Colors.green : Colors.red,
                  ),
                );
              },
              child: const Text('Ajouter'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChantierCard(BuildContext context, Chantier chantier) {
    // Déterminer la couleur en fonction du statut
    Color statusColor;
    IconData statusIcon;

    switch (chantier.status.toLowerCase()) {
      case 'en_cours':
        statusColor = Colors.green;
        statusIcon = FontAwesomeIcons.play;
        break;
      case 'terminé':
        statusColor = Colors.blue;
        statusIcon = FontAwesomeIcons.check;
        break;
      case 'planifié':
        statusColor = Colors.orange;
        statusIcon = FontAwesomeIcons.calendar;
        break;
      default:
        statusColor = Colors.grey;
        statusIcon = FontAwesomeIcons.question;
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => ChantierDetailScreen(chantierId: chantier.id),
            ),
          );
        },
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Theme.of(context).primaryColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: FaIcon(
                      FontAwesomeIcons.hardHat,
                      color: Theme.of(context).primaryColor,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      chantier.nom,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: statusColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: statusColor, width: 1),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        FaIcon(statusIcon, size: 12, color: statusColor),
                        const SizedBox(width: 4),
                        Text(
                          chantier.status.replaceAll('_', ' ').toUpperCase(),
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: statusColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              if (chantier.description != null && chantier.description!.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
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
              const SizedBox(height: 8),
              Row(
                children: [
                  FaIcon(FontAwesomeIcons.calendar, size: 14, color: Colors.grey[600]),
                  const SizedBox(width: 8),
                  Text(
                    'Début: ${DateFormat('dd/MM/yyyy').format(chantier.dateDebut)}',
                    style: TextStyle(color: Colors.grey[600]),
                  ),
                  const SizedBox(width: 16),
                  if (chantier.dateFin != null) ...[  
                    FaIcon(FontAwesomeIcons.flag, size: 14, color: Colors.grey[600]),
                    const SizedBox(width: 8),
                    Text(
                      'Fin: ${DateFormat('dd/MM/yyyy').format(chantier.dateFin!)}',
                      style: TextStyle(color: Colors.grey[600]),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  OutlinedButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => ChantierDetailScreen(
                            chantierId: chantier.id,
                            initialTab: 1, // Onglet des employés
                          ),
                        ),
                      );
                    },
                    icon: const FaIcon(FontAwesomeIcons.users, size: 14),
                    label: const Text('Employés'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Theme.of(context).primaryColor,
                      side: BorderSide(color: Theme.of(context).primaryColor),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => ChantierDetailScreen(
                            chantierId: chantier.id,
                            initialTab: 2, // Onglet de pointage
                          ),
                        ),
                      );
                    },
                    icon: const FaIcon(FontAwesomeIcons.fingerprint, size: 14),
                    label: const Text('Pointage'),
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