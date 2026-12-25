import 'package:flutter/material.dart';

import '../../mobile/auth_service.dart';
import '../../models/utilisateur.dart';

// ValueNotifier (TP4) : garde une donnée accessible depuis n'importe quel écran.
// Les écrans l'écoutent avec ValueListenableBuilder : quand la valeur change,
// seul ce morceau d'écran est reconstruit (pas besoin de setState).

/// Onglet sélectionné dans la barre de navigation (0 = Accueil, 1 = Lignes, 2 = Alertes, 3 = Profil)
ValueNotifier<int> selectedPageNotifier = ValueNotifier(0);

/// Service d'authentification Firebase, accessible partout (TP6)
ValueNotifier<AuthService> authServiceNotifier = ValueNotifier(AuthService());

/// Profil du passager connecté (lu dans Firestore)
UtilisateurNotifier utilisateurNotifier = UtilisateurNotifier();

/// ValueNotifier du profil, avec une méthode pour prévenir les écrans
/// quand on modifie le profil sans le remplacer (ajout d'un favori...).
class UtilisateurNotifier extends ValueNotifier<Utilisateur?> {
  UtilisateurNotifier() : super(null);

  void rafraichir() => notifyListeners();
}

/// true si le backend Spring ne répond pas (on affiche alors les données de démonstration)
ValueNotifier<bool> backendHorsLigneNotifier = ValueNotifier(false);

/// Filtre de l'écran Lignes : false = toutes les lignes, true = seulement les favorites
ValueNotifier<bool> filtreFavorisNotifier = ValueNotifier(false);
