import 'package:flutter/material.dart';

import 'affichable.dart';
import 'bus.dart';
import 'ligne.dart';

/// ENUM : les états possibles d'un voyage (mêmes valeurs que le backend).
/// Chaque valeur porte son code backend, un libellé et une couleur.
enum EtatVoyage {
  planifie('PLANIFIE', 'Planifié', Color(0xFF6B7280)),
  enCours('EN_COURS', 'En route', Color(0xFF2E7D32)),
  retard('RETARD', 'Retard', Color(0xFFF57C00)),
  termine('TERMINE', 'Terminé', Color(0xFF6B7280)),
  annule('ANNULE', 'Annulé', Color(0xFFD32F2F));

  final String code;
  final String libelle;
  final Color couleur;
  const EtatVoyage(this.code, this.libelle, this.couleur);

  /// Retrouve l'enum à partir du texte envoyé par le backend ("RETARD"...).
  static EtatVoyage depuisCode(String? code) {
    return EtatVoyage.values.firstWhere(
      (e) => e.code == code,
      orElse: () => EtatVoyage.planifie,
    );
  }
}

/// Un départ programmé d'un bus sur une ligne.
class Voyage implements Affichable {
  final int _id;
  final int _busId;
  final int _ligneId;
  final DateTime _heureDepart;
  final EtatVoyage _etat;
  final int _minutesRetard;
  final Bus? _bus; // peut être null (? = null safety, TP4)
  final Ligne? _ligne;

  Voyage(this._id, this._busId, this._ligneId, this._heureDepart, this._etat,
      this._minutesRetard, this._bus, this._ligne);

  /// Le voyage-service renvoie le voyage enrichi avec son bus et sa ligne (OpenFeign).
  factory Voyage.fromJson(Map<String, dynamic> json) {
    return Voyage(
      (json['id'] ?? 0) as int,
      (json['busId'] ?? 0) as int,
      (json['ligneId'] ?? 0) as int,
      // le backend envoie "2026-12-28 07:30" -> on remplace l'espace par "T"
      DateTime.parse((json['heureDepart'] as String).replaceFirst(' ', 'T')),
      EtatVoyage.depuisCode(json['etat'] as String?),
      (json['minutesRetard'] ?? 0) as int,
      json['bus'] != null ? Bus.fromJson(json['bus']) : null,
      json['ligne'] != null ? Ligne.fromJson(json['ligne']) : null,
    );
  }

  int get id => _id;
  int get busId => _busId;
  int get ligneId => _ligneId;
  DateTime get heureDepart => _heureDepart;
  EtatVoyage get etat => _etat;
  int get minutesRetard => _minutesRetard;
  Bus? get bus => _bus;
  Ligne? get ligne => _ligne;

  // --- Méthodes ---
  bool estEnRetard() => _etat == EtatVoyage.retard;

  bool estAVenir() => _etat == EtatVoyage.planifie || _etat == EtatVoyage.enCours || estEnRetard();

  /// "07:30" (heures sur 24 h, avec un zéro devant si besoin)
  String heureFormatee() {
    final h = _heureDepart.hour.toString().padLeft(2, '0');
    final m = _heureDepart.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  /// Texte du badge : "Retard 10 min", "En route", "Planifié"...
  String libelleEtat() => estEnRetard() ? 'Retard $_minutesRetard min' : _etat.libelle;

  String get numeroLigne => _ligne?.numero ?? '$_ligneId';

  // --- Interface Affichable ---
  @override
  String titre() => 'Ligne $numeroLigne • ${heureFormatee()}';

  @override
  String sousTitre() {
    final bus = _bus != null ? 'Bus ${_bus.matricule}' : 'Bus n°$_busId';
    final trajet = _ligne != null ? ' — ${_ligne.depart} → ${_ligne.arrivee}' : '';
    return '$bus$trajet';
  }

  @override
  IconData icone() => Icons.directions_bus_rounded;
}
