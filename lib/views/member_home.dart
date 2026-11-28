import 'package:flutter/material.dart';
import '../data/format.dart';
import '../widgets/widgets.dart';
import 'notifications_screen.dart';

class MemberHome extends StatelessWidget {
  const MemberHome({super.key});

  @override
  Widget build(BuildContext context) => RepoBuilder(
        builder: (context, repo) {
          final me = repo.me;
          final groups = repo.groupsOf(me);
          final t = repo.userTotals(me.id);
          return ListView(
            padding: EdgeInsets.zero,
            children: [
              PurpleHeader(
                title: '¡Hola, ${me.name.split(' ').first}! 👋',
                subtitle: 'Tus grupos y gastos',
                trailing: const NotificationBell(),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(child: StatTile(icon: Icons.arrow_upward_rounded, label: 'Debes', value: money(t.owe), color: AppColors.red)),
                        const SizedBox(width: 12),
                        Expanded(child: StatTile(icon: Icons.arrow_downward_rounded, label: 'Te deben', value: money(t.owed), color: AppColors.green)),
                      ],
                    ),
                    const SectionTitle('Mis grupos'),
                    if (groups.isEmpty)
                      const AppCard(child: Text('Aún no perteneces a ningún grupo. Pide a un organizador que te invite con tu correo.')),
                    for (final g in groups.take(4)) GroupTile(g),
                    const SizedBox(height: 6),
                    AppCard(
                      color: AppColors.soft,
                      child: Row(
                        children: [
                          const Icon(Icons.lightbulb_outline_rounded, color: AppColors.primary),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('Recomendación', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black87)),
                                Text(
                                  t.owe > 0
                                      ? 'Tienes ${money(t.owe)} pendientes. Entra a un grupo y registra tu pago.'
                                      : 'Estás al corriente. ¡Buen trabajo!',
                                  style: const TextStyle(color: Colors.black87),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      );
}
