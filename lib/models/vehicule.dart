/// CLASSE ABSTRAITE (notion de POO).
///
/// Un véhicule a un identifiant, un matricule et une capacité.
/// On ne peut pas créer un "Vehicule" directement : on crée un Bus
/// (classe fille, voir bus.dart) qui HÉRITE de Vehicule.
abstract class Vehicule {
  // ENCAPSULATION : attributs privés (le "_" les rend privés au fichier)
  final int _id;
  final String _matricule;
  final int _capacite;

  // CONSTRUCTEUR
  Vehicule(this._id, this._matricule, this._capacite);

  // GETTERS : seul moyen de lire les attributs depuis l'extérieur
  int get id => _id;
  String get matricule => _matricule;
  int get capacite => _capacite;

  /// Méthode ABSTRAITE : chaque classe fille doit la redéfinir (@override).
  String type();

  /// Méthode concrète, héritée telle quelle par les classes filles.
  String description() => '${type()} $_matricule ($_capacite places)';
}
