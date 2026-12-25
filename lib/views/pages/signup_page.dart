import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../services/firestore_service.dart';
import '../data/constants.dart';
import '../data/notifiers.dart';
import '../widget_tree.dart';
import '../widgets/bouton_principal_widget.dart';
import '../widgets/champ_texte_widget.dart';

/// Écran 3 — Inscription : Firebase Auth (compte) + Firestore (profil).
class SignUpPage extends StatefulWidget {
  const SignUpPage({super.key});

  @override
  State<SignUpPage> createState() => _SignUpPageState();
}

class _SignUpPageState extends State<SignUpPage> {
  final TextEditingController _nomController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmController = TextEditingController();
  String errorMessage = '';
  bool _chargement = false;

  @override
  void dispose() {
    _nomController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  void _signUp() async {
    // 1. Vérifications avant d'appeler Firebase
    if (_nomController.text.trim().isEmpty) {
      setState(() => errorMessage = 'Le nom est obligatoire');
      return;
    }
    if (_passwordController.text != _confirmController.text) {
      setState(() => errorMessage = 'Les mots de passe ne correspondent pas');
      return;
    }
    setState(() {
      errorMessage = '';
      _chargement = true;
    });
    try {
      // 2. Création du compte dans Firebase Auth
      final credential = await authServiceNotifier.value.createAccount(
        email: _emailController.text.trim(),
        password: _passwordController.text,
      );
      final user = credential.user!;
      final nom = _nomController.text.trim();
      await authServiceNotifier.value.updateUserName(userName: nom);
      // 3. Création du profil dans Firestore
      final firestore = FirestoreService();
      await firestore.creerProfil(uid: user.uid, nom: nom, email: user.email ?? '');
      utilisateurNotifier.value = await firestore.getProfil(uid: user.uid, email: user.email ?? '');
      selectedPageNotifier.value = 0;
      if (!mounted) return;
      // 4. On va au tableau de bord et on vide l'historique
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => const WidgetTree()),
        (route) => false,
      );
    } on FirebaseAuthException catch (e) {
      setState(() => errorMessage = _traduire(e.code));
    } catch (e) {
      setState(() => errorMessage = e.toString());
    } finally {
      if (mounted) setState(() => _chargement = false);
    }
  }

  String _traduire(String code) {
    switch (code) {
      case 'email-already-in-use':
        return 'Cet e-mail est déjà utilisé';
      case 'invalid-email':
        return 'Adresse e-mail invalide';
      case 'weak-password':
        return 'Le mot de passe doit contenir au moins 6 caractères';
      default:
        return 'Inscription impossible ($code)';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: KColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: const Text('Créer un compte', style: TextStyle(fontWeight: FontWeight.bold)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text('Inscrivez-vous pour suivre vos lignes préférées.',
                    style: TextStyle(color: KColors.texteGris, fontSize: 15)),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(KValue.rayonCarte),
                    boxShadow: kOmbreCarte,
                  ),
                  child: Column(
                    children: [
                      ChampTexteWidget(label: 'Nom complet', controller: _nomController, icone: Icons.person_outline),
                      const SizedBox(height: 14),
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
                      const SizedBox(height: 14),
                      ChampTexteWidget(
                        label: 'Confirmer le mot de passe',
                        controller: _confirmController,
                        icone: Icons.lock_outline,
                        motDePasse: true,
                      ),
                    ],
                  ),
                ),
                if (errorMessage.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Text(errorMessage, textAlign: TextAlign.center, style: const TextStyle(color: KColors.erreur)),
                ],
                const SizedBox(height: 20),
                BoutonPrincipalWidget(texte: "S'inscrire", onPressed: _signUp, chargement: _chargement),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text('Déjà un compte ?', style: TextStyle(color: KColors.texteGris)),
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Se connecter', style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
