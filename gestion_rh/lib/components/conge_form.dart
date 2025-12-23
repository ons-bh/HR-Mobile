import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:intl/intl.dart';
import 'package:intl/date_symbol_data_local.dart'; // Pour la localisation des dates
import '../models/conge.dart';
import '../services/conge_service.dart';

class CongeForm extends StatefulWidget {
  const CongeForm({Key? key}) : super(key: key);

  @override
  State<CongeForm> createState() => _CongeFormState();
}

class _CongeFormState extends State<CongeForm> {
  final _formKey = GlobalKey<FormState>();
  // Suppression du _typeController inutilisé
  DateTime? _dateDebut;
  DateTime? _dateFin;
  int _nbJours = 0;
  bool _isLoading = false;
  final LeaveService _leaveService = LeaveService();

  // Liste des types de congés disponibles
  final List<String> _typeConges = [
    'Congé annuel',
    'Congé maladie',
    'Congé maternité',
    'Congé paternité',
    'Congé sans solde',
    'Autre'
  ];

  String? _selectedType;

  @override
  void initState() {
    super.initState();
    // Initialisation de la locale française pour les dates
    initializeDateFormatting('fr_FR', null);
  }

  // La méthode dispose a été supprimée car elle n'est plus nécessaire

  /// Calcul du nombre de jours ouvrables entre deux dates
  /// Ne compte que les jours de semaine (lundi à vendredi)
  /// Exclut les weekends du calcul
  void _calculateDays() {
    if (_dateDebut != null && _dateFin != null) {
      // S'assurer que la date de fin n'est pas avant la date de début
      if (_dateFin!.isBefore(_dateDebut!)) {
        setState(() {
          _nbJours = 0;
        });
        return;
      }

      int days = 0;
      // Créer des copies des dates pour ne pas modifier les originales
      DateTime currentDate =
          DateTime(_dateDebut!.year, _dateDebut!.month, _dateDebut!.day);
      DateTime endDate =
          DateTime(_dateFin!.year, _dateFin!.month, _dateFin!.day, 23, 59, 59);

      while (currentDate.isBefore(endDate) ||
          currentDate.isAtSameMomentAs(endDate)) {
        // En Dart, weekday va de 1 (lundi) à 7 (dimanche)
        if (currentDate.weekday < 6) {
          // Jours 1-5 sont lundi à vendredi
          // TODO: Ajouter la gestion des jours fériés si nécessaire
          days++;
        }
        currentDate = currentDate.add(const Duration(days: 1));
      }

      setState(() {
        _nbJours = days;
      });
    } else {
      setState(() {
        _nbJours = 0;
      });
    }
  }

