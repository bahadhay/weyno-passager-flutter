import 'package:flutter/material.dart';

import '../../models/ligne.dart';
import '../../models/voyage.dart';
import '../../services/api_service.dart';
import '../data/constants.dart';
import '../data/notifiers.dart';
import '../widgets/carte_affichable.dart';
import '../widgets/etat_badge.dart';
import 'ligne_detail_page.dart';

/// Écran 4 — Tableau de bord : bonjour, chiffres du jour, lignes favorites, prochains départs.
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final ApiService _api = ApiService();
  late Future<List<Voyage>> _voyages;
  late Future<List<Ligne>> _lignes;

  // LISTES utilisées pour écrire la date en français
  static const List<String> _jours = ['Lundi', 'Mardi', 'Mercredi', 'Jeudi', 'Vendredi', 'Samedi', 'Dimanche'];
  static const List<String> _mois = [
    'janvier', 'février', 'mars', 'avril', 'mai', 'juin',
    'juillet', 'août', 'septembre', 'octobre', 'novembre', 'décembre'
  ];

  @override
  void initState() {
    super.initState();
    _charger();
  }

  void _charger() {
    _voyages = _api.getVoyages();
    _lignes = _api.getLignes();
  }

  String _dateDuJour() {
    final d = DateTime.now();
    return '${_jours[d.weekday - 1]} ${d.day} ${_mois[d.month - 1]}';
  }

  void _ouvrirLigne(int ligneId) {
    Navigator.push(context, MaterialPageRoute(builder: (context) => LigneDetailPage(ligneId: ligneId)));
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: () async {
        setState(_charger);
        await _voyages;
      },
      child: FutureBuilder<List<Voyage>>(
        future: _voyages,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          final voyages = snapshot.data ?? [];
          // where() : on garde seulement les voyages à venir / en retard
          final aVenir = voyages.where((v) => v.estAVenir()).toList();
          final retards = voyages.where((v) => v.estEnRetard()).length;

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // Bonjour + date
              ValueListenableBuilder(
                valueListenable: utilisateurNotifier,
                builder: (context, utilisateur, child) {
                  return Text('Bonjour, ${utilisateur?.prenom ?? ''} 👋', style: TextStyleConstants.titrePage);
                },
              ),
              const SizedBox(height: 2),
              Text(_dateDuJour(), style: TextStyleConstants.description),
              const SizedBox(height: 16),
              // Deux cartes de chiffres
              Row(
                children: [
                  Expanded(
                    child: _CarteChiffre(
                      icone: Icons.directions_bus_rounded,
                      couleur: KColors.primary,
                      fond: KColors.primaryContainer,
                      valeur: '${aVenir.length}',
                      label: 'Départs à venir',
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _CarteChiffre(
                      icone: Icons.warning_amber_rounded,
                      couleur: KColors.retard,
                      fond: KColors.retardContainer,
                      valeur: '$retards',
                      label: 'Retards',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              // Lignes favorites (puces)
              _PucesFavoris(lignes: _lignes, onTap: _ouvrirLigne),
              const SizedBox(height: 8),
              const Text('Prochains départs', style: TextStyleConstants.titreSection),
              const SizedBox(height: 12),
              if (aVenir.isEmpty) const Text('Aucun départ prévu.', style: TextStyleConstants.description),
              // map() : chaque voyage devient une carte
              ...aVenir.map(
                (v) => CarteAffichable(
                  item: v,
                  trailing: EtatBadge(voyage: v),
                  onTap: () => _ouvrirLigne(v.ligneId),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Carte blanche avec une icône, un grand chiffre et un libellé
class _CarteChiffre extends StatelessWidget {
  const _CarteChiffre({
    required this.icone,
    required this.couleur,
    required this.fond,
    required this.valeur,
    required this.label,
  });

  final IconData icone;
  final Color couleur;
  final Color fond;
  final String valeur;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(KValue.rayonCarte),
        boxShadow: kOmbreCarte,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(radius: 18, backgroundColor: fond, child: Icon(icone, color: couleur, size: 20)),
          const SizedBox(height: 10),
          Text(valeur, style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: couleur)),
          Text(label, style: TextStyleConstants.description),
        ],
      ),
    );
  }
}

/// Puces "★ Ligne 12" pour les lignes favorites du passager
class _PucesFavoris extends StatelessWidget {
  const _PucesFavoris({required this.lignes, required this.onTap});

  final Future<List<Ligne>> lignes;
  final void Function(int ligneId) onTap;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: utilisateurNotifier,
      builder: (context, utilisateur, child) {
        return FutureBuilder<List<Ligne>>(
          future: lignes,
          builder: (context, snapshot) {
            final favorites = (snapshot.data ?? []).where((l) => utilisateur?.estFavori(l.id) ?? false).toList();
            if (favorites.isEmpty) return const SizedBox.shrink();
            return Wrap(
              spacing: 8,
              runSpacing: 8,
              children: favorites
                  .map((l) => ActionChip(
                        avatar: const Icon(Icons.star_rounded, color: KColors.etoile, size: 18),
                        label: Text('Ligne ${l.numero}'),
                        labelStyle: const TextStyle(color: KColors.primary, fontWeight: FontWeight.w600),
                        backgroundColor: Colors.white,
                        side: const BorderSide(color: KColors.primary),
                        shape: const StadiumBorder(),
                        onPressed: () => onTap(l.id),
                      ))
                  .toList(),
            );
          },
        );
      },
    );
  }
}
