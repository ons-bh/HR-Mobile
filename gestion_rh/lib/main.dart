import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'screens/auth_page.dart';
import 'providers/auth_provider.dart';
import 'providers/profile_provider.dart';
import 'providers/conge_provider.dart';
import 'providers/avance_provider.dart';
import 'providers/mission_provider.dart';
import 'providers/chantier_provider.dart';
import 'providers/organigramme_provider.dart';
import 'providers/user_management_provider.dart';
import 'providers/user_chantier_provider.dart';
import 'providers/employee_provider.dart';
import 'providers/notification_provider.dart';
import 'components/conge_form.dart';
import 'components/avance_form.dart';
import 'components/mission_form.dart';
import 'screens/organigramme_screen.dart';
import 'screens/user_management_screen.dart';
import 'screens/chantier_selection_screen.dart';
import 'models/user.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
    ),
  );

  // Initialiser les données de localisation pour les dates
  await initializeDateFormatting('fr_FR', null);

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => ProfileProvider()),
        ChangeNotifierProvider(create: (_) => CongeProvider()),
        ChangeNotifierProvider(create: (_) => AvanceProvider()),
        ChangeNotifierProvider(create: (_) => MissionProvider()),
        ChangeNotifierProvider(create: (_) => ChantierProvider()),
        ChangeNotifierProvider(create: (_) => OrganigrammeProvider()),
        ChangeNotifierProvider(create: (_) => UserManagementProvider()),
        ChangeNotifierProvider(create: (_) => UserChantierProvider()),
        ChangeNotifierProvider(create: (_) => EmployeeProvider()),
        ChangeNotifierProvider(create: (_) => NotificationProvider()),
      ],
      child: MaterialApp(
        title: 'gestion RH App',
        debugShowCheckedModeBanner: false,
        routes: {
          '/conge-form': (context) => const CongeForm(),
          '/avance-form': (context) => const AvanceForm(),
          '/mission-form': (context) => const MissionForm(),
          '/organigramme': (context) => const OrganigrammeScreen(),
          '/user-management': (context) => const UserManagementScreen(),
          '/chantier-selection': (context) {
            final user = ModalRoute.of(context)!.settings.arguments as User;
            return ChantierSelectionScreen(user: user);
          },
        },
        theme: ThemeData(
          primaryColor: const Color.fromARGB(255, 146, 152, 193),
          colorScheme: ColorScheme.fromSeed(
            seedColor: Colors.indigo.shade700,
            primary: Colors.indigo.shade700,
            secondary: Colors.indigo.shade400,
            surface: Colors.white,
            background: Colors.grey.shade50,
            error: Colors.red.shade700,
          ),
          scaffoldBackgroundColor: Colors.white,
          fontFamily: 'Poppins',
          textTheme: TextTheme(
            displayLarge: TextStyle(
                color: Colors.grey.shade900, fontWeight: FontWeight.bold),
            displayMedium: TextStyle(
                color: Colors.grey.shade900, fontWeight: FontWeight.bold),
            displaySmall: TextStyle(
                color: Colors.grey.shade900, fontWeight: FontWeight.bold),
            headlineMedium: TextStyle(
                color: Colors.grey.shade900, fontWeight: FontWeight.bold),
            headlineSmall: TextStyle(
                color: Colors.grey.shade900, fontWeight: FontWeight.w600),
            titleLarge: TextStyle(
                color: Colors.grey.shade900, fontWeight: FontWeight.w600),
            bodyLarge: TextStyle(color: Colors.grey.shade800),
            bodyMedium: TextStyle(color: Colors.grey.shade800),
          ),
          inputDecorationTheme: InputDecorationTheme(
            filled: true,
            fillColor: Colors.grey.shade50,
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey.shade200),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey.shade200),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.indigo.shade400, width: 2),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.red.shade400),
            ),
            labelStyle: TextStyle(color: Colors.grey.shade700),
            hintStyle: TextStyle(color: Colors.grey.shade500),
          ),
          elevatedButtonTheme: ElevatedButtonThemeData(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.indigo.shade700,
              foregroundColor: Colors.white,
              elevation: 0,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
              textStyle:
                  const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
          ),
          textButtonTheme: TextButtonThemeData(
            style: TextButton.styleFrom(
              foregroundColor: Colors.indigo.shade700,
              textStyle: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          outlinedButtonTheme: OutlinedButtonThemeData(
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.indigo.shade700,
              side: BorderSide(color: Colors.indigo.shade700),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
          ),
          checkboxTheme: CheckboxThemeData(
            fillColor: MaterialStateProperty.resolveWith<Color>(
              (Set<MaterialState> states) {
                if (states.contains(MaterialState.disabled)) {
                  return Colors.grey.shade400;
                }
                if (states.contains(MaterialState.selected)) {
                  return Colors.indigo.shade700;
                }
                return Colors.grey.shade200;
              },
            ),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
          ),
          appBarTheme: AppBarTheme(
            backgroundColor: Colors.white,
            foregroundColor: Colors.grey.shade900,
            elevation: 0,
            centerTitle: false,
            titleTextStyle: TextStyle(
              color: Colors.grey.shade900,
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
            iconTheme: IconThemeData(color: Colors.grey.shade900),
          ),
          cardTheme: CardTheme(
            color: Colors.white,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(color: Colors.grey.shade200),
            ),
          ),
          dividerTheme: DividerThemeData(
            color: Colors.grey.shade200,
            thickness: 1,
            space: 24,
          ),
          useMaterial3: true,
        ),
        home: const AuthPage(),
      ),
    );
  }
}
