import 'package:flutter/material.dart';
import '../widgets/widgets.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) => RepoBuilder(
        builder: (context, repo) => Scaffold(
          appBar: AppBar(title: const Text('Configuración')),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              MenuTile(
                icon: Icons.notifications_rounded,
                title: 'Notificaciones',
                subtitle: 'Avisos en tu celular y actividad en la app',
                trailing: Switch(
                  value: repo.notificationsOn,
                  onChanged: (v) async {
                    final err = await repo.setNotificationsOn(v);
                    if (err != null && context.mounted) showMsg(context, err);
                  },
                ),
              ),
              MenuTile(
                icon: Icons.dark_mode_rounded,
                title: 'Tema oscuro',
                trailing: Switch(
                  value: repo.themeMode == ThemeMode.dark,
                  onChanged: repo.setDark,
                ),
              ),
              const MenuTile(
                icon: Icons.language_rounded,
                title: 'Idioma',
                trailing: Text('Español'),
              ),
              MenuTile(
                icon: Icons.info_outline_rounded,
                title: 'Acerca de',
                onTap: () => showAboutDialog(
                  context: context,
                  applicationName: 'SplitFlow',
                  applicationVersion: '0.1.0',
                  applicationIcon: const Icon(Icons.groups_rounded, color: AppColors.primary, size: 40),
                  children: const [Text('Divide. Organiza. Disfruta.')],
                ),
              ),
            ],
          ),
        ),
      );
}
