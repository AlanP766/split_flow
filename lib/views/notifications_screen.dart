import 'package:flutter/material.dart';
import '../data/app_repository.dart';
import '../data/format.dart';
import '../models/models.dart';
import '../widgets/widgets.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  IconData _icon(NotifType t) {
    switch (t) {
      case NotifType.expense:
        return Icons.receipt_long_rounded;
      case NotifType.payment:
        return Icons.payments_rounded;
      case NotifType.reminder:
        return Icons.alarm_rounded;
      case NotifType.group:
        return Icons.groups_rounded;
    }
  }

  @override
  Widget build(BuildContext context) => RepoBuilder(
        builder: (context, repo) {
          final invites = repo.pendingIncoming;
          final empty = invites.isEmpty && repo.notifications.isEmpty;
          return Scaffold(
            appBar: AppBar(
              title: const Text('Notificaciones'),
              actions: [
                if (repo.notifications.isNotEmpty)
                  IconButton(
                    tooltip: 'Limpiar actividad',
                    icon: const Icon(Icons.delete_sweep_outlined),
                    onPressed: AppRepository.instance.clearNotifications,
                  ),
              ],
            ),
            body: empty
                ? const EmptyState(icon: Icons.notifications_off_outlined, title: 'Sin notificaciones')
                : ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      if (invites.isNotEmpty) ...[
                        const SectionTitle('Invitaciones a grupos'),
                        for (final inv in invites)
                          AppCard(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    const IconBox(Icons.mail_rounded),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text('${inv.fromName} te invitó a "${inv.groupName}"',
                                              style: const TextStyle(fontWeight: FontWeight.w600)),
                                          Text(timeAgo(inv.createdAt),
                                              style: TextStyle(fontSize: 12.5, color: Theme.of(context).hintColor)),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                Row(
                                  children: [
                                    Expanded(
                                      child: OutlinedButton(
                                        onPressed: () => AppRepository.instance.rejectInvitation(inv),
                                        child: const Text('Rechazar'),
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: FilledButton(
                                        onPressed: () {
                                          AppRepository.instance.acceptInvitation(inv);
                                          showMsg(context, 'Te uniste a "${inv.groupName}"');
                                        },
                                        child: const Text('Aceptar'),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                      ],
                      if (repo.notifications.isNotEmpty) ...[
                        const SectionTitle('Actividad'),
                        for (final n in repo.notifications)
                          MenuTile(icon: _icon(n.type), title: n.title, subtitle: timeAgo(n.date)),
                      ],
                    ],
                  ),
          );
        },
      );
}
