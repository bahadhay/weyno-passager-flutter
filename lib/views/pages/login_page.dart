import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../services/firestore_service.dart';
import '../data/constants.dart';
import '../data/notifiers.dart';
import '../widget_tree.dart';
import '../widgets/bouton_principal_widget.dart';
import '../widgets/champ_texte_widget.dart';
import 'signup_page.dart';

/// Écran 2 — Connexion avec Firebase Auth (même logique que le TP6).
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  String errorMessage = '';
  bool _chargement = false;

  @override
  void dispose() {
    // On libère les contrôleurs quand l'écran est détruit
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _login() async {
    setState(() {
      errorMessage = '';
      _chargement = true;
    });
    try {
      final credential = await authServiceNotifier.value.signInEmailPassword(
        email: _emailController.text.trim(),
        password: _passwordController.text,
      );
      // On charge le profil du passager depuis Firestore
      final user = credential.user!;
      utilisateurNotifier.value = await FirestoreService().getProfil(uid: user.uid, email: user.email ?? '');
      selectedPageNotifier.value = 0;
      if (!mounted) return;
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const WidgetTree()));
    } on FirebaseAuthException catch (e) {
      setState(() => errorMessage = _traduire(e.code));
    } catch (e) {
      setState(() => errorMessage = e.toString());
    } finally {
      if (mounted) setState(() => _chargement = false);
    }
  }

  /// Messages d'erreur Firebase en français
  String _traduire(String code) {
    switch (code) {
      case 'invalid-email':
        return 'Adresse e-mail invalide';
      case 'invalid-credential':
      case 'wrong-password':
      case 'user-not-found':
        return 'E-mail ou mot de passe incorrect';
      case 'too-many-requests':
        return 'Trop de tentatives, réessayez plus tard';
      default:
        return 'Connexion impossible ($code)';
    }
  }

  /// "Mot de passe oublié ?" : envoie un e-mail de réinitialisation
  void _motDePasseOublie() async {
    final email = _emailController.text.trim();
    if (email.isEmpty) {
      setState(() => errorMessage = 'Saisissez votre e-mail puis touchez "Mot de passe oublié ?"');
      return;
    }
    try {
      await authServiceNotifier.value.resetPassword(email: email);
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('E-mail de réinitialisation envoyé à $email')));
    } on FirebaseAuthException catch (e) {
      setState(() => errorMessage = _traduire(e.code));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: KColors.background,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Logo
                  Center(
                    child: Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(color: KColors.primary, borderRadius: BorderRadius.circular(18)),
                      child: const Icon(Icons.directions_bus_rounded, color: Colors.white, size: 44),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text('Connexion',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: KColors.texte)),
                  const SizedBox(height: 4),
                  const Text('Content de vous revoir !',
                      textAlign: TextAlign.center, style: TextStyle(color: KColors.texteGris, fontSize: 15)),
                  const SizedBox(height: 24),
                  // Carte blanche avec les champs
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(KValue.rayonCarte),
                      boxShadow: kOmbreCarte,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        ChampTexteWidget(
                          label: 'E-mail',
                          controller: _emailController,
                          icone: Icons.mail_outline,
                          clavier: TextInputType.emailAddress,
                        ),
                        const SizedBox(height: 14),
                        ChampTexteWidget(
                          label: 'Mot de passe',
                          controller: _passwordController,
                          icone: Icons.lock_outline,
                          motDePasse: true,
                        ),
                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton(onPressed: _motDePasseOublie, child: const Text('Mot de passe oublié ?')),
                        ),
                      ],
                    ),
                  ),
                  if (errorMessage.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Text(errorMessage, textAlign: TextAlign.center, style: const TextStyle(color: KColors.erreur)),
                  ],
                  const SizedBox(height: 20),
                  BoutonPrincipalWidget(texte: 'Se connecter', onPressed: _login, chargement: _chargement),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text('Pas de compte ?', style: TextStyle(color: KColors.texteGris)),
                      TextButton(
                        onPressed: () {
                          Navigator.push(context, MaterialPageRoute(builder: (context) => const SignUpPage()));
                        },
                        child: const Text("S'inscrire", style: TextStyle(fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
