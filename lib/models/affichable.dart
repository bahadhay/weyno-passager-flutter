import 'package:flutter/material.dart';

/// INTERFACE (notion de POO).
///
/// Tout objet "affichable" dans une carte de liste doit savoir donner
/// un titre, un sous-titre et une icône.
/// Elle est implémentée par Ligne, Voyage et NotificationWeyno :
/// un seul widget (CarteAffichable) peut ainsi afficher les trois
/// -> c'est du POLYMORPHISME.
abstract interface class Affichable {
  String titre();
  String sousTitre();
  IconData icone();
}
