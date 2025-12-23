import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../providers/auth_provider.dart';
import '../providers/profile_provider.dart';
import '../providers/conge_provider.dart';
import '../providers/notification_provider.dart';
import 'notification_screen.dart';
import 'auth_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({Key? key}) : super(key: key);

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with TickerProviderStateMixin {
  late AnimationController _logoAnimationController;
  late AnimationController _clockAnimationController;
  late Animation<double> _logoScaleAnimation;
  late Animation<double> _logoOpacityAnimation;
  late Animation<double> _clockRotationAnimation;

  @override
  void initState() {
    super.initState();

    // Initialiser les animations
    _logoAnimationController = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );

    _clockAnimationController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    );

    _logoScaleAnimation = Tween<double>(
      begin: 0.8,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _logoAnimationController,
      curve: Curves.elasticOut,
    ));

    _logoOpacityAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _logoAnimationController,
      curve: const Interval(0.0, 0.6, curve: Curves.easeOut),
    ));

    _clockRotationAnimation = Tween<double>(
      begin: 0.0,
      end: 0.1,
    ).animate(CurvedAnimation(
      parent: _clockAnimationController,
      curve: Curves.easeInOut,
    ));

    // Démarrer les animations
    _logoAnimationController.forward();
    _clockAnimationController.repeat(reverse: true);

    // Initialiser les providers
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final profileProvider =
          Provider.of<ProfileProvider>(context, listen: false);
      final congeProvider = Provider.of<CongeProvider>(context, listen: false);
      final notificationProvider = Provider.of<NotificationProvider>(context, listen: false);

      if (authProvider.user != null && profileProvider.user == null) {
        profileProvider.initWithUser(authProvider.user!);
        profileProvider.fetchProfile();
      }

      congeProvider.fetchConges();
      notificationProvider.fetchNotifications();
    });
  }

  @override
  void dispose() {
    _logoAnimationController.dispose();
    _clockAnimationController.dispose();
    super.dispose();
  }

  // Widget pour créer le logo ordinateur avec horloge
  Widget _buildComputerLogo() {
    return AnimatedBuilder(
      animation: Listenable.merge(
          [_logoAnimationController, _clockAnimationController]),
      builder: (context, child) {
        return Transform.scale(
          scale: _logoScaleAnimation.value,
          child: Opacity(
            opacity: _logoOpacityAnimation.value,
            child: Container(
              width: 200,
              height: 200,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.15),
                borderRadius: BorderRadius.circular(25),
                border:
                    Border.all(color: Colors.white.withOpacity(0.2), width: 2),
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // Moniteur principal
                  Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Écran
                      Container(
                        width: 120,
                        height: 80,
                        decoration: BoxDecoration(
                          color: const Color(0xFF2C3E50),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                              color: const Color(0xFFECF0F1), width: 3),
                        ),
                        child: Container(
                          margin: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: const Color(0xFF34495E),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Center(
                            child: Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                                border: Border.all(
                                    color: const Color(0xFFF39C12), width: 3),
                              ),
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  // Aiguille des heures
                                  Transform.rotate(
                                    angle: 1.57, // 90 degrés
                                    child: Container(
                                      width: 2,
                                      height: 12,
                                      color: const Color(0xFF2C3E50),
                                    ),
                                  ),
                                  // Aiguille des minutes (animée)
                                  Transform.rotate(
                                    angle: 3.14 +
                                        _clockRotationAnimation
                                            .value, // 180 degrés + animation
                                    child: Container(
                                      width: 1,
                                      height: 16,
                                      color: const Color(0xFF2C3E50),
                                    ),
                                  ),
                                  // Centre de l'horloge
                                  Container(
                                    width: 4,
                                    height: 4,
                                    decoration: const BoxDecoration(
                                      color: Color(0xFF2C3E50),
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 2),
                      // Support du moniteur
                      Container(
                        width: 20,
                        height: 15,
                        decoration: BoxDecoration(
                          color: const Color(0xFFBDC3C7),
                          borderRadius: const BorderRadius.only(
                            bottomLeft: Radius.circular(8),
                            bottomRight: Radius.circular(8),
                          ),
                        ),
                      ),
                      // Base du moniteur
                      Container(
                        width: 60,
                        height: 8,
                        decoration: BoxDecoration(
                          color: const Color(0xFF95A5A6),
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ],
                  ),

                  // Clavier
                  Positioned(
                    bottom: 30,
                    left: 60,
                    child: Container(
                      width: 80,
                      height: 12,
                      decoration: BoxDecoration(
                        color: const Color(0xFFECF0F1),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(2),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: List.generate(
                              5,
                              (index) => Container(
                                    width: 6,
                                    height: 6,
                                    margin: const EdgeInsets.only(right: 2),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFBDC3C7),
                                      borderRadius: BorderRadius.circular(1),
                                    ),
                                  )),
                        ),
                      ),
                    ),
                  ),

                  // Curseur
                  Positioned(
                    top: 50,
                    right: 40,
                    child: CustomPaint(
                      size: const Size(12, 12),
                      painter: CursorPainter(),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);

    return Scaffold(
      backgroundColor: Colors.grey[300], // Gris claire
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.grey[300],
        actions: [
          Consumer<NotificationProvider>(
            builder: (context, notificationProvider, child) {
              return Stack(
                alignment: Alignment.center,
                children: [
                  IconButton(
                    icon: const Icon(Icons.notifications, color: Colors.black54),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) => const NotificationScreen()),
                      );
                    },
                  ),
                  if (notificationProvider.unreadCount > 0)
                    Positioned(
                      right: 8,
                      top: 8,
                      child: Container(
                        padding: const EdgeInsets.all(2),
                        decoration: BoxDecoration(
                          color: Colors.red,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        constraints: const BoxConstraints(
                          minWidth: 16,
                          minHeight: 16,
                        ),
                        child: Text(
                          '${notificationProvider.unreadCount}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
          IconButton(
            icon: const FaIcon(
              FontAwesomeIcons.rightFromBracket,
              color: Colors.black54,
              size: 20,
            ),
            onPressed: () async {
              await authProvider.logout();
              if (mounted) {
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute(builder: (_) => const AuthPage()),
                );
              }
            },
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(40.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Logo ordinateur avec horloge
                _buildComputerLogo(),

                const SizedBox(height: 60),

                // Titre principal
                FadeTransition(
                  opacity: _logoOpacityAnimation,
                  child: const Text(
                    'Système de Pointage',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),

                const SizedBox(height: 16),

                // Sous-titre
                FadeTransition(
                  opacity: _logoOpacityAnimation,
                  child: Text(
                    'Gestion des présences\nPointage intelligent et sécurisé',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey[700],
                      height: 1.5,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),

                const SizedBox(height: 60),

                // Bouton principal
                FadeTransition(
                  opacity: _logoOpacityAnimation,
                  child: ElevatedButton(
                    onPressed: () {
                      _startPointing();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: Colors.grey[700],
                      elevation: 6,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 40, vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(50),
                      ),
                    ),
                    child: const Text(
                      'Commencer le pointage',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),

      // Boutons flottants
      floatingActionButton: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          FloatingActionButton(
            heroTag: "settings",
            mini: true,
            backgroundColor: Colors.white,
            foregroundColor: Colors.grey[700],
            onPressed: () {
              _showSettings();
            },
            child: const FaIcon(FontAwesomeIcons.gear, size: 20),
          ),
          const SizedBox(height: 10),
          FloatingActionButton(
            heroTag: "profile",
            mini: true,
            backgroundColor: Colors.white,
            foregroundColor: Colors.grey[700],
            onPressed: () {
              _showProfile();
            },
            child: const FaIcon(FontAwesomeIcons.user, size: 20),
          ),
        ],
      ),
    );
  }

  void _startPointing() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Démarrage du système de pointage...'),
        backgroundColor: Colors.green,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(25),
        ),
        duration: const Duration(seconds: 2),
      ),
    );

    // Ici vous pouvez ajouter la navigation vers votre page de pointage
    Future.delayed(const Duration(seconds: 2), () {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Pointage'),
          content: const Text('Ouvrir le système de pointage?'),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Annuler'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                // TODO: Naviguer vers la page de pointage
                print('Navigation vers le pointage...');
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.grey[600],
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: const Text('Confirmer',
                  style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      );
    });
  }

  void _showSettings() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Paramètres'),
        content: const Text('Configuration du système'),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(15),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Fermer'),
          ),
        ],
      ),
    );
  }

  void _showProfile() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Profil'),
        content: const Text('Informations utilisateur'),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(15),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Fermer'),
          ),
        ],
      ),
    );
  }
}

// Painter personnalisé pour dessiner le curseur
class CursorPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(0, size.height)
      ..lineTo(size.width * 0.4, size.height * 0.7)
      ..lineTo(size.width * 0.7, size.width * 0.7)
      ..close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
