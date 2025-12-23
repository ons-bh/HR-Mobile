import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/employee_provider.dart';
import '../providers/chantier_provider.dart';
import '../providers/user_chantier_provider.dart';
import '../models/employee.dart';
import '../models/user.dart';

class EmployeeListScreen extends StatefulWidget {
  final int? chantierId;
  
  const EmployeeListScreen({Key? key, this.chantierId}) : super(key: key);

  @override
  _EmployeeListScreenState createState() => _EmployeeListScreenState();
}

class _EmployeeListScreenState extends State<EmployeeListScreen> {
  @override
  void initState() {
    super.initState();
    // Initialiser les données au chargement de l'écran
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (widget.chantierId != null) {
        // Si on est dans le contexte d'affectation à un chantier, charger les utilisateurs
        Provider.of<UserChantierProvider>(context, listen: false).fetchUsers();
      } else {
        // Sinon, charger les employés normalement
        Provider.of<EmployeeProvider>(context, listen: false).initialize();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.chantierId != null 
          ? 'Affecter des employés au chantier' 
          : 'Liste des employés'),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: () {
              _showFilterDialog(context);
            },
          ),
        ],
      ),
      body: widget.chantierId != null
          ? _buildUserListForChantier()
          : _buildEmployeeList(),
    );
  }

  // Affiche la liste des utilisateurs pour l'affectation à un chantier
  Widget _buildUserListForChantier() {
    return Consumer<UserChantierProvider>(
      builder: (ctx, userProvider, child) {
        if (userProvider.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }
        
        if (userProvider.error != null) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'Erreur: ${userProvider.error}',
                  style: const TextStyle(color: Colors.red),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () {
                    userProvider.fetchUsers();
                  },
                  child: const Text('Réessayer'),
                ),
              ],
            ),
          );
        }
        
        if (userProvider.users.isEmpty) {
          return const Center(
            child: Text('Aucun utilisateur disponible'),
          );
        }
        
        return ListView.builder(
          itemCount: userProvider.users.length,
          itemBuilder: (ctx, index) {
            final user = userProvider.users[index];
            return UserListItem(
              user: user,
              chantierId: widget.chantierId!,
            );
          },
        );
      },
    );
  }

  // Affiche la liste des employés normale
  Widget _buildEmployeeList() {
    return Consumer<EmployeeProvider>(
      builder: (ctx, employeeProvider, child) {
        if (employeeProvider.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }
        
        if (employeeProvider.error != null) {
          return Center(
            child: Text(
              'Erreur: ${employeeProvider.error}',
              style: const TextStyle(color: Colors.red),
            ),
          );
        }
        
        if (employeeProvider.employees.isEmpty) {
          return const Center(
            child: Text('Aucun employé disponible'),
          );
        }
        
        return Column(
          children: [
            // Afficher les filtres actifs
            if (employeeProvider.selectedDepartment != null || 
                employeeProvider.selectedPosition != null)
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Row(
                  children: [
                    const Text('Filtres actifs: ', 
                      style: TextStyle(fontWeight: FontWeight.bold)),
                    if (employeeProvider.selectedDepartment != null)
                      Chip(
                        label: Text('Département: ${employeeProvider.selectedDepartment}'),
                        onDeleted: () {
                          employeeProvider.selectedDepartment = null;
                        },
                      ),
                    const SizedBox(width: 8),
                    if (employeeProvider.selectedPosition != null)
                      Chip(
                        label: Text('Poste: ${employeeProvider.selectedPosition}'),
                        onDeleted: () {
                          employeeProvider.selectedPosition = null;
                        },
                      ),
                    const Spacer(),
                    TextButton(
                      onPressed: () {
                        employeeProvider.resetFilters();
                      },
                      child: const Text('Réinitialiser'),
                    ),
                  ],
                ),
              ),
            
            // Liste des employés
            Expanded(
              child: ListView.builder(
                itemCount: employeeProvider.employees.length,
                itemBuilder: (ctx, index) {
                  final employee = employeeProvider.employees[index];
                  return EmployeeListItem(
                    employee: employee,
                    chantierId: widget.chantierId,
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }

  void _showFilterDialog(BuildContext context) {
    final employeeProvider = Provider.of<EmployeeProvider>(context, listen: false);
    
    String? tempDepartment = employeeProvider.selectedDepartment;
    String? tempPosition = employeeProvider.selectedPosition;
    
    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (builderContext, setDialogState) => AlertDialog(
          title: const Text('Filtrer les employés'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Département:'),
                const SizedBox(height: 8),
                DropdownButton<String>(
                  isExpanded: true,
                  hint: const Text('Sélectionner un département'),
                  value: tempDepartment,
                  items: [
                    DropdownMenuItem<String>(
                      value: null,
                      child: Text('Tous les départements'),
                    ),
                    ...employeeProvider.departments.map((dept) => 
                      DropdownMenuItem<String>(
                        value: dept,
                        child: Text(dept),
                      ),
                    ).toList(),
                  ],
                  onChanged: (value) {
                    setDialogState(() {
                      tempDepartment = value;
                    });
                  },
                ),
                
                const SizedBox(height: 16),
                
                const Text('Poste:'),
                const SizedBox(height: 8),
                DropdownButton<String>(
                  isExpanded: true,
                  hint: const Text('Sélectionner un poste'),
                  value: tempPosition,
                  items: [
                    DropdownMenuItem<String>(
                      value: null,
                      child: Text('Tous les postes'),
                    ),
                    ...employeeProvider.positions.map((pos) => 
                      DropdownMenuItem<String>(
                        value: pos,
                        child: Text(pos),
                      ),
                    ).toList(),
                  ],
                  onChanged: (value) {
                    setDialogState(() {
                      tempPosition = value;
                    });
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(ctx).pop();
              },
              child: const Text('Annuler'),
            ),
            ElevatedButton(
              onPressed: () {
                employeeProvider.selectedDepartment = tempDepartment;
                employeeProvider.selectedPosition = tempPosition;
                Navigator.of(ctx).pop();
              },
              child: const Text('Appliquer'),
            ),
          ],
        ),
      ),
    );
  }
}

class UserListItem extends StatelessWidget {
  final User user;
  final int chantierId;
  
  const UserListItem({
    Key? key,
    required this.user,
    required this.chantierId,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: ListTile(
        leading: CircleAvatar(
          child: Text(user.name.substring(0, 1).toUpperCase()),
        ),
        title: Text(user.name),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(user.email),
            if (user.details?.position != null)
              Text('Poste: ${user.details!.position}'),
          ],
        ),
        isThreeLine: true,
        trailing: ElevatedButton(
          onPressed: () {
            _showAssignDialog(context, user, chantierId);
          },
          child: const Text('Affecter'),
        ),
      ),
    );
  }

  void _showAssignDialog(BuildContext context, User user, int chantierId) {
    final chantierProvider = Provider.of<ChantierProvider>(context, listen: false);
    
    // Valeurs par défaut
    DateTime selectedDate = DateTime.now();
    DateTime? selectedEndDate;
    String selectedRole = 'ouvrier';
    
    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (builderContext, setDialogState) => AlertDialog(
          title: Text('Affecter ${user.name} au chantier'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Date d\'affectation:'),
                const SizedBox(height: 8),
                InkWell(
                  onTap: () async {
                    final DateTime? picked = await showDatePicker(
                      context: builderContext,
                      initialDate: selectedDate,
                      firstDate: DateTime(2020),
                      lastDate: DateTime(2030),
                    );
                    if (picked != null && picked != selectedDate) {
                      setDialogState(() {
                        selectedDate = picked;
                        // Réinitialiser la date de fin si elle est avant la date de début
                        if (selectedEndDate != null && selectedEndDate!.isBefore(selectedDate)) {
                          selectedEndDate = null;
                        }
                      });
                    }
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '${selectedDate.day}/${selectedDate.month}/${selectedDate.year}',
                        ),
                        const Icon(Icons.calendar_today),
                      ],
                    ),
                  ),
                ),
                
                const SizedBox(height: 16),
                
                const Text('Date de fin d\'affectation (optionnelle):'),
                const SizedBox(height: 8),
                InkWell(
                  onTap: () async {
                    final DateTime? picked = await showDatePicker(
                      context: builderContext,
                      initialDate: selectedEndDate ?? selectedDate.add(const Duration(days: 1)),
                      firstDate: selectedDate.add(const Duration(days: 1)),
                      lastDate: DateTime(2030),
                    );
                    if (picked != null) {
                      setDialogState(() {
                        selectedEndDate = picked;
                      });
                    }
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          selectedEndDate != null
                              ? '${selectedEndDate!.day}/${selectedEndDate!.month}/${selectedEndDate!.year}'
                              : 'Non définie',
                        ),
                        const Icon(Icons.calendar_today),
                      ],
                    ),
                  ),
                ),
                
                const SizedBox(height: 16),
                
                const Text('Rôle sur le chantier:'),
                const SizedBox(height: 8),
                DropdownButton<String>(
                  isExpanded: true,
                  value: selectedRole,
                  items: const [
                    DropdownMenuItem<String>(
                      value: 'ouvrier',
                      child: Text('Ouvrier'),
                    ),
                    DropdownMenuItem<String>(
                      value: 'chef_equipe',
                      child: Text('Chef d\'équipe'),
                    ),
                    DropdownMenuItem<String>(
                      value: 'superviseur',
                      child: Text('Superviseur'),
                    ),
                  ],
                  onChanged: (value) {
                    if (value != null) {
                      setDialogState(() {
                        selectedRole = value;
                      });
                    }
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(ctx).pop();
              },
              child: const Text('Annuler'),
            ),
            ElevatedButton(
              onPressed: () async {
                // Formater les dates pour l'API
                final String formattedDate = 
                    '${selectedDate.year}-${selectedDate.month.toString().padLeft(2, '0')}-${selectedDate.day.toString().padLeft(2, '0')}';
                
                String? formattedEndDate;
                if (selectedEndDate != null) {
                  formattedEndDate = 
                      '${selectedEndDate!.year}-${selectedEndDate!.month.toString().padLeft(2, '0')}-${selectedEndDate!.day.toString().padLeft(2, '0')}';
                }
                
                // Appeler l'API pour affecter l'employé
                final success = await chantierProvider.assignEmployeeToChantier(
                  chantierId: chantierId,
                  userId: user.id!,
                  dateAffectation: formattedDate,
                  dateFinAffectation: formattedEndDate,
                  role: selectedRole,
                );
                
                Navigator.of(ctx).pop();
                
                // Afficher un message de confirmation
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      success
                          ? 'Employé affecté avec succès'
                          : 'Erreur lors de l\'affectation: ${chantierProvider.error}',
                    ),
                    backgroundColor: success ? Colors.green : Colors.red,
                    duration: const Duration(seconds: 5),
                    action: !success ? SnackBarAction(
                      label: 'Détails',
                      onPressed: () {
                        showDialog(
                          context: context,
                          builder: (ctx) => AlertDialog(
                            title: const Text('Détails de l\'erreur'),
                            content: SingleChildScrollView(
                              child: Text('${chantierProvider.error}\n\nVérifiez que:\n1. Le serveur est en cours d\'exécution\n2. Les migrations ont été exécutées\n3. L\'URL de l\'API est correcte'),
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.of(ctx).pop(),
                                child: const Text('Fermer'),
                              ),
                            ],
                          ),
                        );
                      },
                    ) : null,
                  ),
                );
                
                // Rafraîchir la liste des employés du chantier si l'affectation a réussi
                if (success) {
                  await chantierProvider.fetchEmployeesChantier(chantierId);
                }
              },
              child: const Text('Affecter'),
            ),
          ],
        ),
      ),
    );
  }
}

