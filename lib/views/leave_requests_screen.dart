import 'package:flutter/material.dart';
import '../data/app_repository.dart';
import '../data/format.dart';
import '../models/models.dart';
import '../widgets/widgets.dart';

/// Diálogo para que un integrante pida salirse del grupo.
Future<void> askLeaveGroup(BuildContext context, Group g) async {
  final reason = await askText(
    context,
    title: 'Solicitar salir del grupo',
    message: 'Tu solicitud le llegará al organizador de "${g.name}".',
    hint: 'Motivo (opcional)',
    confirmLabel: 'Enviar',
    maxLines: 3,
  );
  if (reason == null || !context.mounted) return;
  final err = AppRepository.instance.requestLeave(g, reason);
  showMsg(context, err ?? 'Solicitud enviada al organizador');
}

/// El organizador (o admin) aprueba o rechaza solicitudes de salida.
class LeaveRequestsScreen extends StatelessWidget {
  const LeaveRequestsScreen({super.key, required this.group});
  final Group group;

  @override
  Widget build(BuildContext context) => RepoBuilder(
        builder: (context, repo) {
          final all = repo.leaveRequestsFor(group);
          final pending = all.where((l) => l.status == LeaveStatus.pending).toList();
          final done = all.where((l) => l.status != LeaveStatus.pending).toList();
          return Scaffold(
            appBar: AppBar(title: const Text('Solicitudes de salida')),
            body: all.isEmpty
                ? const EmptyState(
                    icon: Icons.exit_to_app_rounded,
                    title: 'Sin solicitudes',
                    message: 'Cuando un integrante pida salirse del grupo aparecerá aquí.',
                  )
                : ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      if (pending.isNotEmpty) const SectionTitle('Pendientes'),
                      for (final l in pending)
                        AppCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Avatar(l.userName, radius: 20),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(l.userName, style: const TextStyle(fontWeight: FontWeight.w600)),
                                        Text(timeAgo(l.createdAt),
                                            style: TextStyle(fontSize: 12.5, color: Theme.of(context).hintColor)),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              if (l.reason.isNotEmpty) ...[
                                const SizedBox(height: 8),
                                Text('Motivo: ${l.reason}'),
                              ],
                              const SizedBox(height: 12),
                              Row(
                                children: [
                                  Expanded(
                                    child: OutlinedButton(
                                      onPressed: () => AppRepository.instance.rejectLeave(l),
                                      child: const Text('Rechazar'),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: FilledButton(
                                      onPressed: () {
                                        AppRepository.instance.approveLeave(l);
                                        showMsg(context, '${l.userName} salió del grupo');
                                      },
                                      child: const Text('Aprobar'),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      if (done.isNotEmpty) const SectionTitle('Historial'),
                      for (final l in done)
                        MenuTile(
                          icon: l.status == LeaveStatus.approved ? Icons.check_circle_rounded : Icons.cancel_rounded,
                          color: l.status == LeaveStatus.approved ? AppColors.green : AppColors.red,
                          title: l.userName,
                          subtitle: l.status == LeaveStatus.approved ? 'Aprobada' : 'Rechazada',
                        ),
                    ],
                  ),
          );
        },
      );
}
