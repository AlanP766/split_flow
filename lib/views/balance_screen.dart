import 'package:flutter/material.dart';
import '../data/format.dart';
import '../models/models.dart';
import '../widgets/widgets.dart';
import 'debts_screen.dart';

class BalanceScreen extends StatelessWidget {
  const BalanceScreen({super.key, required this.group});
  final Group group;

  @override
  Widget build(BuildContext context) => RepoBuilder(
        builder: (context, repo) {
          final bal = repo.balances(group);
          final total = bal.values.fold(0.0, (s, v) => s + v);
          return Scaffold(
            appBar: AppBar(title: const Text('Balance del grupo')),
            body: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                for (final u in repo.membersOf(group))
                  Builder(builder: (_) {
                    final v = bal[u.id] ?? 0;
                    final color = v > 0.01 ? AppColors.green : (v < -0.01 ? AppColors.red : Colors.grey);
                    return AppCard(
                      child: Row(
                        children: [
                          Avatar(u.name, radius: 20),
                          const SizedBox(width: 12),
                          Expanded(child: Text(u.name, style: const TextStyle(fontWeight: FontWeight.w600))),
                          Text(signedMoney(v), style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 16)),
                        ],
                      ),
                    );
                  }),
                const SizedBox(height: 6),
                Center(child: Text('Saldo total: ${money(total.abs() < 0.01 ? 0 : total)}', style: const TextStyle(fontWeight: FontWeight.w600))),
                const SizedBox(height: 4),
                Center(
                  child: Text('Verde: le deben · Rojo: debe',
                      style: TextStyle(color: Theme.of(context).hintColor, fontSize: 12.5)),
                ),
                const SizedBox(height: 18),
                PrimaryButton(
                  label: 'Ver deudas entre integrantes',
                  icon: Icons.swap_horiz_rounded,
                  onPressed: () => push(context, DebtsScreen(group: group)),
                ),
              ],
            ),
          );
        },
      );
}
