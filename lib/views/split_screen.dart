import 'package:flutter/material.dart';
import '../data/format.dart';
import '../models/models.dart';
import '../widgets/widgets.dart';

class SplitScreen extends StatelessWidget {
  const SplitScreen({super.key, required this.group, required this.expense});
  final Group group;
  final Expense expense;

  @override
  Widget build(BuildContext context) => RepoBuilder(
        builder: (context, repo) {
          final e = expense;
          final total = e.shares.values.fold(0.0, (s, v) => s + v);
          return Scaffold(
            appBar: AppBar(title: const Text('División de gastos')),
            body: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                AppCard(
                  child: Column(
                    children: [
                      Text(e.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17)),
                      const SizedBox(height: 4),
                      Text('Total: ${money(e.amount)}', style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w600)),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        children: [
                          for (final m in SplitMethod.values)
                            ChoiceChip(label: Text(m.label), selected: e.method == m, onSelected: null),
                        ],
                      ),
                    ],
                  ),
                ),
                for (final entry in e.shares.entries)
                  AppCard(
                    child: Row(
                      children: [
                        Avatar(repo.userById(entry.key).name, radius: 18),
                        const SizedBox(width: 12),
                        Expanded(child: Text(repo.userById(entry.key).name)),
                        Text(
                          e.amount > 0 ? '${(entry.value / e.amount * 100).toStringAsFixed(0)}%  ' : '',
                          style: TextStyle(color: Theme.of(context).hintColor),
                        ),
                        Text(money(entry.value), style: const TextStyle(fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ),
                const SizedBox(height: 6),
                Center(child: Text('Suma de la división: ${money(total)}', style: TextStyle(color: Theme.of(context).hintColor))),
              ],
            ),
          );
        },
      );
}
