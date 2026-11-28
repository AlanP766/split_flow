import 'package:flutter/material.dart';
import '../data/app_repository.dart';
import '../data/format.dart';
import '../models/models.dart';
import '../widgets/widgets.dart';

class RegisterPaymentScreen extends StatefulWidget {
  const RegisterPaymentScreen({super.key, required this.group, required this.debt});
  final Group group;
  final Debt debt;

  @override
  State<RegisterPaymentScreen> createState() => _RegisterPaymentScreenState();
}

class _RegisterPaymentScreenState extends State<RegisterPaymentScreen> {
  late final TextEditingController _amount =
      TextEditingController(text: widget.debt.amount.toStringAsFixed(2));
  bool _done = false;
  double _paid = 0;

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  void _register() {
    final v = parseNum(_amount.text);
    if (v <= 0) {
      showMsg(context, 'Ingresa una cantidad válida');
      return;
    }
    if (v > widget.debt.amount + 0.01) {
      showMsg(context, 'No puede ser mayor a la deuda (${money(widget.debt.amount)})');
      return;
    }
    AppRepository.instance.registerPayment(widget.group, widget.debt.fromId, widget.debt.toId, v);
    setState(() {
      _done = true;
      _paid = v;
    });
  }

  @override
  Widget build(BuildContext context) {
    final repo = AppRepository.instance;
    final from = repo.userById(widget.debt.fromId).name.split(' ').first;
    final to = repo.userById(widget.debt.toId).name.split(' ').first;
    return Scaffold(
      appBar: AppBar(title: const Text('Registrar pago')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: _done
            ? Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.check_circle_rounded, size: 96, color: AppColors.green),
                  const SizedBox(height: 16),
                  const Text('Pago registrado', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 6),
                  Text('$from pagó ${money(_paid)} a $to'),
                  const SizedBox(height: 28),
                  PrimaryButton(label: 'Aceptar', onPressed: () => Navigator.pop(context)),
                ],
              )
            : ListView(
                children: [
                  const SizedBox(height: 10),
                  Center(child: Avatar(repo.userById(widget.debt.fromId).name, radius: 36)),
                  const SizedBox(height: 12),
                  Center(child: Text('$from paga a $to', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold))),
                  Center(child: Text('Deuda actual: ${money(widget.debt.amount)}', style: TextStyle(color: Theme.of(context).hintColor))),
                  const SizedBox(height: 24),
                  AppTextField(
                    controller: _amount,
                    label: 'Cantidad a pagar',
                    icon: Icons.attach_money_rounded,
                    keyboard: const TextInputType.numberWithOptions(decimal: true),
                  ),
                  PrimaryButton(label: 'Registrar pago', onPressed: _register),
                ],
              ),
      ),
    );
  }
}
