import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../providers/auth_provider.dart';
import '../providers/profile_provider.dart';
import '../models/user_details.dart';
import 'edit_profile_page.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({Key? key}) : super(key: key);

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();
  final _cityController = TextEditingController();
  final _countryController = TextEditingController();
  final _postalCodeController = TextEditingController();
  final _positionController = TextEditingController();
  final _departmentController = TextEditingController();
  final _bioController = TextEditingController();

  DateTime? _birthDate;
  DateTime? _hireDate;
  File? _imageFile;
  bool _isEditing = false;

  @override
  void initState() {
    super.initState();
    // Charger le profil au démarrage
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadProfile();
    });
  }

  Future<void> _loadProfile() async {
    final profileProvider =
        Provider.of<ProfileProvider>(context, listen: false);
    final authProvider = Provider.of<AuthProvider>(context, listen: false);

    // Si l'utilisateur est déjà chargé dans le profileProvider, utiliser ces données
    if (profileProvider.user != null) {
      _populateFields(profileProvider.user!);
    }
    // Sinon, initialiser avec les données de l'authProvider et récupérer le profil complet
    else if (authProvider.user != null) {
      profileProvider.initWithUser(authProvider.user!);
      await profileProvider.fetchProfile();
      if (profileProvider.user != null) {
        _populateFields(profileProvider.user!);
      }
    }
  }

  void _populateFields(user) {
    _nameController.text = user.name ?? '';
    _emailController.text = user.email ?? '';

    if (user.details != null) {
      final details = user.details!;
      _phoneController.text = details.phoneNumber ?? '';
      _addressController.text = details.address ?? '';

      _positionController.text = details.position ?? '';
    }
  }

  Future<void> _pickImage() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);

    if (image != null) {
      setState(() {
        _imageFile = File(image.path);
      });

      // Uploader l'image immédiatement
      final profileProvider =
          Provider.of<ProfileProvider>(context, listen: false);
      final result = await profileProvider.updateProfilePhoto(_imageFile!);

      if (!result) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text(profileProvider.errorMessage ??
                  'Erreur lors du téléchargement de la photo')),
        );
      }
    }
  }

  Future<void> _selectDate(BuildContext context, bool isBirthDate) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: isBirthDate
          ? (_birthDate ?? DateTime.now())
          : (_hireDate ?? DateTime.now()),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: Theme.of(context).primaryColor,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        if (isBirthDate) {
          _birthDate = picked;
        } else {
          _hireDate = picked;
        }
      });
    }
  }

  Future<void> _saveProfile() async {
    if (_formKey.currentState!.validate()) {
      final profileProvider =
          Provider.of<ProfileProvider>(context, listen: false);

      final profileData = {
        'name': _nameController.text,
        'email': _emailController.text,
        'phone_number': _phoneController.text,
        'address': _addressController.text,
        'position': _positionController.text,
      };

      final result = await profileProvider.updateProfile(profileData);

      if (result) {
        setState(() {
          _isEditing = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Profil mis à jour avec succès')),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text(profileProvider.errorMessage ??
                  'Erreur lors de la mise à jour du profil')),
        );
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _positionController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ProfileProvider>(
      builder: (context, profileProvider, _) {
        final user = profileProvider.user;
        final isLoading = profileProvider.isLoading;

        if (isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        if (user == null) {
          return const Center(
              child: Text('Aucune information de profil disponible'));
        }

        return Scaffold(
          appBar: AppBar(
            title: const Text('Mon Profil',
                style: TextStyle(fontWeight: FontWeight.bold)),
            centerTitle: true,
            elevation: 0,
            backgroundColor: Theme.of(context).scaffoldBackgroundColor,
            foregroundColor: Theme.of(context).primaryColor,

            actions: [
              if (!_isEditing)
                IconButton(
                  icon: const FaIcon(FontAwesomeIcons.penToSquare),
                  onPressed: () {
                    setState(() {
                      _isEditing = true;
                    });
                  },
                )
              else
                IconButton(
                  icon: const FaIcon(FontAwesomeIcons.floppyDisk),
                  onPressed: _saveProfile,
                ),
              IconButton(
                icon: const FaIcon(FontAwesomeIcons.userGear),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (context) => const EditProfilePage()),
                  ).then((_) {
                    // Rafraîchir les données du profil après retour de la page d'édition
                    _loadProfile();
                  });
                },
              ),
            ],
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Photo de profil avec effet d'ombre
                  Center(
                    child: Stack(
                      children: [
                        Container(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.2),
                                spreadRadius: 2,
                                blurRadius: 10,
                                offset: const Offset(0, 5),
                              ),
                            ],
                          ),
                          child: CircleAvatar(
                            radius: 60,
                            backgroundColor: Colors.white,
                            backgroundImage: user.profilePhotoUrl != null
                                ? NetworkImage(user.profilePhotoUrl!)
                                : null,
                            child: user.profilePhotoUrl == null
                                ? const FaIcon(FontAwesomeIcons.userLarge,
                                    size: 50, color: Colors.grey)
                                : null,
                          ),
                        ),
                        if (_isEditing)
                          Positioned(
                            bottom: 0,
                            right: 0,
                            child: CircleAvatar(
                              backgroundColor: Theme.of(context).primaryColor,
                              radius: 20,
                              child: IconButton(
                                icon: const FaIcon(FontAwesomeIcons.camera,
                                    color: Colors.white, size: 16),
                                onPressed: _pickImage,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Informations personnelles avec icône
                  Row(
                    children: [
                      FaIcon(FontAwesomeIcons.userTag,
                          size: 18, color: Theme.of(context).primaryColor),
                      const SizedBox(width: 8),
                      Text(
                        'Informations personnelles',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: Theme.of(context).primaryColor,
                            ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  TextFormField(
                    controller: _nameController,
                    decoration: const InputDecoration(
                      labelText: 'Nom complet',
                      prefixIcon: FaIcon(FontAwesomeIcons.user, size: 18),
                    ),
                    enabled: _isEditing,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Veuillez entrer votre nom';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),

                  TextFormField(
                    controller: _emailController,
                    decoration: const InputDecoration(
                      labelText: 'Email',
                      prefixIcon: FaIcon(FontAwesomeIcons.envelope, size: 18),
                    ),
                    enabled: _isEditing,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Veuillez entrer votre email';
                      }
                      if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$')
                          .hasMatch(value)) {
                        return 'Veuillez entrer un email valide';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),

                  TextFormField(
                    controller: _phoneController,
                    decoration: const InputDecoration(
                      labelText: 'Téléphone',
                      prefixIcon: FaIcon(FontAwesomeIcons.phone, size: 18),
                    ),
                    enabled: _isEditing,
                  ),
                  const SizedBox(height: 16),

                  // Adresse avec icône
                  Row(
                    children: [
                      FaIcon(FontAwesomeIcons.locationDot,
                          size: 18, color: Theme.of(context).primaryColor),
                      const SizedBox(width: 8),
                      Text(
                        'Adresse',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: Theme.of(context).primaryColor,
                            ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  TextFormField(
                    controller: _addressController,
                    decoration: const InputDecoration(
                      labelText: 'Adresse',
                      prefixIcon: FaIcon(FontAwesomeIcons.house, size: 18),
                    ),
                    enabled: _isEditing,
                  ),
                  const SizedBox(height: 16),

                  // Informations professionnelles avec icône
                  Row(
                    children: [
                      FaIcon(FontAwesomeIcons.briefcase,
                          size: 18, color: Theme.of(context).primaryColor),
                      const SizedBox(width: 8),
                      Text(
                        'Informations professionnelles',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: Theme.of(context).primaryColor,
                            ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  TextFormField(
                    controller: _positionController,
                    decoration: const InputDecoration(
                      labelText: 'Poste',
                      prefixIcon: FaIcon(FontAwesomeIcons.userTie, size: 18),
                    ),
                    enabled: _isEditing,
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
