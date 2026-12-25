/// Une station (arrêt) d'une ligne, avec sa position GPS.
class Station {
  final int _id;
  final String _nom;
  final int _ordre;
  final double _latitude;
  final double _longitude;

  Station(this._id, this._nom, this._ordre, this._latitude, this._longitude);

  factory Station.fromJson(Map<String, dynamic> json) {
    return Station(
      (json['id'] ?? 0) as int,
      (json['nom'] ?? '') as String,
      (json['ordre'] ?? 0) as int,
      ((json['latitude'] ?? 0) as num).toDouble(),
      ((json['longitude'] ?? 0) as num).toDouble(),
    );
  }

  int get id => _id;
  String get nom => _nom;
  int get ordre => _ordre;
  double get latitude => _latitude;
  double get longitude => _longitude;
}
