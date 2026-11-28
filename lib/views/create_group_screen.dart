import 'package:flutter/material.dart';
import '../data/app_repository.dart';
import '../models/models.dart';
import '../widgets/widgets.dart';

class CreateGroupScreen extends StatefulWidget {
  const CreateGroupScreen({super.key});

  @override
  State<CreateGroupScreen> createState() => _CreateGroupScreenState();
}

class _CreateGroupScreenState extends State<CreateGroupScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _desc = TextEditingController();
  int _icon = 0;

  @override
  void dispose() {
    _name.dispose();
    _desc.dispose();
    super.dispose();
  }

  void _create() {
    if (!_form.currentState!.validate()) return;
    final g = AppRepository.instance.createGroup(_name.text, _desc.text, _icon);
    Navigator.pop(context);
    showMsg(context, 'Grupo "${g.name}" creado');
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Crear grupo')),
        body: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Form(
              key: _form,
              child: Column(
                children: [
                  AppTextField(controller: _name, label: 'Nombre del grupo', hint: 'Ej. Viaje a la playa', validator: requiredField),
                  AppTextField(controller: _desc, label: 'Descripción (opcional)', maxLines: 2),
                ],
              ),
            ),
            const Text('Selecciona un ícono', style: TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 10),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                for (int i = 0; i < Group.icons.length; i++)
                  GestureDetector(
                    onTap: () => setState(() => _icon = i),
                    child: Container(
                      width: 54,
                      height: 54,
                      decoration: BoxDecoration(
                        color: _icon == i ? AppColors.primary : AppColors.soft,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(Group.icons[i], color: _icon == i ? Colors.white : AppColors.primary),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 28),
            PrimaryButton(label: 'Crear grupo', onPressed: _create),
            const SizedBox(height: 10),
            Center(child: TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar'))),
          ],
        ),
      );
}
