import 'vehicule.dart';

/// HÉRITAGE : Bus est une classe fille de Vehicule.
/// Il récupère id, matricule, capacité et description(),
/// et ajoute ses propres attributs : la marque et l'état.
class Bus extends Vehicule {
  final String _marque;
  final String _etat; // EN_SERVICE, EN_MAINTENANCE, HORS_SERVICE

  // super(...) appelle le constructeur de la classe mère Vehicule
  Bus(int id, String matricule, int capacite, this._marque, this._etat)
      : super(id, matricule, capacite);

  /// CONSTRUCTEUR NOMMÉ : crée un Bus à partir du JSON renvoyé par le backend Spring.
  factory Bus.fromJson(Map<String, dynamic> json) {
    return Bus(
      (json['id'] ?? 0) as int,
      (json['matricule'] ?? '') as String,
      (json['capacite'] ?? 0) as int,
      (json['marque'] ?? '') as String,
      (json['etat'] ?? 'EN_SERVICE') as String,
    );
  }

  String get marque => _marque;
  String get etat => _etat;

  /// Redéfinition de la méthode abstraite de Vehicule
  @override
  String type() => 'Bus';

  /// Méthode propre au bus
  bool estDisponible() => _etat == 'EN_SERVICE';
}
