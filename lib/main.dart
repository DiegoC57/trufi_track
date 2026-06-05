import 'package:flutter/material.dart';
import 'screens/splash_screen.dart';
import 'screens/home_screen.dart';
import 'screens/detail_screen.dart';
import 'theme/app_theme.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'screens/auth/login_screen.dart';
import 'screens/lineas/agregar_linea_screen.dart';
import 'screens/lineas/editar_linea_screen.dart';

/// Punto de entrada de la aplicación TrufiTrack.
/// Configura la navegación y el tema global.
void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  runApp(const TrufiTrackApp());
}

class TrufiTrackApp extends StatelessWidget {
  const TrufiTrackApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'TrufiTrack',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.theme,
      initialRoute: '/',
      routes: {
        '/': (context) => const SplashScreen(), //un poco mas
        '/home': (context) => const HomeScreen(),
        '/detail': (context) => const DetailScreen(),
        '/login': (context) => const LoginScreen(),
        '/lineas/agregar': (context) => const AgregarLineaScreen(),
        '/lineas/editar': (context) => const EditarLineaScreen(),
      },
    );
  }
}
