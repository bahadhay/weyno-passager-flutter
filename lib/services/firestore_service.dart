import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/utilisateur.dart';

/// Accès à Cloud Firestore : les données PERSONNELLES du passager.
///
/// Structure : users/{uid}  ->  nom, email, favoris[], lues[], notificationsActives
/// Les données du réseau (lignes, voyages...) viennent du backend Spring, pas d'ici.
class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // Référence vers la collection "users"
  CollectionReference<Map<String, dynamic>> get _users => _db.collection('users');

  /// Création du profil juste après l'inscription
  Future<void> creerProfil({required String uid, required String nom, required String email}) async {
    await _users.doc(uid).set({
      'nom': nom,
      'email': email,
      'favoris': <int>[],
      'lues': <int>[],
      'notificationsActives': true,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  /// Lecture du profil. Si le document n'existe pas encore, on le crée.
  Future<Utilisateur> getProfil({required String uid, required String email}) async {
    final doc = await _users.doc(uid).get();
    if (!doc.exists) {
      await creerProfil(uid: uid, nom: email.split('@').first, email: email);
      return Utilisateur(uid, email.split('@').first, email, [], [], true);
    }
    return Utilisateur.fromMap(uid, doc.data()!);
  }

  /// Ajoute ou retire une ligne des favoris
  Future<void> basculerFavori({required String uid, required int ligneId, required bool estFavori}) async {
    await _users.doc(uid).update({
      'favoris': estFavori ? FieldValue.arrayRemove([ligneId]) : FieldValue.arrayUnion([ligneId]),
    });
  }

  /// Marque une ou plusieurs notifications comme lues
  Future<void> marquerLues({required String uid, required List<int> ids}) async {
    await _users.doc(uid).update({'lues': FieldValue.arrayUnion(ids)});
  }

  Future<void> modifierNom({required String uid, required String nom}) async {
    await _users.doc(uid).update({'nom': nom});
  }

  Future<void> modifierNotifications({required String uid, required bool actives}) async {
    await _users.doc(uid).update({'notificationsActives': actives});
  }
}
