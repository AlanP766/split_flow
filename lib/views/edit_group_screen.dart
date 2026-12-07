import 'package:flutter/material.dart';
import '../data/app_repository.dart';
import '../models/models.dart';
import '../widgets/widgets.dart';

class EditGroupScreen extends StatefulWidget {
  const EditGroupScreen({super.key, required this.group});
  final Group group;

  @override
  State<EditGroupScreen> createState() => _EditGroupScreenState();
}

class _EditGroupScreenState extends State<EditGroupScreen> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _name = TextEditingController(text: widget.group.name);
  late final TextEditingController _desc = TextEditingController(text: widget.group.description);
  late int _icon = widget.group.iconIndex;

  @override
  void dispose() {
    _name.dispose();
    _desc.dispose();
    super.dispose();
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    AppRepository.instance.updateGroup(widget.group, _name.text, _desc.text, _icon);
    Navigator.pop(context);
    showMsg(context, 'Grupo actualizado');
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Editar grupo')),
        body: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Form(
              key: _form,
              child: Column(
                children: [
                  AppTextField(controller: _name, label: 'Nombre del grupo', validator: requiredField),
                  AppTextField(controller: _desc, label: 'Descripción (opcional)', maxLines: 2),
                ],
              ),
            ),
            const Text('Ícono', style: TextStyle(fontWeight: FontWeight.w600)),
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
            PrimaryButton(label: 'Guardar cambios', onPressed: _save),
          ],
        ),
      );
}
