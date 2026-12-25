import 'package:flutter/material.dart';

/// Couleurs de la charte Weyno (reprises du design Stitch).
class KColors {
  static const Color primary = Color(0xFF1565C0);
  static const Color primaryDark = Color(0xFF0D47A1);
  static const Color primaryContainer = Color(0xFFD6E4FF);
  static const Color background = Color(0xFFF5F7FA);
  static const Color surface = Colors.white;
  static const Color unread = Color(0xFFEEF4FF);
  static const Color texte = Color(0xFF1A1C1E);
  static const Color texteGris = Color(0xFF6B7280);
  static const Color bordure = Color(0xFFDEE2F0);
  static const Color aLHeure = Color(0xFF2E7D32);
  static const Color retard = Color(0xFFF57C00);
  static const Color retardContainer = Color(0xFFFFF3E0);
  static const Color erreur = Color(0xFFD32F2F);
  static const Color etoile = Color(0xFFFFC107);
}

/// Styles de texte réutilisés dans toute l'application (comme dans le TP5).
class TextStyleConstants {
  static const TextStyle titrePage = TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: KColors.texte);
  static const TextStyle titreSection = TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: KColors.texte);
  static const TextStyle titreCarte = TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: KColors.texte);
  static const TextStyle description = TextStyle(fontSize: 13, color: KColors.texteGris);
  static const TextStyle label = TextStyle(fontSize: 13, color: KColors.texteGris);
}

/// Petites valeurs et textes fixes.
class KValue {
  static const String nomApp = 'Weyno';
  static const String slogan = 'Votre bus, en temps réel';
  static const String version = 'Weyno v1.0';
  static const double rayonCarte = 16;
  static const double rayonChamp = 12;
}

/// Ombre très légère des cartes blanches (design system Stitch)
const List<BoxShadow> kOmbreCarte = [
  BoxShadow(color: Color(0x141A1C1E), blurRadius: 3, offset: Offset(0, 1)),
];
