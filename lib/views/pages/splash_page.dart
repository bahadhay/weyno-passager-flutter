import 'package:flutter/material.dart';

import '../../services/firestore_service.dart';
import '../data/constants.dart';
import '../data/notifiers.dart';
import '../widget_tree.dart';
import 'login_page.dart';

/// Écran 1 — Splash : logo + slogan pendant 2 secondes,
/// puis Connexion (personne de connecté) ou Tableau de bord (session déjà ouverte).
class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  @override
  void initState() {
    super.initState();
    _demarrer();
  }

  Future<void> _demarrer() async {
    await Future.delayed(const Duration(seconds: 2));
    final user = authServiceNotifier.value.currentUser;
    Widget suivant = const LoginPage();
    if (user != null) {
      // Session encore ouverte : on charge le profil Firestore
      utilisateurNotifier.value = await FirestoreService().getProfil(uid: user.uid, email: user.email ?? '');
      suivant = const WidgetTree();
    }
    if (!mounted) return;
    Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => suivant));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: KColors.primary,
      body: SafeArea(
        child: SizedBox(
          width: double.infinity, // la colonne prend toute la largeur : tout est centré
          child: Column(
          children: [
            const Spacer(),
            // Logo : carré blanc arrondi avec un bus
            Container(
              width: 96,
              height: 96,
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
              child: const Icon(Icons.directions_bus_rounded, size: 52, color: KColors.primary),
            ),
            const SizedBox(height: 20),
            const Text(KValue.nomApp,
                style: TextStyle(color: Colors.white, fontSize: 40, fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            const Text(KValue.slogan, style: TextStyle(color: Colors.white, fontSize: 16)),
            const Spacer(),
            const SizedBox(
              width: 28,
              height: 28,
              child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5),
            ),
            const SizedBox(height: 16),
            const Text('Sousse · Tunisie',
                style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600)),
            const SizedBox(height: 32),
          ],
        ),
        ),
      ),
    );
  }
}
