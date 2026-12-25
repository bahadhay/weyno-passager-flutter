import 'package:flutter/material.dart';

import '../../models/ligne.dart';
import '../../models/voyage.dart';
import '../../services/api_service.dart';
import '../../services/firestore_service.dart';
import '../data/constants.dart';
import '../data/notifiers.dart';
import '../widgets/bouton_principal_widget.dart';
import '../widgets/carte_affichable.dart';
import '../widgets/etat_badge.dart';
import 'suivi_direct_page.dart';

/// Écran 6 — Détail d'une ligne : stations dans l'ordre + voyages du jour.
class LigneDetailPage extends StatefulWidget {
  const LigneDetailPage({super.key, required this.ligneId});

  final int ligneId; // l'écran reçoit l'id de la ligne dans son constructeur

  @override
  State<LigneDetailPage> createState() => _LigneDetailPageState();
}

class _LigneDetailPageState extends State<LigneDetailPage> {
  final ApiService _api = ApiService();
  late Future<Ligne?> _ligne;
  late Future<List<Voyage>> _voyages;

  @override
  void initState() {
    super.initState();
    _ligne = _api.getLigne(widget.ligneId);
    _voyages = _api.getVoyagesParLigne(widget.ligneId);
  }

  Future<void> _basculerFavori() async {
    final utilisateur = utilisateurNotifier.value;
    if (utilisateur == null) return;
    final estFavori = utilisateur.estFavori(widget.ligneId);
    await FirestoreService().basculerFavori(uid: utilisateur.uid, ligneId: widget.ligneId, estFavori: estFavori);
    setState(() {
      if (estFavori) {
        utilisateur.favoris.remove(widget.ligneId);
      } else {
        utilisateur.favoris.add(widget.ligneId);
      }
    });
    utilisateurNotifier.rafraichir();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Ligne?>(
      future: _ligne,
      builder: (context, snapshot) {
        final ligne = snapshot.data;
        final favori = utilisateurNotifier.value?.estFavori(widget.ligneId) ?? false;
        return Scaffold(
          backgroundColor: KColors.background,
          appBar: AppBar(
            backgroundColor: KColors.primary,
            foregroundColor: Colors.white,
            title: Text(ligne != null ? 'Ligne ${ligne.numero}' : 'Ligne',
                style: const TextStyle(fontWeight: FontWeight.bold)),
            actions: [
              IconButton(
                icon: Icon(favori ? Icons.star_rounded : Icons.star_outline_rounded,
                    color: favori ? KColors.etoile : Colors.white),
                onPressed: _basculerFavori,
              ),
            ],
          ),
          body: snapshot.connectionState != ConnectionState.done
              ? const Center(child: CircularProgressIndicator())
              : ligne == null
                  ? const Center(child: Text('Ligne introuvable'))
                  : ListView(
                      padding: const EdgeInsets.all(16),
                      children: [
                        _EnTeteLigne(ligne: ligne),
                        const SizedBox(height: 20),
                        const Text('Stations', style: TextStyleConstants.titreSection),
                        const SizedBox(height: 10),
                        _ListeStations(ligne: ligne),
                        const SizedBox(height: 20),
                        const Text('Voyages du jour', style: TextStyleConstants.titreSection),
                        const SizedBox(height: 10),
                        FutureBuilder<List<Voyage>>(
                          future: _voyages,
                          builder: (context, snap) {
                            final voyages = snap.data ?? [];
                            if (snap.connectionState != ConnectionState.done) {
                              return const Center(child: CircularProgressIndicator());
                            }
                            if (voyages.isEmpty) {
                              return const Text('Aucun voyage aujourd\'hui.', style: TextStyleConstants.description);
                            }
                            return Column(
                              children: voyages
                                  .map((v) => CarteAffichable(item: v, trailing: EtatBadge(voyage: v)))
                                  .toList(),
                            );
                          },
                        ),
                        const SizedBox(height: 12),
                        BoutonPrincipalWidget(
                          texte: 'Suivre en direct',
                          icone: Icons.my_location,
                          onPressed: () => Navigator.push(
                            context,
                            MaterialPageRoute(builder: (context) => SuiviDirectPage(ligne: ligne)),
                          ),
                        ),
                      ],
                    ),
        );
      },
    );
  }
}

/// Carte d'en-tête : gros numéro dans un cercle + nom de la ligne
class _EnTeteLigne extends StatelessWidget {
  const _EnTeteLigne({required this.ligne});

  final Ligne ligne;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(KValue.rayonCarte),
        boxShadow: kOmbreCarte,
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 26,
            backgroundColor: KColors.primary,
            child: Text(ligne.numero,
                style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(ligne.nom, style: TextStyleConstants.titreSection),
                Text('${ligne.nombreStations} stations • ${ligne.depart} → ${ligne.arrivee}',
                    style: TextStyleConstants.description),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Liste verticale des stations reliées par un trait bleu
class _ListeStations extends StatelessWidget {
  const _ListeStations({required this.ligne});

  final Ligne ligne;

  @override
  Widget build(BuildContext context) {
    final stations = ligne.stations;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(KValue.rayonCarte),
        boxShadow: kOmbreCarte,
      ),
      child: Column(
        children: List.generate(stations.length, (i) {
          final estDerniere = i == stations.length - 1;
          return Row(
            children: [
              Column(
                children: [
                  Container(width: 2, height: 10, color: i == 0 ? Colors.transparent : KColors.primary),
                  CircleAvatar(
                    radius: 12,
                    backgroundColor: KColors.primary,
                    child: Text('${stations[i].ordre}', style: const TextStyle(color: Colors.white, fontSize: 11)),
                  ),
                  Container(width: 2, height: 10, color: estDerniere ? Colors.transparent : KColors.primary),
                ],
              ),
              const SizedBox(width: 12),
              Text(stations[i].nom, style: TextStyleConstants.titreCarte),
            ],
          );
        }),
      ),
    );
  }
}
