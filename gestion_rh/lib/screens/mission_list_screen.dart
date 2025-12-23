import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:intl/intl.dart';
import '../providers/mission_provider.dart';
import '../models/mission.dart';

class MissionListScreen extends StatefulWidget {
  const MissionListScreen({Key? key}) : super(key: key);

  @override
  State<MissionListScreen> createState() => _MissionListScreenState();
}

class _MissionListScreenState extends State<MissionListScreen> {
  String _filterStatus = 'tous'; // 'tous', 'en attente', 'approuvé', 'rejeté', 'terminé'
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    // Charger les missions au démarrage
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _refreshMissions();
    });
  }

  // Méthode pour rafraîchir la liste des missions
  Future<void> _refreshMissions() async {
    setState(() {
      _isLoading = true;
    });

    try {
      await Provider.of<MissionProvider>(context, listen: false).fetchMissions();
    } catch (error) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erreur: ${error.toString()}'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  // Méthode pour annuler une mission
  Future<void> _cancelMission(int missionId) async {
    try {
      final result = await Provider.of<MissionProvider>(context, listen: false).cancelMission(missionId);
      if (result) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Mission annulée avec succès'),
            backgroundColor: Colors.green,
          ),
        );
        _refreshMissions();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Échec de l\'annulation de la mission'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (error) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erreur: ${error.toString()}'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  // Méthode pour obtenir la couleur en fonction du statut
  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'en attente':
        return Colors.orange;
      case 'approuvé':
        return Colors.green;
      case 'rejeté':
        return Colors.red;
      case 'terminé':
        return Colors.blue;
      default:
        return Colors.grey;
    }
  }

  // Méthode pour obtenir l'icône en fonction du statut
  IconData _getStatusIcon(String status) {
    switch (status.toLowerCase()) {
      case 'en attente':
        return FontAwesomeIcons.clock;
      case 'approuvé':
        return FontAwesomeIcons.check;
      case 'rejeté':
        return FontAwesomeIcons.xmark;
      case 'terminé':
        return FontAwesomeIcons.flagCheckered;
      default:
        return FontAwesomeIcons.question;
    }
  }

  @override
  Widget build(BuildContext context) {
    final missionProvider = Provider.of<MissionProvider>(context);
    final missions = _filterStatus == 'tous'
        ? missionProvider.missions
        : missionProvider.missions.where((mission) => mission.etat.toLowerCase() == _filterStatus.toLowerCase()).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mes Missions'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _refreshMissions,
          ),
        ],
      ),
      body: Column(
        children: [
          // Filtres de statut
          Container(
            padding: const EdgeInsets.all(8.0),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _buildFilterChip('Tous', 'tous'),
                  _buildFilterChip('En attente', 'en attente'),
                  _buildFilterChip('Approuvé', 'approuvé'),
                  _buildFilterChip('Rejeté', 'rejeté'),
                  _buildFilterChip('Terminé', 'terminé'),
                ],
              ),
            ),
          ),
          // Liste des missions
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : missions.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const FaIcon(
                              FontAwesomeIcons.briefcase,
                              size: 50,
                              color: Colors.grey,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              _filterStatus == 'tous'
                                  ? 'Aucune mission trouvée'
                                  : 'Aucune mission avec le statut "$_filterStatus" trouvée',
                              style: const TextStyle(fontSize: 16),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: _refreshMissions,
                        child: ListView.builder(
                          itemCount: missions.length,
                          itemBuilder: (context, index) {
                            final mission = missions[index];
                            return Card(
                              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                              elevation: 2,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(16.0),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                          decoration: BoxDecoration(
                                            color: _getStatusColor(mission.etat).withOpacity(0.2),
                                            borderRadius: BorderRadius.circular(8),
                                          ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              FaIcon(
                                                _getStatusIcon(mission.etat),
                                                size: 12,
                                                color: _getStatusColor(mission.etat),
                                              ),
                                              const SizedBox(width: 4),
                                              Text(
                                                mission.etat,
                                                style: TextStyle(
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.bold,
                                                  color: _getStatusColor(mission.etat),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        const Spacer(),
                                        if (mission.etat.toLowerCase() == 'en attente')
                                          IconButton(
                                            icon: const FaIcon(FontAwesomeIcons.trash, size: 16),
                                            color: Colors.red,
                                            onPressed: () => _cancelMission(mission.id!),
                                          ),
                                      ],
                                    ),
                                    const SizedBox(height: 12),
                                    Text(
                                      mission.titre,
                                      style: const TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      mission.description,
                                      style: TextStyle(color: Colors.grey[600]),
                                    ),
                                    const SizedBox(height: 12),
                                    Row(
                                      children: [
                                        FaIcon(FontAwesomeIcons.locationDot, size: 14, color: Colors.grey[600]),
                                        const SizedBox(width: 4),
                                        Text(
                                          mission.lieu,
                                          style: TextStyle(color: Colors.grey[600]),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 8),
                                    Row(
                                      children: [
                                        FaIcon(FontAwesomeIcons.calendar, size: 14, color: Colors.grey[600]),
                                        const SizedBox(width: 4),
                                        Text(
                                          'Du ${DateFormat('dd/MM/yyyy').format(mission.dateDebut)} au ${DateFormat('dd/MM/yyyy').format(mission.dateFin)}',
                                          style: TextStyle(color: Colors.grey[600]),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.pushNamed(context, '/mission-form').then((_) {
            _refreshMissions();
          });
        },
        child: const FaIcon(FontAwesomeIcons.plus),
      ),
    );
  }

  Widget _buildFilterChip(String label, String status) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4.0),
      child: FilterChip(
        label: Text(label),
        selected: _filterStatus == status,
        onSelected: (selected) {
          setState(() {
            _filterStatus = status;
          });
        },
        backgroundColor: Colors.grey[200],
        selectedColor: Theme.of(context).primaryColor.withOpacity(0.2),
        checkmarkColor: Theme.of(context).primaryColor,
        labelStyle: TextStyle(
          color: _filterStatus == status ? Theme.of(context).primaryColor : Colors.black87,
          fontWeight: _filterStatus == status ? FontWeight.bold : FontWeight.normal,
        ),
      ),
    );
  }
}