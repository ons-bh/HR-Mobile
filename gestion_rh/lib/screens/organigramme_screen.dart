import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/employee_hierarchy.dart';
import '../providers/organigramme_provider.dart';
import '../providers/user_provider.dart';
import '../widgets/app_drawer.dart';
import '../widgets/loading_indicator.dart';

class OrganigrammeScreen extends StatefulWidget {
  static const routeName = '/organigramme';

  const OrganigrammeScreen({Key? key}) : super(key: key);

  @override
  State<OrganigrammeScreen> createState() => _OrganigrammeScreenState();
}

class _OrganigrammeScreenState extends State<OrganigrammeScreen> {
  bool _isInit = true;
  int? _selectedSuperiorId;

  @override
  void didChangeDependencies() {
    if (_isInit) {
      Provider.of<OrganigrammeProvider>(context, listen: false).fetchOrganigramme();
      _isInit = false;
    }
    super.didChangeDependencies();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Organigramme'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              Provider.of<OrganigrammeProvider>(context, listen: false)
                  .fetchOrganigramme(superiorId: _selectedSuperiorId);
            },
          ),
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: () {
              _showFilterDialog(context);
            },
          ),
        ],
      ),
      drawer: const AppDrawer(),
      body: Consumer<OrganigrammeProvider>(
        builder: (ctx, organigrammeProvider, child) {
          if (organigrammeProvider.isLoading) {
            return const LoadingIndicator();
          }

          if (organigrammeProvider.error != null) {
            return Center(
              child: Text(
                'Erreur: ${organigrammeProvider.error}',
                style: const TextStyle(color: Colors.red),
              ),
            );
          }

          if (organigrammeProvider.organigramme.isEmpty) {
            return const Center(
              child: Text('Aucune donnée d\'organigramme disponible.'),
            );
          }

          return ListView.builder(
            itemCount: organigrammeProvider.organigramme.length,
            itemBuilder: (ctx, index) {
              final item = organigrammeProvider.organigramme[index];
              return _buildOrganigrammeItem(item);
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          _showAddRelationDialog(context);
        },
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildOrganigrammeItem(OrganigrammeItem item) {
    return Card(
      margin: const EdgeInsets.all(8.0),
      elevation: 4.0,
      child: ExpansionTile(
        title: Text(
          item.nom,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text('Rôle: ${item.role}'),
        leading: CircleAvatar(
          child: Text(item.nom.substring(0, 1).toUpperCase()),
        ),
        children: [
          if (item.employes.isEmpty)
            const Padding(
              padding: EdgeInsets.all(16.0),
              child: Text('Aucun employé sous ce supérieur.'),
            )
          else
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: item.employes.length,
              itemBuilder: (ctx, index) {
                final employee = item.employes[index];
                return ListTile(
                  leading: const Icon(Icons.person),
                  title: Text(employee.nom),
                  subtitle: employee.role != null
                      ? Text('Rôle: ${employee.role}')
                      : null,
                  trailing: IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: () {
                      _showDeleteConfirmationDialog(context, item.id, employee.id);
                    },
                  ),
                  onTap: () {
                    // Filtrer l'organigramme pour voir les subordonnés de cet employé
                    setState(() {
                      _selectedSuperiorId = employee.id;
                    });
                    Provider.of<OrganigrammeProvider>(context, listen: false)
                        .filterBySuperior(employee.id);
                  },
                );
              },
            ),
        ],
      ),
    );
  }

  void _showFilterDialog(BuildContext context) {
    final organigrammeProvider = Provider.of<OrganigrammeProvider>(context, listen: false);
    final userProvider = Provider.of<UserProvider>(context, listen: false);
    
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Filtrer l\'organigramme'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ElevatedButton(
              onPressed: () {
                Navigator.of(ctx).pop();
                setState(() {
                  _selectedSuperiorId = null;
                });
                organigrammeProvider.resetFilters();
              },
              child: const Text('Voir tout l\'organigramme'),
            ),
            const SizedBox(height: 8),
            ElevatedButton(
              onPressed: () {
                Navigator.of(ctx).pop();
                final currentUserId = userProvider.user?.id;
                if (currentUserId != null) {
                  setState(() {
                    _selectedSuperiorId = currentUserId;
                  });
                  organigrammeProvider.filterBySuperior(currentUserId);
                }
              },
              child: const Text('Voir mes subordonnés'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(ctx).pop();
            },
            child: const Text('Fermer'),
          ),
        ],
      ),
    );
  }

  void _showAddRelationDialog(BuildContext context) {
    final organigrammeProvider = Provider.of<OrganigrammeProvider>(context, listen: false);
    final userProvider = Provider.of<UserProvider>(context, listen: false);
    
    int? selectedSuperiorId;
    int? selectedEmployeeId;
    String? role;
    
    // Ici, vous devriez idéalement récupérer la liste des utilisateurs
    // Pour simplifier, nous utilisons une liste fictive
    // Dans une implémentation réelle, vous devriez utiliser un UserProvider pour obtenir la liste des utilisateurs
    
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Ajouter une relation hiérarchique'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Ici, vous devriez avoir des dropdowns pour sélectionner le supérieur et l'employé
            // Pour simplifier, nous utilisons des champs de texte
            TextField(
              decoration: const InputDecoration(labelText: 'ID du supérieur'),
              keyboardType: TextInputType.number,
              onChanged: (value) {
                selectedSuperiorId = int.tryParse(value);
              },
            ),
            TextField(
              decoration: const InputDecoration(labelText: 'ID de l\'employé'),
              keyboardType: TextInputType.number,
              onChanged: (value) {
                selectedEmployeeId = int.tryParse(value);
              },
            ),
            TextField(
              decoration: const InputDecoration(labelText: 'Rôle (optionnel)'),
              onChanged: (value) {
                role = value;
              },
            ),
          ],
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
              if (selectedSuperiorId != null && selectedEmployeeId != null) {
                Navigator.of(ctx).pop();
                final success = await organigrammeProvider.addEmployeeToSuperior(
                  superiorId: selectedSuperiorId!,
                  employeeId: selectedEmployeeId!,
                  role: role,
                );
                
                if (success) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Relation ajoutée avec succès')),
                  );
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Erreur: ${organigrammeProvider.error}')),
                  );
                }
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Veuillez sélectionner un supérieur et un employé')),
                );
              }
            },
            child: const Text('Ajouter'),
          ),
        ],
      ),
    );
  }

  void _showDeleteConfirmationDialog(BuildContext context, int superiorId, int employeeId) {
    final organigrammeProvider = Provider.of<OrganigrammeProvider>(context, listen: false);
    
    // Dans une implémentation réelle, vous devriez récupérer l'ID de la relation hiérarchique
    // Pour simplifier, nous utilisons une valeur fictive
    // Vous devriez implémenter une méthode pour obtenir l'ID de la relation à partir des IDs du supérieur et de l'employé
    int hierarchyId = 0; // Valeur fictive
    
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Confirmer la suppression'),
        content: const Text('Êtes-vous sûr de vouloir supprimer cette relation hiérarchique ?'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(ctx).pop();
            },
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () async {
              Navigator.of(ctx).pop();
              // Dans une implémentation réelle, vous devriez utiliser l'ID réel de la relation hiérarchique
              final success = await organigrammeProvider.removeHierarchyRelation(hierarchyId);
              
              if (success) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Relation supprimée avec succès')),
                );
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Erreur: ${organigrammeProvider.error}')),
                );
              }
            },
            child: const Text('Supprimer', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}