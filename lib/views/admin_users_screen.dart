import 'package:flutter/material.dart';
import '../data/app_repository.dart';
import '../models/models.dart';
import '../widgets/widgets.dart';

class AdminUsersScreen extends StatelessWidget {
  const AdminUsersScreen({super.key});

  Future<void> _block(BuildContext context, AppUser u) async {
    final reason = await askText(
      context,
      icon: Icons.block_rounded,
      title: '¿Bloquear a ${u.name.split(' ').first}?',
      message: 'No podrá iniciar sesión hasta que lo desbloquees.',
      hint: 'Motivo (opcional)',
      confirmLabel: 'Bloquear',
      danger: true,
    );
    if (reason == null || !context.mounted) return;
    final err = await AppRepository.instance.blockUser(u, reason);
    if (!context.mounted) return;
    showMsg(context, err ?? '${u.name} fue bloqueado');
  }

  @override
  Widget build(BuildContext context) => RepoBuilder(
        builder: (context, repo) => Scaffold(
          appBar: AppBar(title: Text('Usuarios (${repo.users.length})')),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              for (final u in List.of(repo.users))
                AppCard(
                  key: ValueKey(u.id),
                  child: Row(
                    children: [
                      Avatar(u.name),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(u.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                            Text(u.email.isEmpty ? 'Invitado' : u.email,
                                style: TextStyle(fontSize: 12.5, color: Theme.of(context).hintColor)),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                if (u.blocked)
                                  const Chip(
                                    label: Text('Bloqueado'),
                                    visualDensity: VisualDensity.compact,
                                    labelStyle: TextStyle(color: AppColors.red, fontSize: 12),
                                  )
                                else if (!u.guest)
                                  const Chip(
                                    label: Text('Activo'),
                                    visualDensity: VisualDensity.compact,
                                    labelStyle: TextStyle(color: AppColors.green, fontSize: 12),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      PopupMenuButton<UserRole>(
                        tooltip: 'Cambiar rol',
                        initialValue: u.role,
                        onSelected: (r) => AppRepository.instance.changeUserRole(u, r),
                        itemBuilder: (_) => [
                          for (final r in UserRole.values) PopupMenuItem(value: r, child: Text(r.label)),
                        ],
                        child: Chip(label: Text(u.role.label), visualDensity: VisualDensity.compact),
                      ),
                      PopupMenuButton<String>(
                        onSelected: (v) async {
                          if (v == 'block') {
                            await _block(context, u);
                          } else if (v == 'unblock') {
                            final err = await AppRepository.instance.unblockUser(u);
                            if (!context.mounted) return;
                            showMsg(context, err ?? '${u.name} fue desbloqueado');
                          } else if (v == 'delete') {
                            final ok = await confirmDialog(
                              context,
                              title: '¿Eliminar a ${u.name.split(' ').first}?',
                              message:
                                  'Se eliminará su cuenta por completo, con sus gastos, pagos e invitaciones, y no podrá volver a entrar con ella. Esta acción no se puede deshacer.',
                            );
                            if (!ok || !context.mounted) return;
                            final err = AppRepository.instance.deleteUser(u);
                            if (err != null) showMsg(context, err);
                          }
                        },
                        itemBuilder: (_) => [
                          if (!u.guest && u.id != repo.me.id)
                            u.blocked
                                ? const PopupMenuItem(value: 'unblock', child: Text('Desbloquear'))
                                : const PopupMenuItem(value: 'block', child: Text('Bloquear')),
                          if (u.id != repo.me.id)
                            const PopupMenuItem(value: 'delete', child: Text('Eliminar cuenta')),
                        ],
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      );
}
