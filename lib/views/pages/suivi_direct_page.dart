import 'dart:async';

import 'package:flutter/material.dart';

import '../../models/ligne.dart';
import '../../models/station.dart';
import '../../models/voyage.dart';
import '../../services/api_service.dart';
import '../data/constants.dart';
import '../widgets/bouton_principal_widget.dart';
import '../widgets/etat_badge.dart';

/// Écran 7 — Suivi en direct : carte simplifiée de la ligne avec le bus qui avance.
///
/// Les stations sont placées selon leurs vraies coordonnées GPS (latitude / longitude
/// venant du ligne-service). La position du bus est simulée entre les stations
/// et les données du voyage sont rechargées depuis le backend toutes les 10 secondes.
class SuiviDirectPage extends StatefulWidget {
  const SuiviDirectPage({super.key, required this.ligne});

  final Ligne ligne;

  @override
  State<SuiviDirectPage> createState() => _SuiviDirectPageState();
}

class _SuiviDirectPageState extends State<SuiviDirectPage> {
  Timer? _timerBus; // fait avancer le bus
  Timer? _timerDonnees; // recharge les données du backend
  double _progression = 0.15; // 0 = première station, 1 = dernière station
  int _secondesDepuisMaj = 0;
  Voyage? _voyage;

  @override
  void initState() {
    super.initState();
    _chargerVoyage();
    // Toutes les secondes : le bus avance un peu
    _timerBus = Timer.periodic(const Duration(seconds: 1), (_) {
      setState(() {
        _progression += 0.01;
        if (_progression > 1) _progression = 0; // le bus recommence la ligne
        _secondesDepuisMaj++;
      });
    });
    // Toutes les 10 secondes : on redemande le voyage au backend
    _timerDonnees = Timer.periodic(const Duration(seconds: 10), (_) => _chargerVoyage());
  }

  @override
  void dispose() {
    // Très important : arrêter les timers quand on quitte l'écran
    _timerBus?.cancel();
    _timerDonnees?.cancel();
    super.dispose();
  }

  Future<void> _chargerVoyage() async {
    final voyages = await ApiService().getVoyagesParLigne(widget.ligne.id);
    // on suit le premier voyage en route ou en retard, sinon le premier de la liste
    final enCours = voyages.where((v) => v.etat == EtatVoyage.enCours || v.estEnRetard()).toList();
    if (!mounted) return;
    setState(() {
      _voyage = enCours.isNotEmpty ? enCours.first : (voyages.isNotEmpty ? voyages.first : null);
      _secondesDepuisMaj = 0;
    });
  }

  /// Index de la prochaine station selon la progression du bus
  int get _indexProchaineStation {
    final n = widget.ligne.stations.length;
    if (n < 2) return 0;
    final index = (_progression * (n - 1)).floor() + 1;
    return index.clamp(0, n - 1);
  }

  /// Estimation simple : 3 minutes entre deux stations
  int get _minutesAvantArret {
    final n = widget.ligne.stations.length;
    if (n < 2) return 0;
    final position = _progression * (n - 1);
    final reste = _indexProchaineStation - position;
    return (reste * 3).ceil().clamp(1, 99);
  }

  @override
  Widget build(BuildContext context) {
    final stations = widget.ligne.stations;
    final prochaine = stations.isNotEmpty ? stations[_indexProchaineStation] : null;
    return Scaffold(
      backgroundColor: KColors.background,
      appBar: AppBar(
        backgroundColor: KColors.primary,
        foregroundColor: Colors.white,
        title: Text('Ligne ${widget.ligne.numero} • En direct', style: const TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 12),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(999)),
            child: const Row(
              children: [
                Icon(Icons.circle, color: KColors.erreur, size: 10),
                SizedBox(width: 4),
                Text('LIVE', style: TextStyle(color: KColors.erreur, fontWeight: FontWeight.bold, fontSize: 12)),
              ],
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // Carte de la ligne
          Expanded(
            child: Container(
              color: const Color(0xFFE8ECF2),
              child: CustomPaint(
                painter: _CartePainter(stations: stations, progression: _progression),
                child: const SizedBox.expand(),
              ),
            ),
          ),
          // Panneau d'informations en bas
          Container(
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    const CircleAvatar(
                      backgroundColor: KColors.primaryContainer,
                      child: Icon(Icons.directions_bus_rounded, color: KColors.primary),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(_voyage?.bus != null ? 'Bus ${_voyage!.bus!.matricule}' : 'Bus de la ligne',
                              style: TextStyleConstants.titreCarte),
                          Text(
                            _voyage?.bus != null
                                ? '${_voyage!.bus!.marque} • ${_voyage!.bus!.capacite} places'
                                : 'En attente des données',
                            style: TextStyleConstants.description,
                          ),
                        ],
                      ),
                    ),
                    if (_voyage != null) EtatBadge(voyage: _voyage!),
                  ],
                ),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(color: KColors.background, borderRadius: BorderRadius.circular(12)),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Prochain arrêt', style: TextStyleConstants.description),
                            Text(prochaine?.nom ?? '-', style: TextStyleConstants.titreSection),
                          ],
                        ),
                      ),
                      Text('$_minutesAvantArret min',
                          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: KColors.primary)),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                Text('Mis à jour il y a $_secondesDepuisMaj s',
                    textAlign: TextAlign.center, style: TextStyleConstants.description),
                const SizedBox(height: 10),
                BoutonPrincipalWidget(
                  texte: "M'avertir à l'approche",
                  icone: Icons.notifications_active_outlined,
                  onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Vous serez averti avant l\'arrivée à ${prochaine?.nom ?? 'la station'}.')),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Dessine la ligne : un trait bleu qui relie les stations, et le bus.
