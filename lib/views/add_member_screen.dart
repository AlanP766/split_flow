import 'package:flutter/material.dart';
import '../data/app_repository.dart';
import '../models/models.dart';
import '../widgets/widgets.dart';

class AddMemberScreen extends StatefulWidget {
  const AddMemberScreen({super.key, required this.group});
  final Group group;

  @override
  State<AddMemberScreen> createState() => _AddMemberScreenState();
}

class _AddMemberScreenState extends State<AddMemberScreen> {
  final _ctrl = TextEditingController();

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _invite() {
    final r = AppRepository.instance.invite(widget.group, _ctrl.text);
    if (!r.ok) {
      showMsg(context, r.message);
      return;
    }
    Navigator.pop(context);
    showMsg(context, r.message);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Invitar integrante')),
        body: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            const Center(child: IconBox(Icons.person_add_alt_1_rounded, size: 84)),
            const SizedBox(height: 10),
            Center(child: Text(widget.group.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18))),
            const SizedBox(height: 22),
            AppTextField(
              controller: _ctrl,
              label: 'Correo o nombre',
              icon: Icons.alternate_email_rounded,
              keyboard: TextInputType.emailAddress,
            ),
            Text(
              'Con un correo, la persona recibirá una invitación en la app y podrá aceptarla o rechazarla. '
              'Si escribes solo un nombre, se agrega como invitado sin cuenta.',
              style: TextStyle(color: Theme.of(context).hintColor, fontSize: 12.5),
            ),
            const SizedBox(height: 20),
            PrimaryButton(label: 'Enviar invitación', onPressed: _invite),
            const SizedBox(height: 10),
            SecondaryButton(label: 'Cancelar', onPressed: () => Navigator.pop(context)),
          ],
        ),
      );
}
