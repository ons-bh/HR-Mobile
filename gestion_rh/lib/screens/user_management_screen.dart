import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../providers/auth_provider.dart';
import '../providers/user_management_provider.dart';
import '../models/user.dart';

class UserManagementScreen extends StatefulWidget {
  static const routeName = '/user-management';

  const UserManagementScreen({Key? key}) : super(key: key);

  @override
  State<UserManagementScreen> createState() => _UserManagementScreenState();
}

class _UserManagementScreenState extends State<UserManagementScreen> {
  late UserManagementProvider _userManagementProvider;

  @override
  void initState() {
    super.initState();
    // Initialiser les données au chargement de l'écran
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _userManagementProvider = Provider.of<UserManagementProvider>(context, listen: false);
      _loadUsers();
    });
  }

  Future<void> _loadUsers() async {
    await _userManagementProvider.fetchUsers();
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    
    // Vérifier si l'utilisateur est admin ou RH
    if (!authProvider.isAdmin && !authProvider.isHR) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Gestion des utilisateurs'),
        ),
        body: const Center(
          child: Text('Vous n\'avez pas les permissions nécessaires pour accéder à cette page.'),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Gestion des utilisateurs'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadUsers,
          ),
        ],
      ),
      body: _buildBody(),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // Implémenter la création d'utilisateur
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Fonctionnalité à venir')),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildBody() {
    final userManagementProvider = Provider.of<UserManagementProvider>(context);
    
    if (userManagementProvider.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (userManagementProvider.error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Erreur: ${userManagementProvider.error}',
              style: const TextStyle(color: Colors.red),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _loadUsers,
              child: const Text('Réessayer'),
            ),
          ],
        ),
      );
    }

    if (userManagementProvider.users.isEmpty) {
      return const Center(child: Text('Aucun utilisateur trouvé'));
    }

    return ListView.builder(
      itemCount: userManagementProvider.users.length,
      padding: const EdgeInsets.all(16),
      itemBuilder: (context, index) {
        final user = userManagementProvider.users[index];
        return Card(
          elevation: 2,
          margin: const EdgeInsets.only(bottom: 16),
          child: ListTile(
            leading: CircleAvatar(
              backgroundImage: user.profilePhotoUrl != null
                  ? NetworkImage(user.profilePhotoUrl!)
                  : null,
              child: user.profilePhotoUrl == null
                  ? Text(user.name.substring(0, 1).toUpperCase())
                  : null,
            ),
            title: Text(user.name),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(user.email),
                Text('Rôle: ${user.role}'),
                Row(
                  children: [
                    Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        color: user.status ? Colors.green : Colors.red,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 5),
                    Text(user.status ? 'Actif' : 'Inactif'),
                  ],
                ),
              ],
            ),
            trailing: IconButton(
              icon: const Icon(Icons.more_vert),
              onPressed: () {
                _showUserOptions(user);
              },
            ),
          ),
        );
      },
    );
  }

  void _showUserOptions(User user) {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.edit),
                title: const Text('Modifier'),
                onTap: () {
                  Navigator.pop(context);
                  // Implémenter la modification d'utilisateur
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Fonctionnalité à venir')),
                  );
                },
              ),
              ListTile(
                leading: const Icon(FontAwesomeIcons.hardHat, color: Colors.blue),
                title: const Text('Affecter à un chantier'),
                onTap: () {
                  Navigator.pop(context);
                  // Naviguer vers la sélection de chantier
                  _navigateToChantierSelection(user);
                },
              ),
              ListTile(
                leading: Icon(
                  user.status ? Icons.toggle_off : Icons.toggle_on,
                  color: user.status ? Colors.red : Colors.green,
                ),
                title: Text(
                  user.status ? 'Désactiver' : 'Activer',
                  style: TextStyle(color: user.status ? Colors.red : Colors.green),
                ),
                onTap: () {
                  Navigator.pop(context);
                  _toggleUserStatus(user);
                },
              ),
              ListTile(
                leading: const Icon(Icons.delete, color: Colors.red),
                title: const Text('Supprimer', style: TextStyle(color: Colors.red)),
                onTap: () {
                  Navigator.pop(context);
                  _confirmDeleteUser(user);
                },
              ),
            ],
          ),
        );
      },
    );
  }
  
  void _navigateToChantierSelection(User user) {
    // Naviguer vers la page de sélection de chantier en passant l'utilisateur comme argument
    Navigator.of(context).pushNamed('/chantier-selection', arguments: user);
  }

  void _toggleUserStatus(User user) {
    if (user.id == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Impossible de modifier le statut de cet utilisateur')),
      );
      return;
    }
    
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(user.status ? 'Désactiver l\'utilisateur' : 'Activer l\'utilisateur'),
          content: Text('Êtes-vous sûr de vouloir ${user.status ? 'désactiver' : 'activer'} l\'utilisateur ${user.name}?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Annuler'),
            ),
            TextButton(
              onPressed: () async {
                Navigator.pop(context);
                final userManagementProvider = Provider.of<UserManagementProvider>(context, listen: false);
                final success = await userManagementProvider.toggleUserStatus(user.id!);
                
                if (!mounted) return;
                
                if (success) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Statut de l\'utilisateur ${user.status ? 'désactivé' : 'activé'} avec succès')),
                  );
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Erreur: ${userManagementProvider.error}')),
                  );
                }
              },
              child: Text(
                user.status ? 'Désactiver' : 'Activer',
                style: TextStyle(color: user.status ? Colors.red : Colors.green),
              ),
            ),
          ],
        );
      },
    );
  }

  void _confirmDeleteUser(User user) {
    if (user.id == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Impossible de supprimer cet utilisateur')),
      );
      return;
    }
    
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Confirmer la suppression'),
          content: Text('Êtes-vous sûr de vouloir supprimer l\'utilisateur ${user.name}?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Annuler'),
            ),
            TextButton(
              onPressed: () async {
                Navigator.pop(context);
                final userManagementProvider = Provider.of<UserManagementProvider>(context, listen: false);
                final success = await userManagementProvider.deleteUser(user.id!);
                
                if (!mounted) return;
                
                if (success) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Utilisateur supprimé avec succès')),
                  );
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Erreur: ${userManagementProvider.error}')),
                  );
                }
              },
              child: const Text('Supprimer', style: TextStyle(color: Colors.red)),
            ),
          ],
        );
      },
    );
  }
}