class _CartePainter extends CustomPainter {
  _CartePainter({required this.stations, required this.progression});

  final List<Station> stations;
  final double progression;

  @override
  void paint(Canvas canvas, Size size) {
    if (stations.isEmpty) return;
    // Rues du fond (simple quadrillage blanc)
    final rue = Paint()
      ..color = Colors.white
      ..strokeWidth = 6;
    for (double x = 40; x < size.width; x += 90) {
      canvas.drawLine(Offset(x, 0), Offset(x - 30, size.height), rue);
    }
    for (double y = 50; y < size.height; y += 80) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y + 20), rue);
    }

    // Conversion latitude / longitude -> position à l'écran
    final lats = stations.map((s) => s.latitude).toList();
    final lngs = stations.map((s) => s.longitude).toList();
    final minLat = lats.reduce((a, b) => a < b ? a : b), maxLat = lats.reduce((a, b) => a > b ? a : b);
    final minLng = lngs.reduce((a, b) => a < b ? a : b), maxLng = lngs.reduce((a, b) => a > b ? a : b);
    const marge = 50.0;
    Offset position(Station s) {
      final x = maxLng == minLng ? 0.5 : (s.longitude - minLng) / (maxLng - minLng);
      final y = maxLat == minLat ? 0.5 : (s.latitude - minLat) / (maxLat - minLat);
      // le nord est en haut : on inverse y
      return Offset(marge + x * (size.width - 2 * marge), marge + (1 - y) * (size.height - 2 * marge));
    }

    final points = stations.map(position).toList();

    // Trait de la ligne
    final trait = Paint()
      ..color = KColors.primary
      ..strokeWidth = 5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    final chemin = Path()..moveTo(points.first.dx, points.first.dy);
    for (final p in points.skip(1)) {
      chemin.lineTo(p.dx, p.dy);
    }
    canvas.drawPath(chemin, trait);

    // Stations : rond blanc bordé de bleu + nom
    for (int i = 0; i < points.length; i++) {
      canvas.drawCircle(points[i], 8, Paint()..color = Colors.white);
      canvas.drawCircle(points[i], 8, trait..strokeWidth = 3);
      final texte = TextPainter(
        text: TextSpan(
          text: stations[i].nom,
          style: const TextStyle(color: KColors.texte, fontSize: 12, fontWeight: FontWeight.w600),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      // si le nom dépasse à droite de l'écran, on l'écrit à gauche du point
      final aDroite = points[i].dx + 12 + texte.width < size.width;
      texte.paint(canvas, points[i] + Offset(aDroite ? 12 : -12 - texte.width, -8));
    }

    // Position du bus entre deux stations
    final segment = progression * (points.length - 1);
    final i = segment.floor().clamp(0, points.length - 2);
    final t = segment - i;
    final bus = Offset.lerp(points[i], points[i + 1], t)!;
    canvas.drawCircle(bus, 22, Paint()..color = KColors.primary.withValues(alpha: 0.2));
    canvas.drawCircle(bus, 14, Paint()..color = KColors.primary);
    final icone = TextPainter(
      text: TextSpan(
        text: String.fromCharCode(Icons.directions_bus_rounded.codePoint),
        style: TextStyle(fontSize: 18, fontFamily: Icons.directions_bus_rounded.fontFamily, color: Colors.white),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    icone.paint(canvas, bus - Offset(icone.width / 2, icone.height / 2));
  }

  @override
  bool shouldRepaint(covariant _CartePainter oldDelegate) => oldDelegate.progression != progression;
}
