import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:intl/intl.dart';
import '../providers/chantier_provider.dart';
import '../models/chantier.dart';
import '../models/employee_chantier.dart';
import '../models/pointage.dart';

class ChantierDetailScreen extends StatefulWidget {
  final int chantierId;
  final int initialTab;

  const ChantierDetailScreen({
    Key? key,
    required this.chantierId,
    this.initialTab = 0,
  }) : super(key: key);

  @override
  State<ChantierDetailScreen> createState() => _ChantierDetailScreenState();
}

class _ChantierDetailScreenState extends State<ChantierDetailScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  DateTime _selectedDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    _tabController =
        TabController(length: 3, vsync: this, initialIndex: widget.initialTab);

    // Charger les données du chantier
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final chantierProvider =
          Provider.of<ChantierProvider>(context, listen: false);
      chantierProvider.fetchChantiers();
      chantierProvider.fetchEmployeesChantier(widget.chantierId);
      chantierProvider.fetchPointages(widget.chantierId, _selectedDate);
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
      // Recharger les pointages pour la nouvelle date
      Provider.of<ChantierProvider>(context, listen: false)
          .fetchPointages(widget.chantierId, _selectedDate);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Détails du Chantier'),
        backgroundColor: Theme.of(context).primaryColor,
        elevation: 0,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          tabs: const [
            Tab(icon: FaIcon(FontAwesomeIcons.info), text: 'Infos'),
            Tab(icon: FaIcon(FontAwesomeIcons.users), text: 'Employés'),
            Tab(icon: FaIcon(FontAwesomeIcons.fingerprint), text: 'Pointage'),
          ],
        ),
      ),
      body: Consumer<ChantierProvider>(
        builder: (context, chantierProvider, child) {
          // Trouver le chantier actuel
          final chantier = chantierProvider.chantiers.firstWhere(
            (c) => c.id == widget.chantierId,
            orElse: () => Chantier(
              id: 0,
              nom: 'Chargement...',
              dateDebut: DateTime.now(),
              status: 'inconnu',
            ),
          );

          return TabBarView(
            controller: _tabController,
            children: [
              // Onglet Informations
              _buildInfoTab(context, chantier),

              // Onglet Employés
              _buildEmployeesTab(context, chantierProvider),

              // Onglet Pointage
              _buildPointageTab(context, chantierProvider),
            ],
          );
        },
      ),
    );
  }

  Widget _buildInfoTab(BuildContext context, Chantier chantier) {
    if (chantier.id == 0) {
      return const Center(child: CircularProgressIndicator());
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Card(
            elevation: 2,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color:
                              Theme.of(context).primaryColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: FaIcon(
                          FontAwesomeIcons.hardHat,
                          color: Theme.of(context).primaryColor,
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              chantier.nom,
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'ID: ${chantier.id}',
                              style: TextStyle(color: Colors.grey[600]),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  if (chantier.description != null &&
                      chantier.description!.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    _buildInfoRow(
                      icon: FontAwesomeIcons.alignLeft,
                      label: 'Description',
                      value: chantier.description!,
                    ),
                  ],
                  const Divider(height: 32),
                  _buildInfoRow(
                    icon: FontAwesomeIcons.locationDot,
                    label: 'Emplacement',
                    value: chantier.location ?? 'Non spécifié',
                  ),
                  const SizedBox(height: 16),
                  _buildInfoRow(
                    icon: FontAwesomeIcons.calendar,
                    label: 'Date de début',
                    value: DateFormat('dd/MM/yyyy').format(chantier.dateDebut),
                  ),
                  const SizedBox(height: 16),
                  _buildInfoRow(
                    icon: FontAwesomeIcons.flag,
                    label: 'Date de fin',
                    value: chantier.dateFin != null
                        ? DateFormat('dd/MM/yyyy').format(chantier.dateFin!)
                        : 'Non définie',
                  ),
                  const SizedBox(height: 16),
                  _buildInfoRow(
                    icon: FontAwesomeIcons.circleInfo,
                    label: 'Statut',
                    value: chantier.status.replaceAll('_', ' ').toUpperCase(),
                    valueColor: _getStatusColor(chantier.status),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmployeesTab(
      BuildContext context, ChantierProvider chantierProvider) {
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
              onPressed: () =>
                  chantierProvider.fetchEmployeesChantier(widget.chantierId),
              child: const Text('Réessayer'),
            ),
          ],
        ),
      );
    }

    if (chantierProvider.employeesChantier.isEmpty) {
      return const Center(
        child: Text('Aucun employé affecté à ce chantier'),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: chantierProvider.employeesChantier.length,
      itemBuilder: (context, index) {
        final employee = chantierProvider.employeesChantier[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          elevation: 1,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          child: ListTile(
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            leading: CircleAvatar(
              backgroundColor: Theme.of(context).primaryColor.withOpacity(0.1),
              child: FaIcon(
                FontAwesomeIcons.hardHat,
                color: Theme.of(context).primaryColor,
                size: 16,
              ),
            ),
            title: Text(
              employee.employeeName,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 4),
                Text('Rôle: ${employee.role.replaceAll('_', ' ')}'),
                Text(
                    'Depuis: ${DateFormat('dd/MM/yyyy').format(employee.dateAffectation)}'),
              ],
            ),
            trailing: IconButton(
              icon: const FaIcon(FontAwesomeIcons.fingerprint, size: 20),
              onPressed: () {
                // Basculer vers l'onglet de pointage
                _tabController.animateTo(2);
              },
            ),
          ),
        );
      },
    );
  }

  Widget _buildPointageTab(
      BuildContext context, ChantierProvider chantierProvider) {
    return Column(
      children: [
        // Sélecteur de date
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _selectDate(context),
                  icon: const FaIcon(FontAwesomeIcons.calendar, size: 16),
                  label: Text(
                    'Date: ${DateFormat('dd/MM/yyyy').format(_selectedDate)}',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8)),
                  ),
                ),
              ),
            ],
          ),
        ),

        // Liste des employés pour le pointage
        Expanded(
          child: chantierProvider.isLoading
              ? const Center(child: CircularProgressIndicator())
              : chantierProvider.employeesChantier.isEmpty
                  ? const Center(child: Text('Aucun employé à pointer'))
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: chantierProvider.employeesChantier.length,
                      itemBuilder: (context, index) {
                        final employee =
                            chantierProvider.employeesChantier[index];

                        // Vérifier si un pointage existe déjà pour cet employé à cette date
                        final existingPointage =
                            chantierProvider.pointages.firstWhere(
                          (p) =>
                              p.employeeId == employee.employeeId &&
                              DateFormat('yyyy-MM-dd').format(p.date) ==
                                  DateFormat('yyyy-MM-dd')
                                      .format(_selectedDate),
                          orElse: () => Pointage(
                            id: 0,
                            employeeId: employee.employeeId,
                            chantierId: widget.chantierId,
                            employeeName: employee.employeeName,
                            chantierName: '',
                            date: _selectedDate,
                            heureArrivee: '',
                            status: 'absent',
                          ),
                        );

                        final bool isPointed = existingPointage.id != 0;

                        return Card(
                          margin: const EdgeInsets.only(bottom: 12),
                          elevation: 1,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10)),
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    CircleAvatar(
                                      backgroundColor: Theme.of(context)
                                          .primaryColor
                                          .withOpacity(0.1),
                                      child: FaIcon(
                                        FontAwesomeIcons.hardHat,
                                        color: Theme.of(context).primaryColor,
                                        size: 16,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            employee.employeeName,
                                            style: const TextStyle(
                                                fontWeight: FontWeight.bold,
                                                fontSize: 16),
                                          ),
                                          Text(
                                            employee.role.replaceAll('_', ' '),
                                            style: TextStyle(
                                                color: Colors.grey[600],
                                                fontSize: 12),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 8, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: _getStatusColor(
                                                existingPointage.status)
                                            .withOpacity(0.1),
                                        borderRadius: BorderRadius.circular(12),
                                        border: Border.all(
                                          color: _getStatusColor(
                                              existingPointage.status),
                                          width: 1,
                                        ),
                                      ),
                                      child: Text(
                                        isPointed
                                            ? existingPointage.status
                                                .toUpperCase()
                                            : 'NON POINTÉ',
                                        style: TextStyle(
                                          fontSize: 10,
                                          fontWeight: FontWeight.bold,
                                          color: _getStatusColor(
                                              existingPointage.status),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                if (isPointed) ...[
                                  const SizedBox(height: 16),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: _buildPointageInfoItem(
                                          icon: FontAwesomeIcons.doorOpen,
                                          label: 'Arrivée',
                                          value: existingPointage.heureArrivee,
                                        ),
                                      ),
                                      const SizedBox(width: 16),
                                      Expanded(
                                        child: _buildPointageInfoItem(
                                          icon: FontAwesomeIcons.doorClosed,
                                          label: 'Départ',
                                          value: existingPointage.heureDepart ??
                                              '-',
                                        ),
                                      ),
                                    ],
                                  ),
                                  if (existingPointage.notes != null &&
                                      existingPointage.notes!.isNotEmpty) ...[
                                    const SizedBox(height: 8),
                                    Text(
                                      'Note: ${existingPointage.notes}',
                                      style: TextStyle(
                                          color: Colors.grey[600],
                                          fontSize: 12),
                                    ),
                                  ],
                                ],
                                const SizedBox(height: 16),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.end,
                                  children: [
                                    if (!isPointed) ...[
                                      ElevatedButton.icon(
                                        onPressed: () => _showPointageDialog(
                                            context, employee),
                                        icon: const FaIcon(
                                            FontAwesomeIcons.fingerprint,
                                            size: 14),
                                        label: const Text('Pointer'),
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor:
                                              Theme.of(context).primaryColor,
                                          foregroundColor: Colors.white,
                                          shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(8)),
                                        ),
                                      ),
                                    ] else ...[
                                      OutlinedButton.icon(
                                        onPressed: () => _showPointageDialog(
                                            context,
                                            employee,
                                            existingPointage),
                                        icon: const FaIcon(
                                            FontAwesomeIcons.penToSquare,
                                            size: 14),
                                        label: const Text('Modifier'),
                                        style: OutlinedButton.styleFrom(
                                          foregroundColor:
                                              Theme.of(context).primaryColor,
                                          side: BorderSide(
                                              color: Theme.of(context)
                                                  .primaryColor),
                                          shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(8)),
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
        ),
      ],
    );
  }

  Widget _buildInfoRow({
    required IconData icon,
    required String label,
    required String value,
    Color? valueColor,
  }) {
    return Row(
      children: [
        FaIcon(icon, size: 16, color: Colors.grey[600]),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: TextStyle(fontSize: 12, color: Colors.grey[600]),
            ),
            const SizedBox(height: 2),
            Text(
              value,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: valueColor,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildPointageInfoItem({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Row(
      children: [
        FaIcon(icon, size: 14, color: Colors.grey[600]),
        const SizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: TextStyle(fontSize: 12, color: Colors.grey[600]),
            ),
            Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
          ],
        ),
      ],
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'present':
        return Colors.green;
      case 'absent':
        return Colors.red;
      case 'retard':
        return Colors.orange;
      case 'conge':
        return Colors.blue;
      case 'en_cours':
        return Colors.green;
      case 'terminé':
        return Colors.blue;
      case 'planifié':
        return Colors.orange;
      default:
        return Colors.grey;
    }
  }

  void _showPointageDialog(BuildContext context, EmployeeChantier employee,
      [Pointage? existingPointage]) {
    final formKey = GlobalKey<FormState>();
    final now = TimeOfDay.now();
    final timeFormat = DateFormat('HH:mm');

    String status = existingPointage?.status ?? 'present';
    String heureArrivee = existingPointage?.heureArrivee ??
        '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
    String? heureDepart = existingPointage?.heureDepart;
    String? notes = existingPointage?.notes;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          existingPointage != null
              ? 'Modifier le pointage'
              : 'Nouveau pointage',
          style: const TextStyle(fontSize: 18),
        ),
        content: Form(
          key: formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  employee.employeeName,
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 16),
                ),
                Text(
                  DateFormat('dd/MM/yyyy').format(_selectedDate),
                  style: TextStyle(color: Colors.grey[600]),
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  value: status,
                  decoration: const InputDecoration(
                    labelText: 'Statut',
                    border: OutlineInputBorder(),
                  ),
                  items: const [
                    DropdownMenuItem(value: 'present', child: Text('Présent')),
                    DropdownMenuItem(value: 'absent', child: Text('Absent')),
                    DropdownMenuItem(value: 'retard', child: Text('Retard')),
                    DropdownMenuItem(value: 'conge', child: Text('Congé')),
                  ],
                  onChanged: (value) {
                    status = value!;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  initialValue: heureArrivee,
                  decoration: const InputDecoration(
                    labelText: 'Heure d\'arrivée (HH:MM)',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Veuillez entrer l\'heure d\'arrivée';
                    }
                    // Validation du format HH:MM
                    final RegExp regex =
                        RegExp(r'^([0-1]?[0-9]|2[0-3]):[0-5][0-9]$');
                    if (!regex.hasMatch(value)) {
                      return 'Format invalide (HH:MM)';
                    }
                    return null;
                  },
                  onChanged: (value) {
                    heureArrivee = value;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  initialValue: heureDepart,
                  decoration: const InputDecoration(
                    labelText: 'Heure de départ (HH:MM)',
                    border: OutlineInputBorder(),
                    hintText: 'Optionnel',
                  ),
                  validator: (value) {
                    if (value != null && value.isNotEmpty) {
                      // Validation du format HH:MM
                      final RegExp regex =
                          RegExp(r'^([0-1]?[0-9]|2[0-3]):[0-5][0-9]$');
                      if (!regex.hasMatch(value)) {
                        return 'Format invalide (HH:MM)';
                      }
                      
                      // Vérifier que l'heure de départ est après l'heure d'arrivée
                      final arriveeHeure = int.parse(heureArrivee.split(':')[0]);
                      final arriveeMinute = int.parse(heureArrivee.split(':')[1]);
                      final departHeure = int.parse(value.split(':')[0]);
                      final departMinute = int.parse(value.split(':')[1]);
                      
                      if (departHeure < arriveeHeure || 
                          (departHeure == arriveeHeure && departMinute <= arriveeMinute)) {
                        return 'L\'heure de départ doit être après l\'heure d\'arrivée';
                      }
                    }
                    return null;
                  },
                  onChanged: (value) {
                    heureDepart = value.isEmpty ? null : value;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  initialValue: notes,
                  decoration: const InputDecoration(
                    labelText: 'Notes',
                    border: OutlineInputBorder(),
                    hintText: 'Optionnel',
                  ),
                  maxLines: 3,
                  onChanged: (value) {
                    notes = value.isEmpty ? null : value;
                  },
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () {
              if (formKey.currentState!.validate()) {
                final chantierProvider =
                    Provider.of<ChantierProvider>(context, listen: false);

                final pointage = Pointage(
                  id: existingPointage?.id ?? 0,
                  employeeId: employee.employeeId,
                  chantierId: widget.chantierId,
                  employeeName: employee.employeeName,
                  chantierName: '', // Sera rempli par le backend
                  date: _selectedDate,
                  heureArrivee: heureArrivee,
                  heureDepart: heureDepart,
                  status: status,
                  notes: notes,
                );

                if (existingPointage != null) {
                  chantierProvider.updatePointage(pointage);
                } else {
                  chantierProvider.savePointage(pointage);
                }

                Navigator.pop(context);
              }
            },
            child: Text(
                existingPointage != null ? 'Mettre à jour' : 'Enregistrer'),
          ),
        ],
      ),
    );
  }
}
