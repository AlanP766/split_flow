import 'package:flutter/material.dart';
import '../widgets/widgets.dart';
import 'admin_reports_screen.dart';
import 'admin_users_screen.dart';
import 'groups_screen.dart';
import 'notifications_screen.dart';
import 'settings_screen.dart';
import 'statistics_screen.dart';

class AdminHome extends StatelessWidget {
  const AdminHome({super.key});

  @override
  Widget build(BuildContext context) => RepoBuilder(
        builder: (context, repo) => ListView(
          padding: EdgeInsets.zero,
          children: [
            PurpleHeader(
              title: 'Panel de administrador',
              subtitle: 'Gestiona usuarios y grupos',
              trailing: const NotificationBell(),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(child: StatTile(icon: Icons.person_rounded, label: 'Usuarios', value: '${repo.users.length}')),
                      const SizedBox(width: 12),
                      Expanded(child: StatTile(icon: Icons.groups_rounded, label: 'Grupos', value: '${repo.groups.length}', color: AppColors.green)),
                    ],
                  ),
                  const SectionTitle('Acciones rápidas'),
                  MenuTile(
                    icon: Icons.flag_rounded,
                    color: AppColors.red,
                    title: 'Reportes de usuarios',
                    subtitle: '${repo.openReports.length} pendientes',
                    onTap: () => push(context, const AdminReportsScreen()),
                  ),
                  MenuTile(icon: Icons.manage_accounts_rounded, title: 'Gestionar usuarios', onTap: () => push(context, const AdminUsersScreen())),
                  MenuTile(icon: Icons.groups_rounded, title: 'Gestionar grupos', onTap: () => push(context, const GroupsScreen(standalone: true))),
                  MenuTile(icon: Icons.bar_chart_rounded, title: 'Ver reportes', onTap: () => push(context, const StatisticsScreen(standalone: true))),
                  MenuTile(icon: Icons.settings_rounded, title: 'Configuración global', onTap: () => push(context, const SettingsScreen())),
                  const SectionTitle('Actividad reciente'),
                  if (repo.notifications.isEmpty) const AppCard(child: Text('Sin actividad reciente')),
                  for (final n in repo.notifications.take(3))
                    MenuTile(icon: Icons.history_rounded, title: n.title),
                ],
              ),
            ),
          ],
        ),
      );
}
