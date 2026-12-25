/// Le profil du passager, enregistré dans Cloud Firestore (users/{uid}).
class Utilisateur {
  final String _uid;
  String _nom;
  final String _email;
  final List<int> _favoris; // ids des lignes favorites
  final List<int> _lues; // ids des notifications déjà lues
  bool _notificationsActives;

  Utilisateur(this._uid, this._nom, this._email, this._favoris, this._lues, this._notificationsActives);

  /// Constructeur nommé depuis un document Firestore.
  factory Utilisateur.fromMap(String uid, Map<String, dynamic> map) {
    return Utilisateur(
      uid,
      (map['nom'] ?? '') as String,
      (map['email'] ?? '') as String,
      List<int>.from(map['favoris'] ?? []),
      List<int>.from(map['lues'] ?? []),
      (map['notificationsActives'] ?? true) as bool,
    );
  }

  /// Conversion inverse : objet -> Map pour l'écrire dans Firestore.
  Map<String, dynamic> toMap() => {
        'nom': _nom,
        'email': _email,
        'favoris': _favoris,
        'lues': _lues,
        'notificationsActives': _notificationsActives,
      };

  String get uid => _uid;
  String get nom => _nom;
  String get email => _email;
  List<int> get favoris => _favoris;
  List<int> get lues => _lues;
  bool get notificationsActives => _notificationsActives;

  /// SETTER avec validation (ENCAPSULATION) : on refuse un nom vide.
  set nom(String valeur) {
    if (valeur.trim().isEmpty) {
      throw ArgumentError('Le nom ne peut pas être vide');
    }
    _nom = valeur.trim();
  }

  set notificationsActives(bool valeur) => _notificationsActives = valeur;

  /// Le prénom = premier mot du nom ("Baha Dhay" -> "Baha")
  String get prenom => _nom.isEmpty ? '' : _nom.split(' ').first;

  bool estFavori(int ligneId) => _favoris.contains(ligneId);

  bool aLu(int notificationId) => _lues.contains(notificationId);
}
