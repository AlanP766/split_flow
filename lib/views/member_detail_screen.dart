import 'package:flutter/material.dart';
import '../data/app_repository.dart';
import '../data/format.dart';
import '../models/models.dart';
import '../widgets/widgets.dart';
import 'report_user_screen.dart';

class MemberDetailScreen extends StatelessWidget {
  const MemberDetailScreen({super.key, required this.group, required this.user});
  final Group group;
  final AppUser user;

  @override
  Widget build(BuildContext context) => RepoBuilder(
        builder: (context, repo) {
          final bal = repo.balances(group)[user.id] ?? 0;
          return Scaffold(
            appBar: AppBar(title: const Text('Detalle del integrante')),
            body: ListView(
              padding: const EdgeInsets.all(24),
              children: [
                Center(child: Avatar(user.name, radius: 44)),
                const SizedBox(height: 12),
                Center(child: Text(user.name, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold))),
                Center(child: Text('${repo.roleInGroup(group, user.id)} · desde ${fmtDate(user.createdAt)}',
                    style: TextStyle(color: Theme.of(context).hintColor))),
                if (user.email.isNotEmpty)
                  Center(child: Text(user.email, style: TextStyle(color: Theme.of(context).hintColor))),
                const SizedBox(height: 22),
                Row(
                  children: [
                    Expanded(child: StatTile(icon: Icons.savings_rounded, label: 'Aportaciones', value: money(repo.paidByUser(group, user.id)))),
                    const SizedBox(width: 12),
                    Expanded(
                      child: StatTile(
                        icon: Icons.balance_rounded,
                        label: 'Balance',
                        value: signedMoney(bal),
                        color: bal < -0.01 ? AppColors.red : AppColors.green,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                if (repo.canManage(group)) ...[
                  PrimaryButton(
                    label: 'Editar integrante',
                    icon: Icons.edit_rounded,
                    onPressed: () => push(context, EditMemberScreen(group: group, user: user)),
                  ),
                  const SizedBox(height: 10),
                  if (user.id != repo.me.id && !user.guest) ...[
                    SecondaryButton(
                      label: 'Reportar usuario',
                      icon: Icons.flag_outlined,
                      onPressed: () => push(context, ReportUserScreen(group: group, user: user)),
                    ),
                    const SizedBox(height: 10),
                  ],
                  if (group.organizerId != user.id)
                    SecondaryButton(
                      label: 'Eliminar del grupo',
                      icon: Icons.person_remove_rounded,
                      onPressed: () async {
                        final ok = await confirmDialog(
                          context,
                          title: '¿Eliminar a ${user.name.split(' ').first} del grupo?',
                          message: 'Esta acción no se puede deshacer.',
                        );
                        if (!ok || !context.mounted) return;
                        final err = AppRepository.instance.removeMember(group, user.id);
                        if (err != null) {
                          showMsg(context, err);
                        } else {
                          Navigator.pop(context);
                        }
                      },
                    ),
                ],
              ],
            ),
          );
        },
      );
}

class EditMemberScreen extends StatefulWidget {
  const EditMemberScreen({super.key, required this.group, required this.user});
  final Group group;
  final AppUser user;

  @override
  State<EditMemberScreen> createState() => _EditMemberScreenState();
}

class _EditMemberScreenState extends State<EditMemberScreen> {
  late final TextEditingController _name = TextEditingController(text: widget.user.name);
  late bool _organizer = widget.group.organizerId == widget.user.id;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Editar integrante')),
        body: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            AppTextField(controller: _name, label: 'Nombre'),
            DropdownButtonFormField<bool>(
              initialValue: _organizer,
              decoration: const InputDecoration(labelText: 'Rol en el grupo'),
              items: const [
                DropdownMenuItem(value: false, child: Text('Miembro')),
                DropdownMenuItem(value: true, child: Text('Organizador')),
              ],
              onChanged: widget.group.organizerId == widget.user.id
                  ? null
                  : (v) => setState(() => _organizer = v ?? false),
            ),
            const SizedBox(height: 24),
            PrimaryButton(
              label: 'Guardar',
              onPressed: () {
                if (_name.text.trim().isEmpty) {
                  showMsg(context, 'El nombre no puede estar vacío');
                  return;
                }
                AppRepository.instance.updateMember(widget.group, widget.user, _name.text, _organizer);
                Navigator.pop(context);
              },
            ),
          ],
        ),
      );
}
