import 'package:flutter/material.dart';

import '../data/constants.dart';

/// Champ de saisie réutilisable (libellé au-dessus + icône + bordure arrondie),
/// utilisé dans les écrans Connexion, Inscription et Profil.
class ChampTexteWidget extends StatefulWidget {
  const ChampTexteWidget({
    super.key,
    required this.label,
    required this.controller,
    this.icone,
    this.motDePasse = false,
    this.clavier = TextInputType.text,
  });

  final String label;
  final TextEditingController controller;
  final IconData? icone;
  final bool motDePasse;
  final TextInputType clavier;

  @override
  State<ChampTexteWidget> createState() => _ChampTexteWidgetState();
}

class _ChampTexteWidgetState extends State<ChampTexteWidget> {
  bool _masque = true; // le mot de passe est masqué par défaut

  @override
  Widget build(BuildContext context) {
    final bordure = OutlineInputBorder(
      borderRadius: BorderRadius.circular(KValue.rayonChamp),
      borderSide: const BorderSide(color: KColors.bordure),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(widget.label, style: TextStyleConstants.label),
        const SizedBox(height: 6),
        TextField(
          controller: widget.controller,
          keyboardType: widget.clavier,
          obscureText: widget.motDePasse && _masque,
          decoration: InputDecoration(
            hintText: widget.label,
            prefixIcon: widget.icone != null ? Icon(widget.icone, color: KColors.texteGris) : null,
            // œil pour afficher / masquer le mot de passe
            suffixIcon: widget.motDePasse
                ? IconButton(
                    icon: Icon(_masque ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                    onPressed: () => setState(() => _masque = !_masque),
                  )
                : null,
            filled: true,
            fillColor: Colors.white,
            border: bordure,
            enabledBorder: bordure,
            focusedBorder: bordure.copyWith(borderSide: const BorderSide(color: KColors.primary, width: 2)),
          ),
        ),
      ],
    );
  }
}
