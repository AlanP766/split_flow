import 'package:flutter/material.dart';
import 'package:split_flow/models/user.dart';
import '../data/app_repository.dart';
import '../widgets/widgets.dart';
import 'notifications_screen.dart';
import 'settings_screen.dart';
import 'welcome_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) => RepoBuilder(
        builder: (context, repo) {
          final me = repo.me;
          return Scaffold(
            appBar: AppBar(title: const Text('Mi perfil'), automaticallyImplyLeading: false),
            body: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Center(child: Avatar(me.name, radius: 46)),
                const SizedBox(height: 12),
                Center(child: Text(me.name, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold))),
                Center(child: Text(me.email, style: TextStyle(color: Theme.of(context).hintColor))),
                const SizedBox(height: 8),
                Center(child: Chip(label: Text(me.role.label), avatar: const Icon(Icons.verified_user_rounded, size: 16))),
                const SizedBox(height: 16),
                MenuTile(icon: Icons.edit_rounded, title: 'Editar perfil', onTap: () => push(context, const EditProfileScreen())),
                MenuTile(icon: Icons.notifications_rounded, title: 'Notificaciones', onTap: () => push(context, const NotificationsScreen())),
                MenuTile(icon: Icons.settings_rounded, title: 'Configuración', onTap: () => push(context, const SettingsScreen())),
                MenuTile(
                  icon: Icons.logout_rounded,
                  title: 'Cerrar sesión',
                  color: AppColors.red,
                  onTap: () async {
                    final ok = await confirmDialog(
                      context,
                      title: '¿Cerrar sesión?',
                      message: 'Se cerrará tu sesión actual.',
                      confirmLabel: 'Cerrar sesión',
                      danger: false,
                    );
                    if (!ok || !context.mounted) return;
                    Navigator.of(context).pushAndRemoveUntil(
                      MaterialPageRoute(builder: (_) => const WelcomeScreen()),
                      (r) => false,
                    );
                    AppRepository.instance.logout();
                  },
                ),
              ],
            ),
          );
        },
      );
}

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _name = TextEditingController(text: AppRepository.instance.me.name);
  late final TextEditingController _email = TextEditingController(text: AppRepository.instance.me.email);

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Editar perfil')),
        body: Form(
          key: _form,
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              Center(child: Avatar(_name.text.isEmpty ? '?' : _name.text, radius: 44)),
              const SizedBox(height: 20),
              AppTextField(controller: _name, label: 'Nombre', validator: requiredField, onChanged: (_) => setState(() {})),
              AppTextField(
                controller: _email,
                label: 'Correo',
                keyboard: TextInputType.emailAddress,
                validator: (v) => (v == null || !v.contains('@')) ? 'Correo no válido' : null,
              ),
              const SizedBox(height: 8),
              PrimaryButton(
                label: 'Guardar cambios',
                onPressed: () {
                  if (!_form.currentState!.validate()) return;
                  AppRepository.instance.updateProfile(_name.text, _email.text);
                  Navigator.pop(context);
                  showMsg(context, 'Perfil actualizado');
                },
              ),
            ],
          ),
        ),
      );
}
