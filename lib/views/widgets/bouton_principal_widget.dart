import 'package:flutter/material.dart';

import '../data/constants.dart';

/// Gros bouton bleu (52 px de haut, coins arrondis) utilisé partout.
class BoutonPrincipalWidget extends StatelessWidget {
  const BoutonPrincipalWidget({
    super.key,
    required this.texte,
    required this.onPressed,
    this.chargement = false,
    this.icone,
  });

  final String texte;
  final VoidCallback? onPressed;
  final bool chargement; // affiche un petit cercle de chargement
  final IconData? icone;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: FilledButton(
        style: FilledButton.styleFrom(
          backgroundColor: KColors.primary,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(KValue.rayonChamp)),
          textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
        ),
        onPressed: chargement ? null : onPressed,
        child: chargement
            ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
            : Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (icone != null) ...[Icon(icone, size: 20), const SizedBox(width: 8)],
                  Text(texte),
                ],
              ),
      ),
    );
  }
}
