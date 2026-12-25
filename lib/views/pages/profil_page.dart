import 'package:flutter/material.dart';

import '../../services/firestore_service.dart';
import '../data/constants.dart';
import '../data/notifiers.dart';
import '../widgets/bouton_principal_widget.dart';
import '../widgets/champ_texte_widget.dart';
import 'login_page.dart';

/// Écran 9 — Profil : nom modifiable, nombre de favoris, notifications, déconnexion.
class ProfilPage extends StatefulWidget {
  const ProfilPage({super.key});

  @override
  State<ProfilPage> createState() => _ProfilPageState();
}

class _ProfilPageState extends State<ProfilPage> {
  final TextEditingController _nomController = TextEditingController();
  bool _enregistrement = false;

  @override
  void initState() {
    super.initState();
    _nomController.text = utilisateurNotifier.value?.nom ?? '';
  }

  @override
  void dispose() {
    _nomController.dispose();
    super.dispose();
  }

  Future<void> _enregistrer() async {
    final utilisateur = utilisateurNotifier.value;
    if (utilisateur == null) return;
    setState(() => _enregistrement = true);
    try {
      utilisateur.nom = _nomController.text; // le setter vérifie que le nom n'est pas vide
      await FirestoreService().modifierNom(uid: utilisateur.uid, nom: utilisateur.nom);
      await authServiceNotifier.value.updateUserName(userName: utilisateur.nom);
      utilisateurNotifier.rafraichir();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Profil enregistré')));
    } on ArgumentError catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${e.message}')));
    } finally {
      if (mounted) setState(() => _enregistrement = false);
    }
  }

  Future<void> _changerNotifications(bool valeur) async {
    final utilisateur = utilisateurNotifier.value;
    if (utilisateur == null) return;
    setState(() => utilisateur.notificationsActives = valeur);
    await FirestoreService().modifierNotifications(uid: utilisateur.uid, actives: valeur);
  }

  Future<void> _deconnexion() async {
    await authServiceNotifier.value.signOut();
    utilisateurNotifier.value = null;
    selectedPageNotifier.value = 0;
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const LoginPage()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: utilisateurNotifier,
      builder: (context, utilisateur, child) {
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const SizedBox(height: 8),
            const Center(
              child: CircleAvatar(
                radius: 40,
                backgroundColor: KColors.primaryContainer,
                child: Icon(Icons.person_outline, size: 44, color: KColors.primary),
              ),
            ),
            const SizedBox(height: 12),
            Text(utilisateur?.nom ?? '', textAlign: TextAlign.center, style: TextStyleConstants.titrePage),
            Text(utilisateur?.email ?? '', textAlign: TextAlign.center, style: TextStyleConstants.description),
            const SizedBox(height: 20),
            // Carte : modifier le nom
            _Carte(
              child: Column(
                children: [
                  ChampTexteWidget(label: 'Nom', controller: _nomController),
                  const SizedBox(height: 14),
                  BoutonPrincipalWidget(texte: 'Enregistrer', onPressed: _enregistrer, chargement: _enregistrement),
                ],
              ),
            ),
            const SizedBox(height: 16),
            // Carte : réglages
            _Carte(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.star_rounded, color: KColors.etoile),
                    title: const Text('Lignes favorites'),
                    trailing: Text('${utilisateur?.favoris.length ?? 0}', style: TextStyleConstants.titreCarte),
                    onTap: () {
                      filtreFavorisNotifier.value = true;
                      selectedPageNotifier.value = 1;
                    },
                  ),
                  const Divider(height: 1),
                  SwitchListTile(
                    secondary: const Icon(Icons.notifications_none, color: KColors.primary),
                    title: const Text('Notifications'),
                    value: utilisateur?.notificationsActives ?? true,
                    activeThumbColor: Colors.white,
                    activeTrackColor: KColors.primary,
                    onChanged: _changerNotifications,
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.info_outline, color: KColors.texteGris),
                    title: const Text('À propos'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => showAboutDialog(
                      context: context,
                      applicationName: KValue.nomApp,
                      applicationVersion: '1.0',
                      children: const [Text('Suivi des bus de Sousse en temps réel.\nProjet Flutter — Baha Dhay, GL5.')],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              height: 52,
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: KColors.erreur,
                  side: const BorderSide(color: KColors.erreur),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(KValue.rayonChamp)),
                ),
                onPressed: _deconnexion,
                icon: const Icon(Icons.logout),
                label: const Text('Se déconnecter', style: TextStyle(fontWeight: FontWeight.w600)),
              ),
            ),
          ],
        );
      },
    );
  }
}

/// Carte blanche arrondie
class _Carte extends StatelessWidget {
  const _Carte({required this.child, this.padding = const EdgeInsets.all(16)});

  final Widget child;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    // L'ombre est dessinée par le Container, le fond blanc par un Material :
    // les ListTile ont besoin d'un Material juste au-dessus d'eux pour leur effet au toucher.
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(KValue.rayonCarte),
        boxShadow: kOmbreCarte,
      ),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(KValue.rayonCarte),
        clipBehavior: Clip.antiAlias,
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}
