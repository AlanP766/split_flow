import 'package:flutter/material.dart';
import '../data/format.dart';
import '../widgets/widgets.dart';
import 'add_member_screen.dart';
import 'debts_screen.dart';
import 'expenses_screen.dart';
import 'notifications_screen.dart';

class OrganizerHome extends StatelessWidget {
  const OrganizerHome({super.key});

  @override
  Widget build(BuildContext context) => RepoBuilder(
        builder: (context, repo) {
          final me = repo.me;
          final groups = repo.groupsOf(me);
          final total = repo.totalSpent(groups);
          return ListView(
            padding: EdgeInsets.zero,
            children: [
              PurpleHeader(
                title: 'Hola, ${me.name.split(' ').first} 👋',
                subtitle: 'Administra tu grupo',
                trailing: const NotificationBell(),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(child: StatTile(icon: Icons.groups_rounded, label: 'Grupos', value: '${groups.length}')),
                        const SizedBox(width: 12),
                        Expanded(child: StatTile(icon: Icons.payments_rounded, label: 'Gastos', value: money(total), color: AppColors.red)),
                      ],
                    ),
                    const SectionTitle('Mis grupos'),
                    if (groups.isEmpty)
                      const AppCard(child: Text('Crea tu primer grupo desde la pestaña Grupos.')),
                    for (final g in groups.take(3)) GroupTile(g),
                    const SectionTitle('Herramientas del organizador'),
                    MenuTile(
                      icon: Icons.person_add_alt_1_rounded,
                      title: 'Invitar integrantes',
                      onTap: () async {
                        final g = await pickGroup(context, groups);
                        if (g != null && context.mounted) push(context, AddMemberScreen(group: g));
                      },
                    ),
                    MenuTile(
                      icon: Icons.fact_check_rounded,
                      title: 'Revisar gastos',
                      onTap: () async {
                        final g = await pickGroup(context, groups);
                        if (g != null && context.mounted) push(context, ExpensesScreen(group: g));
                      },
                    ),
                    MenuTile(
                      icon: Icons.edit_note_rounded,
                      title: 'Corregir registros',
                      subtitle: 'Edita o elimina gastos',
                      onTap: () async {
                        final g = await pickGroup(context, groups);
                        if (g != null && context.mounted) push(context, ExpensesScreen(group: g));
                      },
                    ),
                    MenuTile(
                      icon: Icons.account_balance_wallet_rounded,
                      title: 'Consultar deudas',
                      onTap: () async {
                        final g = await pickGroup(context, groups);
                        if (g != null && context.mounted) push(context, DebtsScreen(group: g));
                      },
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      );
}
