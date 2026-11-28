import 'package:flutter/material.dart';
import '../data/app_repository.dart';
import '../data/format.dart';
import '../models/models.dart';
import '../widgets/widgets.dart';

/// Sirve para agregar y para editar (si recibe [expense]).
class AddExpenseScreen extends StatefulWidget {
  const AddExpenseScreen({super.key, required this.group, this.expense});
  final Group group;
  final Expense? expense;

  @override
  State<AddExpenseScreen> createState() => _AddExpenseScreenState();
}

class _AddExpenseScreenState extends State<AddExpenseScreen> {
  final _form = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _amount = TextEditingController();
  final Map<String, TextEditingController> _vals = {};
  late String _paidBy;
  late Set<String> _selected;
  ExpenseCategory _cat = ExpenseCategory.otros;
  SplitMethod _method = SplitMethod.equal;
  late final List<AppUser> _members;

  bool get _editing => widget.expense != null;

  @override
  void initState() {
    super.initState();
    final repo = AppRepository.instance;
    _members = repo.membersOf(widget.group);
    for (final m in _members) {
      _vals[m.id] = TextEditingController();
    }
    final e = widget.expense;
    if (e != null) {
      _title.text = e.title;
      _amount.text = e.amount.toString();
      _paidBy = _members.any((m) => m.id == e.paidBy) ? e.paidBy : _members.first.id;
      _cat = e.category;
      _method = e.method;
      _selected = e.shares.keys.where((id) => _vals.containsKey(id)).toSet();
      e.shares.forEach((id, v) {
        if (!_vals.containsKey(id)) return;
        if (e.method == SplitMethod.amount) _vals[id]!.text = v.toStringAsFixed(2);
        if (e.method == SplitMethod.percent && e.amount > 0) {
          _vals[id]!.text = (v / e.amount * 100).toStringAsFixed(1);
        }
      });
    } else {
      _paidBy = _members.any((m) => m.id == repo.me.id) ? repo.me.id : _members.first.id;
      _selected = _members.map((m) => m.id).toSet();
    }
  }

  @override
  void dispose() {
    _title.dispose();
    _amount.dispose();
    for (final c in _vals.values) {
      c.dispose();
    }
    super.dispose();
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    final amount = parseNum(_amount.text);
    if (amount <= 0) {
      showMsg(context, 'La cantidad debe ser mayor a 0');
      return;
    }
    if (_selected.isEmpty) {
      showMsg(context, 'Selecciona al menos un participante');
      return;
    }
    final shares = <String, double>{};
    if (_method == SplitMethod.equal) {
      final each = amount / _selected.length;
      for (final id in _selected) {
        shares[id] = each;
      }
    } else {
      double sum = 0;
      for (final id in _selected) {
        final v = parseNum(_vals[id]!.text);
        sum += v;
        shares[id] = v;
      }
      if (_method == SplitMethod.amount) {
        if ((sum - amount).abs() > 0.01) {
          showMsg(context, 'Las cantidades suman ${money(sum)} y deben sumar ${money(amount)}');
          return;
        }
      } else {
        if ((sum - 100).abs() > 0.1) {
          showMsg(context, 'Los porcentajes suman ${sum.toStringAsFixed(1)}% y deben sumar 100%');
          return;
        }
        shares.updateAll((id, p) => amount * p / 100);
      }
    }
    final repo = AppRepository.instance;
    if (_editing) {
      repo.updateExpense(widget.expense!,
          title: _title.text, amount: amount, paidBy: _paidBy, method: _method, category: _cat, shares: shares);
    } else {
      repo.addExpense(
          group: widget.group,
          title: _title.text,
          amount: amount,
          paidBy: _paidBy,
          method: _method,
          category: _cat,
          shares: shares);
    }
    Navigator.pop(context);
    showMsg(context, _editing ? 'Gasto actualizado' : '¡Listo! Tu gasto se ha registrado correctamente');
  }

  @override
  Widget build(BuildContext context) {
    final amount = parseNum(_amount.text);
    return Scaffold(
      appBar: AppBar(title: Text(_editing ? 'Editar gasto' : 'Agregar gasto')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Form(
            key: _form,
            child: Column(
              children: [
                AppTextField(controller: _title, label: 'Nombre del gasto', hint: 'Ej. Comida', validator: requiredField),
                AppTextField(
                  controller: _amount,
                  label: 'Cantidad',
                  icon: Icons.attach_money_rounded,
                  keyboard: const TextInputType.numberWithOptions(decimal: true),
                  onChanged: (_) => setState(() {}),
                  validator: (v) => parseNum(v ?? '') <= 0 ? 'Ingresa una cantidad válida' : null,
                ),
              ],
            ),
          ),
          DropdownButtonFormField<ExpenseCategory>(
            initialValue: _cat,
            decoration: const InputDecoration(labelText: 'Categoría'),
            items: [for (final c in ExpenseCategory.values) DropdownMenuItem(value: c, child: Text(c.label))],
            onChanged: (v) => setState(() => _cat = v ?? _cat),
          ),
          const SizedBox(height: 14),
          DropdownButtonFormField<String>(
            initialValue: _paidBy,
            decoration: const InputDecoration(labelText: '¿Quién pagó?'),
            items: [for (final m in _members) DropdownMenuItem(value: m.id, child: Text(m.name))],
            onChanged: (v) => setState(() => _paidBy = v ?? _paidBy),
          ),
          const SizedBox(height: 14),
          DropdownButtonFormField<SplitMethod>(
            initialValue: _method,
            decoration: const InputDecoration(labelText: 'Método de división'),
            items: [for (final m in SplitMethod.values) DropdownMenuItem(value: m, child: Text(m.label))],
            onChanged: (v) => setState(() => _method = v ?? _method),
          ),
          const SectionTitle('Participantes'),
          for (final m in _members)
            AppCard(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              child: Row(
                children: [
                  Checkbox(
                    value: _selected.contains(m.id),
                    onChanged: (v) => setState(() => v == true ? _selected.add(m.id) : _selected.remove(m.id)),
                  ),
                  Expanded(child: Text(m.name)),
                  if (_selected.contains(m.id))
                    if (_method == SplitMethod.equal)
                      Text(money(_selected.isEmpty ? 0 : amount / _selected.length),
                          style: const TextStyle(fontWeight: FontWeight.w600))
                    else
                      SizedBox(
                        width: 100,
                        child: TextField(
                          controller: _vals[m.id],
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          decoration: InputDecoration(
                            isDense: true,
                            suffixText: _method == SplitMethod.percent ? '%' : null,
                            prefixText: _method == SplitMethod.amount ? '\$' : null,
                          ),
                        ),
                      ),
                ],
              ),
            ),
          const SizedBox(height: 16),
          PrimaryButton(label: _editing ? 'Guardar cambios' : 'Registrar gasto', onPressed: _save),
        ],
      ),
    );
  }
}
