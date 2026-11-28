import 'package:flutter/material.dart';
import '../data/format.dart';
import '../models/models.dart';
import '../widgets/widgets.dart';
import 'add_expense_screen.dart';
import 'expense_detail_screen.dart';

class ExpensesScreen extends StatefulWidget {
  const ExpensesScreen({super.key, required this.group});
  final Group group;

  @override
  State<ExpensesScreen> createState() => _ExpensesScreenState();
}

class _ExpensesScreenState extends State<ExpensesScreen> {
  String _q = '';
  ExpenseCategory? _cat;

  @override
  Widget build(BuildContext context) => RepoBuilder(
        builder: (context, repo) {
          final all = repo.expensesOf(widget.group.id);
          final list = all
              .where((e) => e.title.toLowerCase().contains(_q.toLowerCase()) && (_cat == null || e.category == _cat))
              .toList();
          return Scaffold(
            appBar: AppBar(title: const Text('Gastos del grupo')),
            floatingActionButton: FloatingActionButton(
              onPressed: () => push(context, AddExpenseScreen(group: widget.group)),
              child: const Icon(Icons.add_rounded),
            ),
            body: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                  child: TextField(
                    onChanged: (v) => setState(() => _q = v),
                    decoration: const InputDecoration(hintText: 'Buscar gastos...', prefixIcon: Icon(Icons.search_rounded)),
                  ),
                ),
                SizedBox(
                  height: 42,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(label: const Text('Todos'), selected: _cat == null, onSelected: (_) => setState(() => _cat = null)),
                      ),
                      for (final c in ExpenseCategory.values)
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(label: Text(c.label), selected: _cat == c, onSelected: (_) => setState(() => _cat = c)),
                        ),
                    ],
                  ),
                ),
                Expanded(
                  child: list.isEmpty
                      ? EmptyState(
                          icon: Icons.receipt_long_outlined,
                          title: 'Aún no hay gastos',
                          message: 'Agrega el primer gasto del grupo.',
                          actionLabel: 'Agregar gasto',
                          onAction: () => push(context, AddExpenseScreen(group: widget.group)),
                        )
                      : ListView(
                          padding: const EdgeInsets.fromLTRB(16, 10, 16, 90),
                          children: [
                            for (final e in list)
                              MenuTile(
                                icon: e.category.icon,
                                color: e.category.color,
                                title: e.title,
                                subtitle: 'Pagó ${repo.userById(e.paidBy).name.split(' ').first} · ${fmtDate(e.date)}',
                                trailing: Text(money(e.amount), style: const TextStyle(fontWeight: FontWeight.bold)),
                                onTap: () => push(context, ExpenseDetailScreen(group: widget.group, expense: e)),
                              ),
                          ],
                        ),
                ),
              ],
            ),
          );
        },
      );
}
