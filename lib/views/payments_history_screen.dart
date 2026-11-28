import 'package:flutter/material.dart';
import '../data/format.dart';
import '../models/models.dart';
import '../widgets/widgets.dart';

class PaymentsHistoryScreen extends StatelessWidget {
  const PaymentsHistoryScreen({super.key, required this.group});
  final Group group;

  @override
  Widget build(BuildContext context) => RepoBuilder(
        builder: (context, repo) {
          final list = repo.paymentsOf(group.id);
          return Scaffold(
            appBar: AppBar(title: const Text('Historial de pagos')),
            body: list.isEmpty
                ? const EmptyState(icon: Icons.history_rounded, title: 'Sin pagos todavía', message: 'Cuando se registren pagos aparecerán aquí.')
                : ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      for (final p in list)
                        MenuTile(
                          icon: Icons.payments_rounded,
                          color: AppColors.green,
                          title: 'Pago de ${repo.userById(p.fromId).name.split(' ').first} a ${repo.userById(p.toId).name.split(' ').first}',
                          subtitle: fmtDate(p.date),
                          trailing: Text('+${money(p.amount)}', style: const TextStyle(color: AppColors.green, fontWeight: FontWeight.bold)),
                        ),
                    ],
                  ),
          );
        },
      );
}
