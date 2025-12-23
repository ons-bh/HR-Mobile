import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:intl/intl.dart';
import '../providers/conge_provider.dart';
import '../models/conge.dart';

class CongeListScreen extends StatefulWidget {
  const CongeListScreen({Key? key}) : super(key: key);

  @override
  State<CongeListScreen> createState() => _CongeListScreenState();
}

class _CongeListScreenState extends State<CongeListScreen> {
  String _filterStatus = 'tous'; // 'tous', 'en attente', 'approuvé', 'refusé'
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadConges();
  }

  Future<void> _loadConges() async {
    setState(() {
      _isLoading = true;
    });

    try {
      await Provider.of<CongeProvider>(context, listen: false).fetchConges();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur lors du chargement des congés: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Demandes de congés'),
        backgroundColor: Theme.of(context).primaryColor,
        elevation: 0,
      ),
      body: RefreshIndicator(
        onRefresh: _loadConges,
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Titre et filtres
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Mes demandes',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).primaryColor,
                        ),
                  ),
                  // Dropdown pour filtrer par statut
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.grey[200],
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: DropdownButton<String>(
                      value: _filterStatus,
                      icon: const Icon(Icons.arrow_drop_down),
                      iconSize: 24,
                      elevation: 16,
                      style: TextStyle(color: Colors.grey[800]),
                      underline: Container(height: 0),
                      onChanged: (String? newValue) {
                        setState(() {
                          _filterStatus = newValue!;
                        });
                      },
                      items: <String>['tous', 'en attente', 'approuvé', 'refusé']
                          .map<DropdownMenuItem<String>>((String value) {
                        return DropdownMenuItem<String>(
                          value: value,
                          child: Text(
                            value.substring(0, 1).toUpperCase() + value.substring(1),
                            style: const TextStyle(fontSize: 14),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              
              // Liste des congés
              Expanded(
                child: Consumer<CongeProvider>(
                  builder: (context, congeProvider, child) {
                    if (_isLoading) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    
                    if (congeProvider.errorMessage != null) {
                      return Center(
                        child: Text(
                          'Erreur: ${congeProvider.errorMessage}',
                          style: const TextStyle(color: Colors.red),
                        ),
                      );
                    }
                    
                    // Filtrer les congés selon le statut sélectionné
                    final conges = _filterStatus == 'tous'
                        ? congeProvider.conges
                        : congeProvider.conges.where((c) => c.etat == _filterStatus).toList();
                    
                    if (conges.isEmpty) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.event_busy,
                              size: 64,
                              color: Colors.grey[400],
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'Aucune demande de congé trouvée',
                              style: TextStyle(color: Colors.grey[600]),
                            ),
                          ],
                        ),
                      );
                    }
                    
                    return ListView.builder(
                      itemCount: conges.length,
                      itemBuilder: (context, index) {
                        final conge = conges[index];
                        final dateFormat = DateFormat('dd/MM/yyyy');
                        final dateDebut = dateFormat.format(conge.dateDebut);
                        final dateFin = dateFormat.format(conge.dateFin);
                        
                        // Déterminer la couleur selon le statut
                        Color statusColor;
                        IconData statusIcon;
                        
                        switch (conge.etat) {
                          case 'approuvé':
                            statusColor = Colors.green;
                            statusIcon = Icons.check_circle;
                            break;
                          case 'refusé':
                            statusColor = Colors.red;
                            statusIcon = Icons.cancel;
                            break;
                          default: // en attente
                            statusColor = Colors.orange;
                            statusIcon = Icons.access_time;
                            break;
                        }
                        
                        return Card(
                          elevation: 2,
                          margin: const EdgeInsets.only(bottom: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    // Type de congé
                                    Text(
                                      conge.type,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16,
                                      ),
                                    ),
                                    // Statut
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: statusColor.withOpacity(0.1),
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(statusIcon, size: 14, color: statusColor),
                                          const SizedBox(width: 4),
                                          Text(
                                            conge.etat.substring(0, 1).toUpperCase() + conge.etat.substring(1),
                                            style: TextStyle(fontSize: 12, color: statusColor),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                // Période
                                Row(
                                  children: [
                                    const Icon(Icons.date_range, size: 16, color: Colors.grey),
                                    const SizedBox(width: 8),
                                    Text(
                                      'Du $dateDebut au $dateFin',
                                      style: TextStyle(color: Colors.grey[700]),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                // Nombre de jours
                                Row(
                                  children: [
                                    const Icon(Icons.timelapse, size: 16, color: Colors.grey),
                                    const SizedBox(width: 8),
                                    Text(
                                      '${conge.nbJours} jour${conge.nbJours > 1 ? 's' : ''}',
                                      style: TextStyle(color: Colors.grey[700]),
                                    ),
                                  ],
                                ),
                                
                                // Boutons d'action (uniquement pour les congés en attente)
                                if (conge.etat == 'en attente')
                                  Padding(
                                    padding: const EdgeInsets.only(top: 16.0),
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.end,
                                      children: [
                                        TextButton(
                                          onPressed: () async {
                                            // Confirmation de suppression
                                            final confirm = await showDialog<bool>(
                                              context: context,
                                              builder: (context) => AlertDialog(
                                                title: const Text('Confirmation'),
                                                content: const Text('Voulez-vous vraiment annuler cette demande de congé ?'),
                                                actions: [
                                                  TextButton(
                                                    onPressed: () => Navigator.of(context).pop(false),
                                                    child: const Text('Non'),
                                                  ),
                                                  TextButton(
                                                    onPressed: () => Navigator.of(context).pop(true),
                                                    child: const Text('Oui'),
                                                  ),
                                                ],
                                              ),
                                            );
                                            
                                            if (confirm == true) {
                                              try {
                                                final success = await congeProvider.deleteLeave(conge.id!);
                                                if (success && mounted) {
                                                  ScaffoldMessenger.of(context).showSnackBar(
                                                    const SnackBar(
                                                      content: Text('Demande de congé annulée avec succès'),
                                                      backgroundColor: Colors.green,
                                                    ),
                                                  );
                                                }
                                              } catch (e) {
                                                if (mounted) {
                                                  ScaffoldMessenger.of(context).showSnackBar(
                                                    SnackBar(
                                                      content: Text('Erreur: $e'),
                                                      backgroundColor: Colors.red,
                                                    ),
                                                  );
                                                }
                                              }
                                            }
                                          },
                                          style: TextButton.styleFrom(
                                            foregroundColor: Colors.red,
                                          ),
                                          child: const Text('Annuler'),
                                        ),
                                      ],
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // Naviguer vers le formulaire de demande de congé
          Navigator.pushNamed(context, '/conge-form').then((_) {
            // Rafraîchir la liste au retour
            _loadConges();
          });
        },
        backgroundColor: Theme.of(context).primaryColor,
        child: const Icon(Icons.add),
      ),
    );
  }
}