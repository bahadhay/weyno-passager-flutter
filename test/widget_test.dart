import 'package:flutter_test/flutter_test.dart';
import 'package:weyno_passager/models/bus.dart';
import 'package:weyno_passager/models/voyage.dart';

/// Tests unitaires simples des modèles (pas besoin de Firebase)
void main() {
  test('Bus hérite de Vehicule', () {
    final bus = Bus(1, '123 TU 4567', 80, 'Mercedes', 'EN_SERVICE');
    expect(bus.type(), 'Bus');
    expect(bus.description(), 'Bus 123 TU 4567 (80 places)');
    expect(bus.estDisponible(), true);
  });

  test('Voyage lit le JSON du backend', () {
    final v = Voyage.fromJson({
      'id': 1, 'busId': 2, 'ligneId': 1, 'heureDepart': '2026-12-28 08:00',
      'etat': 'RETARD', 'minutesRetard': 10,
    });
    expect(v.estEnRetard(), true);
    expect(v.heureFormatee(), '08:00');
    expect(v.libelleEtat(), 'Retard 10 min');
  });
}
