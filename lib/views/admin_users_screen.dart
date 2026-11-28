import 'package:flutter/material.dart';
import '../data/app_repository.dart';
import '../models/models.dart';
import '../widgets/widgets.dart';

class AdminUsersScreen extends StatelessWidget {
  const AdminUsersScreen({super.key});

  @override
  Widget build(BuildContext context) => RepoBuilder(
        builder: (context, repo) => Scaffold(
          appBar: AppBar(title: Text('Usuarios (${repo.users.length})')),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              for (final u in List.of(repo.users))
                AppCard(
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
                      IconButton(
                        icon: const Icon(Icons.delete_outline_rounded, color: AppColors.red),
                        onPressed: () async {
                          final ok = await confirmDialog(
                            context,
                            title: '¿Eliminar a ${u.name.split(' ').first}?',
                            message: 'Saldrá de todos sus grupos.',
                          );
                          if (!ok || !context.mounted) return;
                          final err = AppRepository.instance.deleteUser(u);
                          if (err != null) showMsg(context, err);
                        },
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      );
}
