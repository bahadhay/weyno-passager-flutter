import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../models/ligne.dart';
import '../models/notification_weyno.dart';
import '../models/voyage.dart';
import '../views/data/donnees_demo.dart';
import '../views/data/notifiers.dart';

/// Appels HTTP (GET uniquement) vers la gateway du backend Spring Boot.
///
/// L'application passager ne fait que LIRE les données du réseau :
/// les endpoints GET de la gateway sont publics (pas besoin de JWT).
/// Si le backend n'est pas lancé, on utilise des données de démonstration
/// pour que l'application reste utilisable.
class ApiService {
  // Dans Chrome, la gateway est sur localhost ; dans l'émulateur Android, l'ordinateur est 10.0.2.2
  static String get baseUrl => kIsWeb ? 'http://localhost:8888' : 'http://10.0.2.2:8888';

  /// Méthode générique : fait un GET et renvoie le JSON décodé.
  Future<dynamic> _get(String chemin) async {
    final reponse = await http
        .get(Uri.parse('$baseUrl$chemin'))
        .timeout(const Duration(seconds: 15)); // OpenFeign peut prendre quelques secondes au 1er appel
    if (reponse.statusCode != 200) {
      throw Exception('Erreur ${reponse.statusCode} sur $chemin');
    }
    backendHorsLigneNotifier.value = false;
    // utf8.decode : pour bien afficher les accents (é, è...)
    return jsonDecode(utf8.decode(reponse.bodyBytes));
  }

  Future<List<Ligne>> getLignes() async {
    try {
      final List<dynamic> json = await _get('/ligne-service/api/lignes');
      return json.map((e) => Ligne.fromJson(e)).toList();
    } catch (e) {
      debugPrint('Backend indisponible ($e) : données de démonstration');
      backendHorsLigneNotifier.value = true;
      return DonneesDemo.lignes();
    }
  }

  Future<Ligne?> getLigne(int id) async {
    try {
      final json = await _get('/ligne-service/api/lignes/$id');
      return Ligne.fromJson(json);
    } catch (e) {
      debugPrint('Backend indisponible ($e) : données de démonstration');
      backendHorsLigneNotifier.value = true;
      final lignes = DonneesDemo.lignes().where((l) => l.id == id);
      return lignes.isEmpty ? null : lignes.first;
    }
  }

  Future<List<Voyage>> getVoyages() async {
    try {
      final List<dynamic> json = await _get('/voyage-service/api/voyages');
      final voyages = json.map((e) => Voyage.fromJson(e)).toList();
      voyages.sort((a, b) => a.heureDepart.compareTo(b.heureDepart)); // tri par heure
      return voyages;
    } catch (e) {
      debugPrint('Backend indisponible ($e) : données de démonstration');
      backendHorsLigneNotifier.value = true;
      return DonneesDemo.voyages();
    }
  }

  Future<List<Voyage>> getVoyagesParLigne(int ligneId) async {
    try {
      final List<dynamic> json = await _get('/voyage-service/api/voyages/ligne/$ligneId');
      final voyages = json.map((e) => Voyage.fromJson(e)).toList();
      voyages.sort((a, b) => a.heureDepart.compareTo(b.heureDepart));
      return voyages;
    } catch (e) {
      debugPrint('Backend indisponible ($e) : données de démonstration');
      backendHorsLigneNotifier.value = true;
      return DonneesDemo.voyages().where((v) => v.ligneId == ligneId).toList();
    }
  }

  Future<List<NotificationWeyno>> getNotifications() async {
    try {
      final List<dynamic> json = await _get('/notification-service/api/notifications');
      final notifications = json.map((e) => NotificationWeyno.fromJson(e)).toList();
      notifications.sort((a, b) => b.date.compareTo(a.date)); // les plus récentes d'abord
      return notifications;
    } catch (e) {
      debugPrint('Backend indisponible ($e) : données de démonstration');
      backendHorsLigneNotifier.value = true;
      return DonneesDemo.notifications();
    }
  }
}
