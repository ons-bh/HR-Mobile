import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:intl/intl.dart';
import '../providers/avance_provider.dart';
import '../models/avance.dart';

class AvanceListScreen extends StatefulWidget {
  const AvanceListScreen({Key? key}) : super(key: key);

  @override
  State<AvanceListScreen> createState() => _AvanceListScreenState();
}

class _AvanceListScreenState extends State<AvanceListScreen> {
  String _filterStatus = 'tous';
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadAvances();
  }

  Future<void> _loadAvances() async {
    setState(() {
      _isLoading = true;
    });

    try {
      await Provider.of<AvanceProvider>(context, listen: false).fetchAvances();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur lors du chargement des avances: $e'),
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
        title: const Text('Demandes d\'avance'),
        backgroundColor: Theme.of(context).primaryColor,
        elevation: 0,
      ),
      body: RefreshIndicator(
        onRefresh: _loadAvances,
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
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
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
                      items: <String>[
                        'tous',
                        'en attente',
                        'approuvé',
                        'rejeté'
                      ].map<DropdownMenuItem<String>>((String value) {
                        return DropdownMenuItem<String>(
                          value: value,
                          child: Text(
                            value.substring(0, 1).toUpperCase() +
                                value.substring(1),
                            style: const TextStyle(fontSize: 14),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Liste des avances
              Expanded(
                child: Consumer<AvanceProvider>(
                  builder: (context, avanceProvider, child) {
                    if (_isLoading) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    if (avanceProvider.errorMessage != null) {
                      return Center(
                        child: Text(
                          'Erreur: ${avanceProvider.errorMessage}',
                          style: const TextStyle(color: Colors.red),
                        ),
                      );
                    }

                    // Filtrer les avances selon le statut sélectionné
                    final avances = _filterStatus == 'tous'
                        ? avanceProvider.avances
                        : avanceProvider.getAvancesByStatus(_filterStatus);

                    if (avances.isEmpty) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              FontAwesomeIcons.moneyBill,
                              size: 64,
                              color: Colors.grey[400],
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'Aucune demande d\'avance trouvée',
                              style: TextStyle(color: Colors.grey[600]),
                            ),
                          ],
                        ),
                      );
                    }

                    return ListView.builder(
                      itemCount: avances.length,
                      itemBuilder: (context, index) {
                        final avance = avances[index];
                        final dateFormat = DateFormat('dd/MM/yyyy');
                        final date = dateFormat.format(avance.date);

                        // Déterminer la couleur selon le statut
                        Color statusColor;
                        IconData statusIcon;

                        switch (avance.etat) {
                          case 'approuvé':
                            statusColor = Colors.green;
                            statusIcon = Icons.check_circle;
                            break;
                          case 'rejeté':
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
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    // Type d'avance
                                    Text(
                                      avance.type,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16,
                                      ),
                                    ),
                                    // Statut
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 8, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: statusColor.withOpacity(0.1),
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(statusIcon,
                                              size: 14, color: statusColor),
                                          const SizedBox(width: 4),
                                          Text(
                                            avance.etat
                                                    .substring(0, 1)
                                                    .toUpperCase() +
                                                avance.etat.substring(1),
                                            style: TextStyle(
                                                fontSize: 12,
                                                color: statusColor),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                // Date
                                Row(
                                  children: [
                                    const Icon(Icons.date_range,
                                        size: 16, color: Colors.grey),
                                    const SizedBox(width: 8),
                                    Text(
                                      'Date: $date',
                                      style: TextStyle(color: Colors.grey[700]),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                // Montant
                                Row(
                                  children: [
                                    const Icon(FontAwesomeIcons.moneyBillWave,
                                        size: 16, color: Colors.grey),
                                    const SizedBox(width: 8),
                                    Text(
                                      'Montant: ${avance.montant.toStringAsFixed(2)} DH',
                                      style: TextStyle(color: Colors.grey[700]),
                                    ),
                                  ],
                                ),

                                // Boutons d'action (uniquement pour les avances en attente)
                                if (avance.etat == 'en attente')
                                  Padding(
                                    padding: const EdgeInsets.only(top: 16.0),
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.end,
                                      children: [
                                        TextButton(
                                          onPressed: () async {
                                            // Confirmation de suppression
                                            final confirm =
                                                await showDialog<bool>(
                                              context: context,
                                              builder: (context) => AlertDialog(
                                                title:
                                                    const Text('Confirmation'),
                                                content: const Text(
                                                    'Voulez-vous vraiment annuler cette demande d\'avance ?'),
                                                actions: [
                                                  TextButton(
                                                    onPressed: () =>
                                                        Navigator.of(context)
                                                            .pop(false),
                                                    child: const Text('Non'),
                                                  ),
                                                  TextButton(
                                                    onPressed: () =>
                                                        Navigator.of(context)
                                                            .pop(true),
                                                    child: const Text('Oui'),
                                                  ),
                                                ],
                                              ),
                                            );

                                            if (confirm == true) {
                                              try {
                                                final success =
                                                    await avanceProvider
                                                        .updateAvance(
                                                            avance.id!,
                                                            {'etat': 'annulé'});
                                                if (success && mounted) {
                                                  ScaffoldMessenger.of(context)
                                                      .showSnackBar(
                                                    const SnackBar(
                                                      content: Text(
                                                          'Demande d\'avance annulée avec succès'),
                                                      backgroundColor:
                                                          Colors.green,
                                                    ),
                                                  );
                                                  // Rafraîchir la liste
                                                  _loadAvances();
                                                }
                                              } catch (e) {
                                                if (mounted) {
                                                  ScaffoldMessenger.of(context)
                                                      .showSnackBar(
                                                    SnackBar(
                                                      content:
                                                          Text('Erreur: $e'),
                                                      backgroundColor:
                                                          Colors.red,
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
          // Naviguer vers le formulaire de demande d'avance
          Navigator.pushNamed(context, '/avance-form').then((_) {
            // Rafraîchir la liste au retour
            _loadAvances();
          });
        },
        backgroundColor: Theme.of(context).primaryColor,
        child: const Icon(Icons.add),
      ),
    );
  }
}