class EmployeeListItem extends StatelessWidget {
  final Employee employee;
  final int? chantierId;
  
  const EmployeeListItem({
    Key? key,
    required this.employee,
    this.chantierId,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: ListTile(
        leading: CircleAvatar(
          child: Text(employee.name.substring(0, 1).toUpperCase()),
        ),
        title: Text(employee.name),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(employee.email),
            if (employee.position != null)
              Text('Poste: ${employee.position}'),
            if (employee.department != null)
              Text('Département: ${employee.department}'),
          ],
        ),
        isThreeLine: true,
        trailing: chantierId != null
            ? ElevatedButton(
                onPressed: () {
                  _showAssignDialog(context, employee, chantierId!);
                },
                child: const Text('Affecter'),
              )
            : null,
      ),
    );
  }

  void _showAssignDialog(BuildContext context, Employee employee, int chantierId) {
    final chantierProvider = Provider.of<ChantierProvider>(context, listen: false);
    
    // Valeurs par défaut
    DateTime selectedDate = DateTime.now();
    DateTime? selectedEndDate;
    String selectedRole = 'ouvrier';
    
    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (builderContext, setDialogState) => AlertDialog(
          title: Text('Affecter ${employee.name} au chantier'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Date d\'affectation:'),
                const SizedBox(height: 8),
                InkWell(
                  onTap: () async {
                    final DateTime? picked = await showDatePicker(
                      context: builderContext,
                      initialDate: selectedDate,
                      firstDate: DateTime(2020),
                      lastDate: DateTime(2030),
                    );
                    if (picked != null && picked != selectedDate) {
                      setDialogState(() {
                        selectedDate = picked;
                        // Réinitialiser la date de fin si elle est avant la date de début
                        if (selectedEndDate != null && selectedEndDate!.isBefore(selectedDate)) {
                          selectedEndDate = null;
                        }
                      });
                    }
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '${selectedDate.day}/${selectedDate.month}/${selectedDate.year}',
                        ),
                        const Icon(Icons.calendar_today),
                      ],
                    ),
                  ),
                ),
                
                const SizedBox(height: 16),
                
                const Text('Date de fin d\'affectation (optionnelle):'),
                const SizedBox(height: 8),
                InkWell(
                  onTap: () async {
                    final DateTime? picked = await showDatePicker(
                      context: builderContext,
                      initialDate: selectedEndDate ?? selectedDate.add(const Duration(days: 1)),
                      firstDate: selectedDate.add(const Duration(days: 1)),
                      lastDate: DateTime(2030),
                    );
                    if (picked != null) {
                      setDialogState(() {
                        selectedEndDate = picked;
                      });
                    }
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          selectedEndDate != null
                              ? '${selectedEndDate!.day}/${selectedEndDate!.month}/${selectedEndDate!.year}'
                              : 'Non définie',
                        ),
                        const Icon(Icons.calendar_today),
                      ],
                    ),
                  ),
                ),
                
                const SizedBox(height: 16),
                
                const Text('Rôle sur le chantier:'),
                const SizedBox(height: 8),
                DropdownButton<String>(
                  isExpanded: true,
                  value: selectedRole,
                  items: const [
                    DropdownMenuItem<String>(
                      value: 'ouvrier',
                      child: Text('Ouvrier'),
                    ),
                    DropdownMenuItem<String>(
                      value: 'chef_equipe',
                      child: Text('Chef d\'équipe'),
                    ),
                    DropdownMenuItem<String>(
                      value: 'superviseur',
                      child: Text('Superviseur'),
                    ),
                  ],
                  onChanged: (value) {
                    if (value != null) {
                      setDialogState(() {
                        selectedRole = value;
                      });
                    }
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(ctx).pop();
              },
              child: const Text('Annuler'),
            ),
            ElevatedButton(
              onPressed: () async {
                // Formater les dates pour l'API
                final String formattedDate = 
                    '${selectedDate.year}-${selectedDate.month.toString().padLeft(2, '0')}-${selectedDate.day.toString().padLeft(2, '0')}';
                
                String? formattedEndDate;
                if (selectedEndDate != null) {
                  formattedEndDate = 
                      '${selectedEndDate!.year}-${selectedEndDate!.month.toString().padLeft(2, '0')}-${selectedEndDate!.day.toString().padLeft(2, '0')}';
                }
                
                // Appeler l'API pour affecter l'employé
                final success = await chantierProvider.assignEmployeeToChantier(
                  chantierId: chantierId,
                  userId: employee.id,
                  dateAffectation: formattedDate,
                  dateFinAffectation: formattedEndDate,
                  role: selectedRole,
                );
                
                Navigator.of(ctx).pop();
                
                // Afficher un message de confirmation
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      success
                          ? 'Employé affecté avec succès'
                          : 'Erreur lors de l\'affectation: ${chantierProvider.error}',
                    ),
                    backgroundColor: success ? Colors.green : Colors.red,
                  ),
                );
                
                // Rafraîchir la liste des employés du chantier si l'affectation a réussi
                if (success) {
                  await chantierProvider.fetchEmployeesChantier(chantierId);
                }
              },
              child: const Text('Affecter'),
            ),
          ],
        ),
      ),
    );
  }
}