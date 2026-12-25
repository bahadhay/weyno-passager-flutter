import 'package:flutter/material.dart';

import '../data/constants.dart';
import '../data/notifiers.dart';

/// Barre de navigation du bas (TP3 / TP4).
/// Elle écoute selectedPageNotifier : pas besoin de setState.
class NavbarWidget extends StatelessWidget {
  const NavbarWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: selectedPageNotifier,
      builder: (context, selectedPage, child) {
        return NavigationBar(
          backgroundColor: Colors.white,
          indicatorColor: KColors.primaryContainer,
          selectedIndex: selectedPage,
          onDestinationSelected: (int value) {
            selectedPageNotifier.value = value; // change d'onglet
          },
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.space_dashboard_outlined),
              selectedIcon: Icon(Icons.space_dashboard, color: KColors.primary),
              label: 'Accueil',
            ),
            NavigationDestination(
              icon: Icon(Icons.route_outlined),
              selectedIcon: Icon(Icons.route, color: KColors.primary),
              label: 'Lignes',
            ),
            NavigationDestination(
              icon: Icon(Icons.notifications_none),
              selectedIcon: Icon(Icons.notifications, color: KColors.primary),
              label: 'Alertes',
            ),
            NavigationDestination(
              icon: Icon(Icons.person_outline),
              selectedIcon: Icon(Icons.person, color: KColors.primary),
              label: 'Profil',
            ),
          ],
        );
      },
    );
  }
}
