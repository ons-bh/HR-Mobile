import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/mission.dart';
import '../providers/mission_provider.dart';

class MissionForm extends StatefulWidget {
  const MissionForm({Key? key}) : super(key: key);

  @override
  State<MissionForm> createState() => _MissionFormState();
}

class _MissionFormState extends State<MissionForm> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _titreController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _lieuController = TextEditingController();
  DateTime? _dateDebut;
  DateTime? _dateFin;
  bool _isLoading = false;
  String? _dateDebutError;
  String? _dateFinError;

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    _titreController.dispose();
    _descriptionController.dispose();
    _lieuController.dispose();
    super.dispose();
  }

  /// Valide les dates sélectionnées
  bool _validateDates() {
    bool isValid = true;

    // Valider la date de début
    if (_dateDebut == null) {
      setState(() {
        _dateDebutError = 'Veuillez sélectionner une date de début';
      });
      isValid = false;
    } else {
      setState(() {
        _dateDebutError = null;
      });
    }

    // Valider la date de fin
    if (_dateFin == null) {
      setState(() {
        _dateFinError = 'Veuillez sélectionner une date de fin';
      });
      isValid = false;
    } else if (_dateDebut != null && _dateFin!.isBefore(_dateDebut!)) {
      setState(() {
        _dateFinError = 'La date de fin doit être après la date de début';
      });
      isValid = false;
    } else {
      setState(() {
        _dateFinError = null;
      });
    }

    return isValid;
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
    final DateTime lastDate = DateTime.now().add(const Duration(days: 365 * 2));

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
              onSurface: Colors.black,
            ),
            textButtonTheme: TextButtonThemeData(
              style: TextButton.styleFrom(
                foregroundColor: Theme.of(context).primaryColor,
              ),
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        if (isStartDate) {
          _dateDebut = picked;
          _dateDebutError = null;
          // Si la date de fin est avant la date de début, réinitialiser la date de fin
          if (_dateFin != null && _dateFin!.isBefore(_dateDebut!)) {
            _dateFin = null;
            _dateFinError = null;
          }
        } else {
          _dateFin = picked;
          _dateFinError = null;
        }
      });
      // Valider les dates après sélection
      _validateDates();
    }
  }

  /// Soumet le formulaire de mission
  Future<void> _submitForm() async {
    // Valider les dates avant de valider le reste du formulaire
    final areDatesValid = _validateDates();

    if (_formKey.currentState!.validate() && areDatesValid) {
      setState(() {
        _isLoading = true;
      });

      try {
        // Créer l'objet Mission
        final mission = Mission(
          titre: _titreController.text,
          description: _descriptionController.text,
          lieu: _lieuController.text,
          dateDebut: _dateDebut!,
          dateFin: _dateFin!,
        );

        // Soumettre la mission via le provider
        final result =
            await Provider.of<MissionProvider>(context, listen: false)
                .submitMission(mission);

        setState(() {
          _isLoading = false;
        });

        if (result) {
          // Afficher un message de succès
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Ordre de mission soumis avec succès'),
              backgroundColor: Colors.green,
              duration: Duration(seconds: 3),
            ),
          );

          // Retourner à l'écran précédent
          Navigator.pop(context);
        } else {
          // Afficher l'erreur
          if (!mounted) return;
          final errorMsg =
              Provider.of<MissionProvider>(context, listen: false).errorMessage;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(errorMsg ?? 'Une erreur est survenue'),
              backgroundColor: Colors.red,
              duration: const Duration(seconds: 4),
            ),
          );
        }
      } catch (e) {
        setState(() {
          _isLoading = false;
        });

        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur: ${e.toString()}'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 4),
          ),
        );
      }
    }
  }

  /// Réinitialise le formulaire
  void _resetForm() {
    setState(() {
      _titreController.clear();
      _descriptionController.clear();
      _lieuController.clear();
      _dateDebut = null;
      _dateFin = null;
      _dateDebutError = null;
      _dateFinError = null;
    });
    _formKey.currentState?.reset();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Ordre de mission'),
        backgroundColor: Theme.of(context).primaryColor,
        actions: [
          IconButton(
            onPressed: _resetForm,
            icon: const Icon(Icons.refresh),
            tooltip: 'Réinitialiser',
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Carte d'information
                Card(
                  elevation: 4,
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      children: [
                        const Icon(
                          FontAwesomeIcons.briefcase,
                          size: 48,
                          color: Colors.amber,
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'Ordre de mission',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Remplissez le formulaire ci-dessous pour soumettre un ordre de mission.',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 14),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // Titre de la mission
                TextFormField(
                  controller: _titreController,
                  decoration: const InputDecoration(
                    labelText: 'Titre de la mission',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(FontAwesomeIcons.heading),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Veuillez entrer un titre';
                    }
                    if (value.length < 3) {
                      return 'Le titre doit contenir au moins 3 caractères';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                // Description de la mission
                TextFormField(
                  controller: _descriptionController,
                  decoration: const InputDecoration(
                    labelText: 'Description',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(FontAwesomeIcons.alignLeft),
                    hintText:
                        'Décrivez l\'objectif et les détails de la mission',
                  ),
                  maxLines: 3,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Veuillez entrer une description';
                    }
                    if (value.length < 10) {
                      return 'La description doit contenir au moins 10 caractères';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                // Lieu de la mission
                TextFormField(
                  controller: _lieuController,
                  decoration: const InputDecoration(
                    labelText: 'Lieu',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(FontAwesomeIcons.locationDot),
                    hintText: 'Ville, région ou adresse',
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Veuillez entrer un lieu';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                // Date de début
                InkWell(
                  onTap: () => _selectDate(context, true),
                  child: Container(
                    decoration: BoxDecoration(
                      border: Border.all(
                        color:
                            _dateDebutError != null ? Colors.red : Colors.grey,
                        width: 1,
                      ),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: InputDecorator(
                      decoration: const InputDecoration(
                        labelText: 'Date de début',
                        border: InputBorder.none,
                        prefixIcon: Icon(FontAwesomeIcons.calendarDay),
                      ),
                      child: Text(
                        _dateDebut == null
                            ? 'Sélectionner une date de début'
                            : DateFormat('dd/MM/yyyy').format(_dateDebut!),
                        style: TextStyle(
                          color: _dateDebut == null
                              ? Colors.grey[600]
                              : Colors.black,
                        ),
                      ),
                    ),
                  ),
                ),
                if (_dateDebutError != null)
                  Padding(
                    padding: const EdgeInsets.only(left: 12.0, top: 8.0),
                    child: Text(
                      _dateDebutError!,
                      style: const TextStyle(color: Colors.red, fontSize: 12),
                    ),
                  ),
                const SizedBox(height: 16),

                // Date de fin
                InkWell(
                  onTap: () => _selectDate(context, false),
                  child: Container(
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: _dateFinError != null ? Colors.red : Colors.grey,
                        width: 1,
                      ),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: InputDecorator(
                      decoration: const InputDecoration(
                        labelText: 'Date de fin',
                        border: InputBorder.none,
                        prefixIcon: Icon(FontAwesomeIcons.calendarDay),
                      ),
                      child: Text(
                        _dateFin == null
                            ? 'Sélectionner une date de fin'
                            : DateFormat('dd/MM/yyyy').format(_dateFin!),
                        style: TextStyle(
                          color: _dateFin == null
                              ? Colors.grey[600]
                              : Colors.black,
                        ),
                      ),
                    ),
                  ),
                ),
                if (_dateFinError != null)
                  Padding(
                    padding: const EdgeInsets.only(left: 12.0, top: 8.0),
                    child: Text(
                      _dateFinError!,
                      style: const TextStyle(color: Colors.red, fontSize: 12),
                    ),
                  ),
                const SizedBox(height: 24),

                // Affichage de la durée si les deux dates sont sélectionnées
                if (_dateDebut != null && _dateFin != null)
                  Card(
                    color: Colors.blue[50],
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Row(
                        children: [
                          const Icon(FontAwesomeIcons.clock,
                              color: Colors.blue),
                          const SizedBox(width: 12),
                          Text(
                            'Durée: ${_dateFin!.difference(_dateDebut!).inDays + 1} jour(s)',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.blue,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                const SizedBox(height: 24),

                // Bouton de soumission
                ElevatedButton(
                  onPressed: _isLoading ? null : _submitForm,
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
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : const Text(
                          'Soumettre la mission',
                          style: TextStyle(
                              fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                ),
                const SizedBox(height: 16),

                // Bouton d'annulation
                OutlinedButton(
                  onPressed: _isLoading ? null : () => Navigator.pop(context),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    side: BorderSide(color: Theme.of(context).primaryColor),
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
              ],
            ),
          ),
        ),
      ),
    );
  }
}
