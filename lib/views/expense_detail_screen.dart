import 'package:flutter/material.dart';
import '../data/app_repository.dart';
import '../data/format.dart';
import '../models/models.dart';
import '../widgets/widgets.dart';
import 'add_expense_screen.dart';
import 'split_screen.dart';

class ExpenseDetailScreen extends StatelessWidget {
  const ExpenseDetailScreen({super.key, required this.group, required this.expense});
  final Group group;
  final Expense expense;

  @override
  Widget build(BuildContext context) => RepoBuilder(
        builder: (context, repo) {
          final e = expense;
          final canEdit = repo.canManage(group) || e.paidBy == repo.me.id;
          return Scaffold(
            appBar: AppBar(title: const Text('Detalle del gasto')),
            body: ListView(
              padding: const EdgeInsets.all(24),
              children: [
                Center(child: IconBox(e.category.icon, color: e.category.color, size: 84)),
                const SizedBox(height: 14),
                Center(child: Text(e.title, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold))),
                Center(child: Text(money(e.amount), style: const TextStyle(fontSize: 34, fontWeight: FontWeight.bold, color: AppColors.primary))),
                const SizedBox(height: 18),
                AppCard(
                  child: Column(
                    children: [
                      _row('Pagó', repo.userById(e.paidBy).name),
                      _row('Fecha', fmtDate(e.date)),
                      _row('Categoría', e.category.label),
                      _row('División', e.method.label),
                    ],
                  ),
                ),
                SecondaryButton(
                  label: 'Ver división',
                  icon: Icons.pie_chart_outline_rounded,
                  onPressed: () => push(context, SplitScreen(group: group, expense: e)),
                ),
                if (canEdit) ...[
                  const SizedBox(height: 10),
                  PrimaryButton(
                    label: 'Editar',
                    icon: Icons.edit_rounded,
                    onPressed: () => push(context, AddExpenseScreen(group: group, expense: e)),
                  ),
                  const SizedBox(height: 10),
                  PrimaryButton(
                    label: 'Eliminar',
                    icon: Icons.delete_outline_rounded,
                    danger: true,
                    onPressed: () async {
                      final ok = await confirmDialog(
                        context,
                        title: '¿Eliminar este gasto?',
                        message: 'Esta acción no se puede deshacer.',
                      );
                      if (ok && context.mounted) {
                        Navigator.pop(context);
                        AppRepository.instance.deleteExpense(e);
                      }
                    },
                  ),
                ],
              ],
            ),
          );
        },
      );

  Widget _row(String k, String v) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(k, style: const TextStyle(color: Colors.grey)),
            Flexible(child: Text(v, style: const TextStyle(fontWeight: FontWeight.w600), textAlign: TextAlign.end)),
          ],
        ),
      );
}
