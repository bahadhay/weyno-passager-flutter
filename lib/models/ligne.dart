import 'package:flutter/material.dart';

import 'affichable.dart';
import 'station.dart';

/// Une ligne de bus. Elle IMPLÉMENTE l'interface Affichable.
class Ligne implements Affichable {
  final int _id;
  final String _numero;
  final String _nom;
  final String _depart;
  final String _arrivee;
  final List<Station> _stations; // LISTE d'objets Station

  Ligne(this._id, this._numero, this._nom, this._depart, this._arrivee, this._stations);

  /// Constructeur nommé depuis le JSON du ligne-service.
  factory Ligne.fromJson(Map<String, dynamic> json) {
    final List<dynamic> stationsJson = json['stations'] ?? [];
    // map() transforme chaque élément JSON en objet Station
    final List<Station> stations = stationsJson.map((s) => Station.fromJson(s)).toList();
    // sort() : on range les stations dans l'ordre de passage
    stations.sort((a, b) => a.ordre.compareTo(b.ordre));
    return Ligne(
      (json['id'] ?? 0) as int,
      (json['numero'] ?? '') as String,
      (json['nom'] ?? '') as String,
      (json['depart'] ?? '') as String,
      (json['arrivee'] ?? '') as String,
      stations,
    );
  }

  int get id => _id;
  String get numero => _numero;
  String get nom => _nom;
  String get depart => _depart;
  String get arrivee => _arrivee;
  List<Station> get stations => _stations;
  int get nombreStations => _stations.length;

  // --- Méthodes de l'interface Affichable ---
  @override
  String titre() => 'Ligne $_numero';

  @override
  String sousTitre() => '$_nom • $nombreStations stations';

  @override
  IconData icone() => Icons.route_rounded;
}
