import 'package:flutter/material.dart';
import '../data/format.dart';
import '../models/models.dart';
import '../widgets/widgets.dart';
import 'payments_history_screen.dart';
import 'register_payment_screen.dart';

class DebtsScreen extends StatelessWidget {
  const DebtsScreen({super.key, required this.group});
  final Group group;

  @override
  Widget build(BuildContext context) => RepoBuilder(
        builder: (context, repo) {
          final debts = repo.debts(group);
          return Scaffold(
            appBar: AppBar(title: const Text('Deudas entre integrantes')),
            body: debts.isEmpty
                ? const EmptyState(
                    icon: Icons.verified_rounded,
                    title: '¡Todo al corriente!',
                    message: 'Nadie le debe a nadie en este grupo.',
                  )
                : ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      for (final d in debts)
                        AppCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Avatar(repo.userById(d.fromId).name, radius: 20),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Text.rich(
                                      TextSpan(
                                        style: const TextStyle(fontSize: 15),
                                        children: [
                                          TextSpan(text: repo.userById(d.fromId).name.split(' ').first, style: const TextStyle(fontWeight: FontWeight.bold)),
                                          const TextSpan(text: ' debe a '),
                                          TextSpan(text: repo.userById(d.toId).name.split(' ').first, style: const TextStyle(fontWeight: FontWeight.bold)),
                                        ],
                                      ),
                                    ),
                                  ),
                                  Text(money(d.amount), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: AppColors.red)),
                                ],
                              ),
                              const SizedBox(height: 12),
                              PrimaryButton(
                                label: 'Registrar pago',
                                icon: Icons.check_circle_outline_rounded,
                                onPressed: () => push(context, RegisterPaymentScreen(group: group, debt: d)),
                              ),
                            ],
                          ),
                        ),
                      const SizedBox(height: 6),
                      SecondaryButton(
                        label: 'Historial de pagos',
                        icon: Icons.history_rounded,
                        onPressed: () => push(context, PaymentsHistoryScreen(group: group)),
                      ),
                    ],
                  ),
          );
        },
      );
}
