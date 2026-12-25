import 'package:flutter/material.dart';

import 'affichable.dart';

/// Une notification créée par le notification-service (via RabbitMQ)
/// quand un bus part ou prend du retard.
/// On l'appelle NotificationWeyno pour ne pas confondre avec la classe
/// Notification de Flutter.
class NotificationWeyno implements Affichable {
  final int _id;
  final String _titre;
  final String _message;
  final int _ligneId;
  final String _type; // RETARD ou DEPART
  final DateTime _date;

  NotificationWeyno(this._id, this._titre, this._message, this._ligneId, this._type, this._date);

  factory NotificationWeyno.fromJson(Map<String, dynamic> json) {
    return NotificationWeyno(
      (json['id'] ?? 0) as int,
      (json['titre'] ?? '') as String,
      (json['message'] ?? '') as String,
      (json['ligneId'] ?? 0) as int,
      (json['type'] ?? 'DEPART') as String,
      DateTime.parse((json['dateCreation'] as String).replaceFirst(' ', 'T')),
    );
  }

  int get id => _id;
  String get message => _message;
  int get ligneId => _ligneId;
  String get type => _type;
  DateTime get date => _date;

  bool estRetard() => _type == 'RETARD';

  /// La notification date-t-elle d'aujourd'hui ?
  bool estDAujourdhui() {
    final maintenant = DateTime.now();
    return _date.year == maintenant.year && _date.month == maintenant.month && _date.day == maintenant.day;
  }

  String heure() =>
      '${_date.hour.toString().padLeft(2, '0')}:${_date.minute.toString().padLeft(2, '0')}';

  // --- Interface Affichable ---
  @override
  String titre() => _titre;

  @override
  String sousTitre() => _message;

  @override
  IconData icone() => estRetard() ? Icons.warning_amber_rounded : Icons.departure_board_rounded;
}
