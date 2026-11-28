import 'package:flutter/material.dart';
import '../data/format.dart';
import '../models/models.dart';
import '../widgets/widgets.dart';

class StatisticsScreen extends StatelessWidget {
  const StatisticsScreen({super.key, this.group, this.standalone = false});
  final Group? group;
  final bool standalone;

  @override
  Widget build(BuildContext context) => RepoBuilder(
        builder: (context, repo) {
          final g = group;
          final groups = g != null ? [g] : repo.groupsOf(repo.me);
          final total = repo.totalSpent(groups);
          final cats = repo.byCategory(groups).entries.toList()
            ..sort((a, b) => b.value.compareTo(a.value));
          final monthly = repo.monthly(groups);
          final maxM = monthly.fold<double>(0, (m, e) => e.value > m ? e.value : m);
          return Scaffold(
            appBar: AppBar(
              title: Text(g != null ? 'Estadísticas del grupo' : 'Estadísticas'),
              automaticallyImplyLeading: standalone || g != null,
            ),
            body: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(colors: [AppColors.primary, AppColors.primaryDark]),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Gastos totales', style: TextStyle(color: Colors.white70)),
                      const SizedBox(height: 4),
                      Text(money(total), style: const TextStyle(color: Colors.white, fontSize: 34, fontWeight: FontWeight.bold)),
                      Text('${groups.length} grupo(s)', style: const TextStyle(color: Colors.white70)),
                    ],
                  ),
                ),
                const SectionTitle('Gastos por categoría'),
                if (cats.isEmpty) const AppCard(child: Text('Aún no hay gastos para mostrar.')),
                for (final c in cats)
                  AppCard(
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Icon(c.key.icon, color: c.key.color, size: 20),
                            const SizedBox(width: 8),
                            Expanded(child: Text(c.key.label, style: const TextStyle(fontWeight: FontWeight.w600))),
                            Text(money(c.value), style: const TextStyle(fontWeight: FontWeight.bold)),
                          ],
                        ),
                        const SizedBox(height: 8),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          child: LinearProgressIndicator(
                            value: total == 0 ? 0 : c.value / total,
                            minHeight: 8,
                            color: c.key.color,
                            backgroundColor: c.key.color.withValues(alpha: 0.15),
                          ),
                        ),
                      ],
                    ),
                  ),
                const SectionTitle('Tendencia mensual'),
                AppCard(
                  child: SizedBox(
                    height: 170,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        for (final e in monthly)
                          Expanded(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                Text(
                                  e.value >= 1000 ? '${(e.value / 1000).toStringAsFixed(1)}k' : e.value.round().toString(),
                                  style: const TextStyle(fontSize: 10),
                                ),
                                const SizedBox(height: 4),
                                Container(
                                  height: maxM == 0 ? 4 : 4 + 100 * e.value / maxM,
                                  margin: const EdgeInsets.symmetric(horizontal: 6),
                                  decoration: BoxDecoration(
                                    color: AppColors.primary,
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(e.key, style: const TextStyle(fontSize: 11)),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      );
}
