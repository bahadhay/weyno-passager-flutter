import 'package:flutter/material.dart';

import 'data/constants.dart';
import 'data/notifiers.dart';
import 'pages/home_page.dart';
import 'pages/lignes_page.dart';
import 'pages/notifications_page.dart';
import 'pages/profil_page.dart';
import 'widgets/drawer_widget.dart';
import 'widgets/navbar_widget.dart';

/// Liste des 4 pages de la barre de navigation (même ordre que les onglets)
const List<Widget> pages = [HomePage(), LignesPage(), NotificationsPage(), ProfilPage()];

/// Titres de l'AppBar pour chaque page
const List<String> titres = ['Tableau de bord', 'Lignes', 'Notifications', 'Profil'];

/// WIDGET TREE (TP4) : le Scaffold commun aux 4 onglets.
/// AppBar + Drawer + body (la page choisie) + barre de navigation.
class WidgetTree extends StatelessWidget {
  const WidgetTree({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: selectedPageNotifier,
      builder: (context, selectedPage, child) {
        return Scaffold(
          backgroundColor: KColors.background,
          appBar: AppBar(
            backgroundColor: KColors.primary,
            foregroundColor: Colors.white,
            title: Text(titres[selectedPage], style: const TextStyle(fontWeight: FontWeight.bold)),
            actions: [
              // Cloche : raccourci vers l'onglet Alertes
              IconButton(
                icon: const Badge(smallSize: 8, child: Icon(Icons.notifications_none)),
                onPressed: () => selectedPageNotifier.value = 2,
              ),
            ],
          ),
          drawer: const DrawerWidget(),
          body: Column(
            children: [
              // Bandeau orange si le backend Spring ne répond pas
              ValueListenableBuilder(
                valueListenable: backendHorsLigneNotifier,
                builder: (context, horsLigne, child) {
                  if (!horsLigne) return const SizedBox.shrink();
                  return Container(
                    width: double.infinity,
                    color: KColors.retardContainer,
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                    child: const Text(
                      'Serveur Weyno indisponible : données de démonstration',
                      style: TextStyle(color: Color(0xFF753400), fontSize: 12),
                    ),
                  );
                },
              ),
              Expanded(child: pages[selectedPage]),
            ],
          ),
          bottomNavigationBar: const NavbarWidget(),
        );
      },
    );
  }
}
