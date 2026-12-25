import 'package:flutter/material.dart';

import '../data/constants.dart';
import '../data/notifiers.dart';
import '../pages/login_page.dart';

/// Menu latéral (Drawer, TP3) : nom et e-mail du passager + raccourcis.
class DrawerWidget extends StatelessWidget {
  const DrawerWidget({super.key});

  /// Ferme le menu puis change d'onglet
  void _allerA(BuildContext context, int index, {bool favoris = false}) {
    Navigator.pop(context);
    filtreFavorisNotifier.value = favoris;
    selectedPageNotifier.value = index;
  }

  Future<void> _deconnexion(BuildContext context) async {
    await authServiceNotifier.value.signOut();
    utilisateurNotifier.value = null;
    selectedPageNotifier.value = 0;
    if (!context.mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const LoginPage()),
      (route) => false, // on vide l'historique : impossible de revenir en arrière
    );
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: Colors.white,
      child: Column(
        children: [
          // En-tête bleu avec le profil
          ValueListenableBuilder(
            valueListenable: utilisateurNotifier,
            builder: (context, utilisateur, child) {
              return Container(
                width: double.infinity,
                color: KColors.primary,
                padding: const EdgeInsets.fromLTRB(20, 56, 20, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const CircleAvatar(
                      radius: 28,
                      backgroundColor: Colors.white,
                      child: Icon(Icons.person_outline, color: KColors.primary, size: 30),
                    ),
                    const SizedBox(height: 12),
                    Text(utilisateur?.nom ?? '',
                        style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                    Text(utilisateur?.email ?? '', style: const TextStyle(color: Colors.white70, fontSize: 13)),
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: 8),
          ValueListenableBuilder(
            valueListenable: selectedPageNotifier,
            builder: (context, selectedPage, child) {
              return Column(
                children: [
                  _ElementMenu(
                    icone: Icons.space_dashboard_outlined,
                    texte: 'Tableau de bord',
                    selectionne: selectedPage == 0,
                    onTap: () => _allerA(context, 0),
                  ),
                  _ElementMenu(
                    icone: Icons.star_outline,
                    texte: 'Mes lignes favorites',
                    onTap: () => _allerA(context, 1, favoris: true),
                  ),
                  _ElementMenu(
                    icone: Icons.notifications_none,
                    texte: 'Notifications',
                    selectionne: selectedPage == 2,
                    onTap: () => _allerA(context, 2),
                  ),
                  _ElementMenu(
                    icone: Icons.person_outline,
                    texte: 'Profil',
                    selectionne: selectedPage == 3,
                    onTap: () => _allerA(context, 3),
                  ),
                ],
              );
            },
          ),
          const Divider(indent: 16, endIndent: 16),
          _ElementMenu(
            icone: Icons.info_outline,
            texte: 'À propos',
            onTap: () {
              Navigator.pop(context);
              showAboutDialog(
                context: context,
                applicationName: KValue.nomApp,
                applicationVersion: '1.0',
                children: const [Text('Suivi des bus de Sousse en temps réel.\nProjet Flutter — Baha Dhay, GL5.')],
              );
            },
          ),
          _ElementMenu(
            icone: Icons.logout,
            texte: 'Déconnexion',
            couleur: KColors.erreur,
            onTap: () => _deconnexion(context),
          ),
          const Spacer(),
          const Padding(
            padding: EdgeInsets.all(20),
            child: Align(alignment: Alignment.centerLeft, child: Text(KValue.version, style: TextStyleConstants.label)),
          ),
        ],
      ),
    );
  }
}

/// Une ligne du menu (widget privé, utilisé seulement dans ce fichier)
class _ElementMenu extends StatelessWidget {
  const _ElementMenu({
    required this.icone,
    required this.texte,
    required this.onTap,
    this.selectionne = false,
    this.couleur = KColors.texte,
  });

  final IconData icone;
  final String texte;
  final VoidCallback onTap;
  final bool selectionne;
  final Color couleur;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
      child: ListTile(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
        tileColor: selectionne ? KColors.primaryContainer : null,
        leading: Icon(icone, color: selectionne ? KColors.primary : couleur),
        title: Text(
          texte,
          style: TextStyle(
            color: selectionne ? KColors.primary : couleur,
            fontWeight: FontWeight.w600,
          ),
        ),
        onTap: onTap,
      ),
    );
  }
}
