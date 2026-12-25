import 'package:flutter/material.dart';

import '../../models/ligne.dart';
import '../../services/api_service.dart';
import '../../services/firestore_service.dart';
import '../data/constants.dart';
import '../data/notifiers.dart';
import '../widgets/carte_affichable.dart';
import 'ligne_detail_page.dart';

/// Écran 5 — Lignes : recherche, filtre Toutes / Favoris, étoile pour ajouter aux favoris.
class LignesPage extends StatefulWidget {
  const LignesPage({super.key});

  @override
  State<LignesPage> createState() => _LignesPageState();
}

class _LignesPageState extends State<LignesPage> {
  late Future<List<Ligne>> _lignes;
  final TextEditingController _rechercheController = TextEditingController();
  String _recherche = '';

  @override
  void initState() {
    super.initState();
    _lignes = ApiService().getLignes();
  }

  @override
  void dispose() {
    _rechercheController.dispose();
    super.dispose();
  }

  /// Ajoute ou retire une ligne des favoris (Firestore) puis met à jour l'écran
  Future<void> _basculerFavori(Ligne ligne) async {
    final utilisateur = utilisateurNotifier.value;
    if (utilisateur == null) return;
    final estFavori = utilisateur.estFavori(ligne.id);
    await FirestoreService().basculerFavori(uid: utilisateur.uid, ligneId: ligne.id, estFavori: estFavori);
    setState(() {
      if (estFavori) {
        utilisateur.favoris.remove(ligne.id);
      } else {
        utilisateur.favoris.add(ligne.id);
      }
    });
    // on prévient les autres écrans (tableau de bord, profil) que le profil a changé
    utilisateurNotifier.rafraichir();
  }

  /// Filtre la liste selon la recherche et le filtre "Favoris"
  List<Ligne> _filtrer(List<Ligne> lignes, bool favorisSeulement) {
    final utilisateur = utilisateurNotifier.value;
    final texte = _recherche.toLowerCase();
    return lignes.where((l) {
      final correspond = l.numero.contains(texte) ||
          l.nom.toLowerCase().contains(texte) ||
          l.stations.any((s) => s.nom.toLowerCase().contains(texte));
      final favori = !favorisSeulement || (utilisateur?.estFavori(l.id) ?? false);
      return correspond && favori;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: filtreFavorisNotifier,
      builder: (context, favorisSeulement, child) {
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Barre de recherche
            TextField(
              controller: _rechercheController,
              onChanged: (valeur) => setState(() => _recherche = valeur),
              decoration: InputDecoration(
                hintText: 'Rechercher une ligne ou une station',
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(KValue.rayonChamp),
                  borderSide: const BorderSide(color: KColors.bordure),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(KValue.rayonChamp),
                  borderSide: const BorderSide(color: KColors.bordure),
                ),
              ),
            ),
            const SizedBox(height: 12),
            // Filtres
            Row(
              children: [
                _Filtre(texte: 'Toutes', actif: !favorisSeulement, onTap: () => filtreFavorisNotifier.value = false),
                const SizedBox(width: 8),
                _Filtre(texte: 'Favoris', actif: favorisSeulement, onTap: () => filtreFavorisNotifier.value = true),
              ],
            ),
            const SizedBox(height: 16),
            FutureBuilder<List<Ligne>>(
              future: _lignes,
              builder: (context, snapshot) {
                if (snapshot.connectionState != ConnectionState.done) {
                  return const Padding(
                    padding: EdgeInsets.all(32),
                    child: Center(child: CircularProgressIndicator()),
                  );
                }
                final lignes = _filtrer(snapshot.data ?? [], favorisSeulement);
                if (lignes.isEmpty) {
                  return const Padding(
                    padding: EdgeInsets.all(24),
                    child: Text('Aucune ligne trouvée.', textAlign: TextAlign.center),
                  );
                }
                final utilisateur = utilisateurNotifier.value;
                return Column(
                  children: lignes.map((ligne) {
                    final favori = utilisateur?.estFavori(ligne.id) ?? false;
                    return CarteAffichable(
                      item: ligne,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => LigneDetailPage(ligneId: ligne.id)),
                      ),
                      trailing: IconButton(
                        icon: Icon(
                          favori ? Icons.star_rounded : Icons.star_outline_rounded,
                          color: favori ? KColors.etoile : KColors.texteGris,
                        ),
                        onPressed: () => _basculerFavori(ligne),
                      ),
                    );
                  }).toList(),
                );
              },
            ),
          ],
        );
      },
    );
  }
}

/// Puce de filtre arrondie (bleue si active)
class _Filtre extends StatelessWidget {
  const _Filtre({required this.texte, required this.actif, required this.onTap});

  final String texte;
  final bool actif;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(texte),
      selected: actif,
      onSelected: (_) => onTap(),
      showCheckmark: false,
      selectedColor: KColors.primary,
      backgroundColor: Colors.white,
      labelStyle: TextStyle(color: actif ? Colors.white : KColors.texte, fontWeight: FontWeight.w600),
      shape: const StadiumBorder(side: BorderSide(color: KColors.bordure)),
    );
  }
}