  /// Affiche un sélecteur de date et met à jour la date de début ou de fin
  ///
  /// [context] Le contexte de construction
  /// [isStartDate] True pour la date de début, False pour la date de fin
  Future<void> _selectDate(BuildContext context, bool isStartDate) async {
    // Déterminer la date initiale à afficher dans le sélecteur
    final DateTime initialDate = isStartDate
        ? (_dateDebut ?? DateTime.now())
        : (_dateFin ?? _dateDebut ?? DateTime.now());

    // Déterminer la première date sélectionnable
    // Pour la date de début: aujourd'hui
    // Pour la date de fin: la date de début ou aujourd'hui si la date de début n'est pas définie
    final DateTime firstDate =
        isStartDate ? DateTime.now() : (_dateDebut ?? DateTime.now());

    // La dernière date sélectionnable est fixée à deux ans à partir d'aujourd'hui
    final DateTime lastDate = DateTime(DateTime.now().year + 2);

    // Afficher le sélecteur de date
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: firstDate,
      lastDate: lastDate,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: Theme.of(context).primaryColor,
              onPrimary: Colors.white,
              onSurface: Theme.of(context).primaryColor,
            ),
          ),
          child: child!,
        );
      },
    );

    // Mettre à jour l'état si une date a été sélectionnée
    if (picked != null) {
      setState(() {
        if (isStartDate) {
          _dateDebut = picked;
          // Réinitialiser la date de fin si elle est avant la nouvelle date de début
          if (_dateFin != null && _dateFin!.isBefore(_dateDebut!)) {
            _dateFin = null;
            // Informer l'utilisateur que la date de fin a été réinitialisée
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text(
                    'La date de fin a été réinitialisée car elle était antérieure à la nouvelle date de début'),
                duration: Duration(seconds: 3),
              ),
            );
          }
        } else {
          _dateFin = picked;
        }
        _calculateDays();
      });
    }
  }

  Future<void> _submitLeaveRequest() async {
    // Validation du formulaire
    if (!_formKey.currentState!.validate()) return;

    // Vérification du type de congé
    if (_selectedType == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Veuillez sélectionner un type de congé'),
          backgroundColor: Colors.red,
          duration: Duration(seconds: 3),
        ),
      );
      return;
    }

    // Vérification des dates
    if (_dateDebut == null || _dateFin == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Veuillez sélectionner les dates de début et de fin'),
          backgroundColor: Colors.red,
          duration: Duration(seconds: 3),
        ),
      );
      return;
    }

    // Vérification du nombre de jours
    if (_nbJours <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Le nombre de jours doit être supérieur à 0'),
          backgroundColor: Colors.red,
          duration: Duration(seconds: 3),
        ),
      );
      return;
    }

    // Activation de l'indicateur de chargement
    setState(() {
      _isLoading = true;
    });

    // Vérification de la connexion au serveur
    try {
      final isConnected = await _leaveService.checkServerConnection();
      if (!isConnected) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
                'Impossible de se connecter au serveur. Veuillez vérifier votre connexion internet et que le serveur est en cours d\'exécution.'),
            backgroundColor: Colors.red,
            duration: Duration(seconds: 5),
          ),
        );
        setState(() {
          _isLoading = false;
        });
        return;
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erreur de connexion: ${e.toString()}'),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 5),
        ),
      );
      setState(() {
        _isLoading = false;
      });
      return;
    }

    // Création de l'objet congé
    final conge = Conge(
      type: _selectedType!,
      dateDebut: _dateDebut!,
      dateFin: _dateFin!,
      nbJours: _nbJours,
    );

    try {
      // Envoi de la demande au serveur
      final result = await _leaveService.submitLeaveRequest(conge);

      if (!mounted) return;

      // Traitement du résultat
      if (result) {
        // Affichage du message de succès
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Demande de congé soumise avec succès'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 3),
          ),
        );

        // Réinitialisation du formulaire
        _formKey.currentState!.reset();
        setState(() {
          _selectedType = null;
          _dateDebut = null;
          _dateFin = null;
          _nbJours = 0;
        });
      }
    } catch (e) {
      if (!mounted) return;

      // Traitement des erreurs
      String errorMessage = e.toString();
      // Supprimer le préfixe "Exception: " si présent
      if (errorMessage.startsWith('Exception: ')) {
        errorMessage = errorMessage.substring('Exception: '.length);
      }

      // Affichage du message d'erreur
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(errorMessage),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 5),
        ),
      );
    } finally {
      // Désactivation de l'indicateur de chargement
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
        title: const Text('Demande de congé',
            style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        foregroundColor: Theme.of(context).primaryColor,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // En-tête du formulaire avec icône explicative
                    Row(
                      children: [
                        FaIcon(FontAwesomeIcons.calendarDays,
                            size: 18, color: Theme.of(context).primaryColor),
                        const SizedBox(width: 8),
                        Text(
                          'Informations de congé',
                          style:
                              Theme.of(context).textTheme.titleLarge?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: Theme.of(context).primaryColor,
                                  ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // Type de congé (dropdown) avec validation améliorée
                    DropdownButtonFormField<String>(
                      decoration: const InputDecoration(
                        labelText: 'Type de congé',
                        prefixIcon: FaIcon(FontAwesomeIcons.list, size: 18),
                        border: OutlineInputBorder(),
                        contentPadding:
                            EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                        hintText: 'Sélectionnez un type de congé',
                      ),
                      value: _selectedType,
                      hint: const Text('Sélectionnez un type de congé'),
                      isExpanded: true, // Pour éviter le débordement du texte
                      items: _typeConges.map((String type) {
                        return DropdownMenuItem<String>(
                          value: type,
                          child: Text(type),
                        );
                      }).toList(),
                      onChanged: (String? newValue) {
                        setState(() {
                          _selectedType = newValue;
                        });
                      },
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Veuillez sélectionner un type de congé';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),

                    // Date de début avec format amélioré
                    InkWell(
                      onTap: () => _selectDate(context, true),
                      child: InputDecorator(
                        decoration: const InputDecoration(
                          labelText: 'Date de début',
                          prefixIcon:
                              FaIcon(FontAwesomeIcons.calendarPlus, size: 18),
                          border: OutlineInputBorder(),
                          contentPadding: EdgeInsets.symmetric(
                              horizontal: 16, vertical: 16),
                          hintText: 'Sélectionner une date',
                        ),
                        child: Text(
                          _dateDebut == null
                              ? 'Sélectionner une date'
                              : DateFormat('EEEE dd MMMM yyyy', 'fr_FR')
                                  .format(_dateDebut!),
                          style: TextStyle(
                            color: _dateDebut != null
                                ? Colors.black
                                : Colors.grey[600],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Date de fin avec validation conditionnelle
                    InkWell(
                      onTap: _dateDebut == null
                          ? () {
                              // Afficher un message si la date de début n'est pas sélectionnée
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                      'Veuillez d\'abord sélectionner une date de début'),
                                  duration: Duration(seconds: 2),
                                ),
                              );
                            }
                          : () => _selectDate(context, false),
                      child: InputDecorator(
                        decoration: InputDecoration(
                          labelText: 'Date de fin',
                          prefixIcon: const FaIcon(
                              FontAwesomeIcons.calendarMinus,
                              size: 18),
                          border: const OutlineInputBorder(),
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 16),
                          hintText: 'Sélectionner une date',
                          // Griser le champ si la date de début n'est pas sélectionnée
                          enabled: _dateDebut != null,
                        ),
                        child: Text(
                          _dateFin == null
                              ? 'Sélectionner une date'
                              : DateFormat('EEEE dd MMMM yyyy', 'fr_FR')
                                  .format(_dateFin!),
                          style: TextStyle(
                            color: _dateFin != null
                                ? Colors.black
                                : Colors.grey[600],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Nombre de jours (calculé automatiquement) avec style amélioré
                    InputDecorator(
                      decoration: const InputDecoration(
                        labelText: 'Nombre de jours',
                        prefixIcon:
                            FaIcon(FontAwesomeIcons.calculator, size: 18),
                        border: OutlineInputBorder(),
                        contentPadding:
                            EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                      ),
                      child: Text(
                        '$_nbJours jour${_nbJours > 1 ? 's' : ''} ouvrable${_nbJours > 1 ? 's' : ''}',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: _nbJours > 0
                              ? Theme.of(context).primaryColor
                              : Colors.grey[600],
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Bouton de soumission avec indicateur de chargement
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _isLoading ? null : _submitLeaveRequest,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Theme.of(context).primaryColor,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          disabledBackgroundColor: Colors.grey[300],
                        ),
                        child: _isLoading
                            ? const SizedBox(
                                width: 24,
                                height: 24,
                                child: CircularProgressIndicator(
                                    color: Colors.white, strokeWidth: 2),
                              )
                            : const Row(
                                mainAxisSize: MainAxisSize.min,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  FaIcon(FontAwesomeIcons.paperPlane, size: 16),
                                  SizedBox(width: 8),
                                  Text(
                                    'Soumettre la demande',
                                    style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold),
                                  ),
                                ],
                              ),
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Bouton d'annulation avec la même largeur que le bouton principal
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton(
                        onPressed:
                            _isLoading ? null : () => Navigator.pop(context),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          side:
                              BorderSide(color: Theme.of(context).primaryColor),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        child: Text(
                          'Retour',
                          style: TextStyle(
                            color: Theme.of(context).primaryColor,
                            fontSize: 16,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
