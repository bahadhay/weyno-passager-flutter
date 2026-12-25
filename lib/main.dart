import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'firebase_options.dart';
import 'views/data/constants.dart';
import 'views/pages/splash_page.dart';

/// Point d'entrée de l'application Weyno Passager.
Future<void> main() async {
  // Initialisation de Firebase avant de lancer l'application (TP6)
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Weyno Passager',
      debugShowCheckedModeBanner: false,
      // Thème Material 3 clair, couleur principale bleu Weyno
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: KColors.primary, primary: KColors.primary),
        scaffoldBackgroundColor: KColors.background,
        fontFamily: 'Roboto',
      ),
      home: const SplashPage(),
    );
  }
}
