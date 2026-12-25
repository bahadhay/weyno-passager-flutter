import 'package:flutter/material.dart';

import '../../models/notification_weyno.dart';
import '../../services/api_service.dart';
import '../../services/firestore_service.dart';
import '../data/constants.dart';
import '../data/notifiers.dart';
import '../widgets/carte_affichable.dart';

/// Écran 8 — Notifications : retards et départs créés par le backend (RabbitMQ).
/// Les notifications non lues sont sur fond bleu clair avec un point rouge.
/// Les ids lus sont enregistrés dans Firestore (users/{uid}.lues).
class NotificationsPage extends StatefulWidget {
  const NotificationsPage({super.key});

  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  late Future<List<NotificationWeyno>> _notifications;

  @override
  void initState() {
    super.initState();
    _notifications = ApiService().getNotifications();
  }

  Future<void> _marquerLues(List<int> ids) async {
    final utilisateur = utilisateurNotifier.value;
    if (utilisateur == null || ids.isEmpty) return;
    await FirestoreService().marquerLues(uid: utilisateur.uid, ids: ids);
    if (!mounted) return;
    setState(() {
      for (final id in ids) {
        if (!utilisateur.lues.contains(id)) utilisateur.lues.add(id);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<NotificationWeyno>>(
      future: _notifications,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        final notifications = snapshot.data ?? [];
        final utilisateur = utilisateurNotifier.value;
        final nonLues = notifications.where((n) => !(utilisateur?.aLu(n.id) ?? false)).toList();
        final aujourdhui = notifications.where((n) => n.estDAujourdhui()).toList();
        final avant = notifications.where((n) => !n.estDAujourdhui()).toList();

        return RefreshIndicator(
          onRefresh: () async {
            setState(() => _notifications = ApiService().getNotifications());
            await _notifications;
          },
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text('${nonLues.length} non lue${nonLues.length > 1 ? 's' : ''}',
                        style: TextStyleConstants.titreCarte),
                  ),
                  TextButton(
                    onPressed: () => _marquerLues(nonLues.map((n) => n.id).toList()),
                    child: const Text('Tout marquer comme lu', style: TextStyle(fontWeight: FontWeight.w600)),
                  ),
                ],
              ),
              if (notifications.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(24),
                  child: Text('Aucune notification pour le moment.', textAlign: TextAlign.center),
                ),
              if (aujourdhui.isNotEmpty) const _TitreGroupe(texte: "AUJOURD'HUI"),
              ...aujourdhui.map((n) => _carte(n, utilisateur?.aLu(n.id) ?? false)),
              if (avant.isNotEmpty) const _TitreGroupe(texte: 'PLUS TÔT'),
              ...avant.map((n) => _carte(n, utilisateur?.aLu(n.id) ?? false)),
            ],
          ),
        );
      },
    );
  }

  /// Une notification : même widget CarteAffichable que les lignes et les voyages
  Widget _carte(NotificationWeyno n, bool lue) {
    return CarteAffichable(
      item: n,
      fond: lue ? Colors.white : KColors.unread,
      titreEnGras: !lue,
      couleurIcone: n.estRetard() ? KColors.retard : KColors.primary,
      fondIcone: n.estRetard() ? KColors.retardContainer : KColors.primaryContainer,
      bas: n.heure(),
      trailing: lue ? null : const Icon(Icons.circle, color: KColors.erreur, size: 10),
      onTap: () => _marquerLues([n.id]),
    );
  }
}

class _TitreGroupe extends StatelessWidget {
  const _TitreGroupe({required this.texte});

  final String texte;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 10),
      child: Text(texte, style: TextStyleConstants.label.copyWith(fontWeight: FontWeight.w600)),
    );
  }
}
