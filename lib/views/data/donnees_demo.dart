import '../../models/bus.dart';
import '../../models/ligne.dart';
import '../../models/notification_weyno.dart';
import '../../models/station.dart';
import '../../models/voyage.dart';

/// Données de démonstration (les mêmes que celles insérées par Flyway dans le backend).
/// Elles sont utilisées seulement si le backend Spring n'est pas lancé.
class DonneesDemo {
  static List<Ligne> lignes() => [
        Ligne(1, '12', 'Hay Riadh - Sahloul', 'Hay Riadh 5', 'Sahloul', [
          Station(1, 'Hay Riadh 5', 1, 35.8040, 10.6160),
          Station(2, 'Cité Erriadh', 2, 35.8085, 10.6100),
          Station(3, 'Khezama', 3, 35.8330, 10.6050),
          Station(4, 'Sahloul', 4, 35.8390, 10.5930),
        ]),
        Ligne(2, '5', 'Sousse Centre - Kantaoui', 'Bab Jedid', 'Port El Kantaoui', [
          Station(5, 'Bab Jedid', 1, 35.8270, 10.6380),
          Station(6, 'Boujaafar', 2, 35.8350, 10.6400),
          Station(7, 'Port El Kantaoui', 3, 35.8920, 10.5960),
        ]),
      ];

  static List<Voyage> voyages() {
    final l = lignes();
    final bus1 = Bus(1, '123 TU 4567', 80, 'Mercedes', 'EN_SERVICE');
    final bus2 = Bus(2, '201 TU 1188', 90, 'Iveco', 'EN_SERVICE');
    final aujourdhui = DateTime.now();
    DateTime a(int h, int m) => DateTime(aujourdhui.year, aujourdhui.month, aujourdhui.day, h, m);
    return [
      Voyage(1, 1, 1, a(7, 30), EtatVoyage.enCours, 0, bus1, l[0]),
      Voyage(2, 2, 1, a(8, 0), EtatVoyage.retard, 10, bus2, l[0]),
      Voyage(3, 1, 2, a(9, 15), EtatVoyage.planifie, 0, bus1, l[1]),
      Voyage(4, 2, 1, a(10, 0), EtatVoyage.planifie, 0, bus2, l[0]),
    ];
  }

  static List<NotificationWeyno> notifications() {
    final maintenant = DateTime.now();
    return [
      NotificationWeyno(1, 'Retard ligne 12', 'Le bus 201 TU 1188 de la ligne 12 a 10 min de retard.', 1,
          'RETARD', maintenant.subtract(const Duration(minutes: 20))),
      NotificationWeyno(2, 'Départ ligne 12', 'Le bus 123 TU 4567 de la ligne 12 vient de partir.', 1, 'DEPART',
          maintenant.subtract(const Duration(minutes: 50))),
      NotificationWeyno(3, 'Retard ligne 5', 'Le bus 123 TU 4567 de la ligne 5 a 5 min de retard.', 2, 'RETARD',
          maintenant.subtract(const Duration(days: 1))),
    ];
  }
}
