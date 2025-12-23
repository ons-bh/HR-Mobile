import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/avance.dart';
import '../providers/avance_provider.dart';

class AvanceForm extends StatefulWidget {
  const AvanceForm({Key? key}) : super(key: key);

  @override
  State<AvanceForm> createState() => _AvanceFormState();
}

class _AvanceFormState extends State<AvanceForm> {
  final _formKey = GlobalKey<FormState>();
  DateTime? _date;
  double _montant = 0.0;
  bool _isLoading = false;
  String? _dateError; // Pour gérer l'erreur de validation de date

  // Liste des types d'avances disponibles
  final List<String> _typeAvances = [
    'Avance salaire',
    'Frais mission',
    'Urgence',
    'Autre'
  ];

  String? _selectedType;
  final TextEditingController _montantController = TextEditingController();

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    _montantController.dispose();
    super.dispose();
  }

  /// Valide la date sélectionnée
  bool _validateDate() {
    if (_date == null) {
      setState(() {
        _dateError = 'Veuillez sélectionner une date';
      });
      return false;
    }

    // Vérifier que la date n'est pas dans le passé (sauf aujourd'hui)
    final today = DateTime.now();
    final selectedDate = DateTime(_date!.year, _date!.month, _date!.day);
    final todayDate = DateTime(today.year, today.month, today.day);

    if (selectedDate.isBefore(todayDate)) {
      setState(() {
        _dateError = 'La date ne peut pas être antérieure à aujourd\'hui';
      });
      return false;
    }

    setState(() {
      _dateError = null;
    });
    return true;
  }

  /// Affiche un sélecteur de date et met à jour la date
  Future<void> _selectDate(BuildContext context) async {
    final DateTime initialDate = _date ?? DateTime.now();

    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime.now(), // Empêcher la sélection de dates passées
      lastDate: DateTime.now().add(const Duration(days: 365)),
      // Retirer locale: const Locale('fr', 'FR'), pour éviter l'erreur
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

    if (picked != null && picked != _date) {
      setState(() {
        _date = picked;
        _dateError =
            null; // Réinitialiser l'erreur quand une date est sélectionnée
      });
      // Valider immédiatement après la sélection
      _validateDate();
    }
  }

  /// Soumet le formulaire de demande d'avance
  Future<void> _submitForm() async {
    // Valider la date avant de valider le reste du formulaire
    final isDateValid = _validateDate();

    if (_formKey.currentState!.validate() && isDateValid) {
      setState(() {
        _isLoading = true;
      });

      try {
        // Créer l'objet Avance
        final avance = Avance(
          type: _selectedType!,
          date: _date!,
          montant: _montant,
        );

        // Soumettre la demande via le provider
        final result = await Provider.of<AvanceProvider>(context, listen: false)
            .submitAvanceRequest(avance);

        setState(() {
          _isLoading = false;
        });

        if (result) {
          // Afficher un message de succès
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Demande d\'avance soumise avec succès'),
              backgroundColor: Colors.green,
              duration: Duration(seconds: 3),
            ),
          );

          // Retourner à la liste des avances
          Navigator.pop(context);
        } else {
          // Afficher l'erreur
          if (!mounted) return;
          final errorMsg =
              Provider.of<AvanceProvider>(context, listen: false).errorMessage;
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
      _selectedType = null;
      _date = null;
      _montant = 0.0;
      _dateError = null;
      _montantController.clear();
    });
    _formKey.currentState?.reset();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Demande d\'avance'),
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
                          FontAwesomeIcons.moneyBill,
                          size: 48,
                          color: Colors.green,
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'Demande d\'avance',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Remplissez le formulaire ci-dessous pour soumettre une demande d\'avance.',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 14),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // Type d'avance
                DropdownButtonFormField<String>(
                  decoration: const InputDecoration(
                    labelText: 'Type d\'avance',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(FontAwesomeIcons.list),
                  ),
                  value: _selectedType,
                  items: _typeAvances.map((String type) {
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
                      return 'Veuillez sélectionner un type d\'avance';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                // Date de l'avance
                InkWell(
                  onTap: () => _selectDate(context),
                  child: Container(
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: _dateError != null ? Colors.red : Colors.grey,
                        width: 1,
                      ),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: InputDecorator(
                      decoration: InputDecoration(
                        labelText: 'Date',
                        border: InputBorder.none,
                        prefixIcon: const Icon(FontAwesomeIcons.calendar),
                        errorText: null, // Géré manuellement
                      ),
                      child: Text(
                        _date == null
                            ? 'Sélectionner une date'
                            : DateFormat('dd/MM/yyyy').format(_date!),
                        style: TextStyle(
                          color:
                              _date == null ? Colors.grey[600] : Colors.black,
                        ),
                      ),
                    ),
                  ),
                ),
                if (_dateError != null)
                  Padding(
                    padding: const EdgeInsets.only(left: 12.0, top: 8.0),
                    child: Text(
                      _dateError!,
                      style: const TextStyle(color: Colors.red, fontSize: 12),
                    ),
                  ),
                const SizedBox(height: 16),

                // Montant
                TextFormField(
                  controller: _montantController,
                  decoration: const InputDecoration(
                    labelText: 'Montant',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(FontAwesomeIcons.moneyBillWave),
                    suffixText: 'DH',
                  ),
                  keyboardType: TextInputType.numberWithOptions(decimal: true),
                  onChanged: (value) {
                    if (value.isNotEmpty) {
                      setState(() {
                        _montant =
                            double.tryParse(value.replaceAll(',', '.')) ?? 0.0;
                      });
                    }
                  },
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Veuillez entrer un montant';
                    }
                    final montant = double.tryParse(value.replaceAll(',', '.'));
                    if (montant == null) {
                      return 'Veuillez entrer un montant valide';
                    }
                    if (montant <= 0) {
                      return 'Le montant doit être supérieur à 0';
                    }
                    if (montant > 50000) {
                      // Exemple de limite maximale
                      return 'Le montant ne peut pas dépasser 50,000 DH';
                    }
                    return null;
                  },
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
                          'Soumettre la demande',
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
