import 'package:flutter/material.dart';

import '../../models/voyage.dart';

/// Petite pastille colorée qui affiche l'état d'un voyage :
/// "En route" (vert), "Retard 10 min" (orange), "Planifié" (gris)...
class EtatBadge extends StatelessWidget {
  const EtatBadge({super.key, required this.voyage});

  final Voyage voyage;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: voyage.etat.couleur,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        voyage.libelleEtat(),
        style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
      ),
    );
  }
}
