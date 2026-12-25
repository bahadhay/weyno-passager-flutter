import 'package:flutter/material.dart';

import '../../models/affichable.dart';
import '../data/constants.dart';

/// POLYMORPHISME : ce widget reçoit n'importe quel objet Affichable
/// (une Ligne, un Voyage ou une NotificationWeyno) et l'affiche de la même façon.
/// Il appelle titre(), sousTitre() et icone() sans savoir quel est le type réel.
class CarteAffichable extends StatelessWidget {
  const CarteAffichable({
    super.key,
    required this.item,
    this.trailing,
    this.onTap,
    this.couleurIcone = KColors.primary,
    this.fondIcone = KColors.primaryContainer,
    this.fond = KColors.surface,
    this.titreEnGras = true,
    this.bas,
  });

  final Affichable item;
  final Widget? trailing; // widget à droite (badge, étoile...)
  final VoidCallback? onTap;
  final Color couleurIcone;
  final Color fondIcone;
  final Color fond;
  final bool titreEnGras;
  final String? bas; // petite ligne en bas (ex : l'heure d'une notification)

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(KValue.rayonCarte),
        boxShadow: kOmbreCarte,
      ),
      // Material : fond de la carte + effet d'encre de l'InkWell au toucher
      child: Material(
        color: fond,
        borderRadius: BorderRadius.circular(KValue.rayonCarte),
        child: InkWell(
        borderRadius: BorderRadius.circular(KValue.rayonCarte),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              // Icône ronde à gauche
              CircleAvatar(
                radius: 20,
                backgroundColor: fondIcone,
                child: Icon(item.icone(), color: couleurIcone, size: 22),
              ),
              const SizedBox(width: 14),
              // Titre + sous-titre
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.titre(),
                      style: TextStyleConstants.titreCarte.copyWith(
                        fontWeight: titreEnGras ? FontWeight.w600 : FontWeight.w400,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(item.sousTitre(), style: TextStyleConstants.description),
                    if (bas != null) ...[
                      const SizedBox(height: 6),
                      Text(bas!, style: TextStyleConstants.description),
                    ],
                  ],
                ),
              ),
              if (trailing != null) ...[const SizedBox(width: 8), trailing!],
            ],
          ),
        ),
      ),
      ),
    );
  }
}
