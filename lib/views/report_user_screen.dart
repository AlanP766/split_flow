import 'package:flutter/material.dart';
import '../data/app_repository.dart';
import '../models/models.dart';
import '../widgets/widgets.dart';

/// El organizador reporta a un integrante; el reporte le llega al administrador de la app.
class ReportUserScreen extends StatefulWidget {
  const ReportUserScreen({super.key, required this.group, required this.user});
  final Group group;
  final AppUser user;

  @override
  State<ReportUserScreen> createState() => _ReportUserScreenState();
}

class _ReportUserScreenState extends State<ReportUserScreen> {
  static const _categories = [
    'Comportamiento inapropiado',
    'Gastos falsos o fraude',
    'No paga sus deudas',
    'Error en la cuenta',
    'Otro',
  ];
  final _detail = TextEditingController();
  String _cat = _categories.first;

  @override
  void dispose() {
    _detail.dispose();
    super.dispose();
  }

  void _send() {
    final err = AppRepository.instance.reportUser(widget.group, widget.user, _cat, _detail.text);
    if (err != null) {
      showMsg(context, err);
      return;
    }
    Navigator.pop(context);
    showMsg(context, 'Reporte enviado al administrador');
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Reportar usuario')),
        body: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            AppCard(
              child: Row(
                children: [
                  Avatar(widget.user.name),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(widget.user.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                        Text('Grupo: ${widget.group.name}',
                            style: TextStyle(fontSize: 12.5, color: Theme.of(context).hintColor)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              initialValue: _cat,
              decoration: const InputDecoration(labelText: 'Tipo de reporte'),
              items: [for (final c in _categories) DropdownMenuItem(value: c, child: Text(c))],
              onChanged: (v) => setState(() => _cat = v ?? _cat),
            ),
            const SizedBox(height: 14),
            AppTextField(controller: _detail, label: 'Describe lo ocurrido', maxLines: 5),
            Text('El reporte lo revisa el administrador de la app, que puede sancionar o resolver el caso.',
                style: TextStyle(fontSize: 12.5, color: Theme.of(context).hintColor)),
            const SizedBox(height: 20),
            PrimaryButton(label: 'Enviar reporte', icon: Icons.flag_rounded, onPressed: _send),
          ],
        ),
      );
}
