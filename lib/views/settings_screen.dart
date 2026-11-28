import 'package:flutter/material.dart';
import '../data/app_repository.dart';
import '../widgets/widgets.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  Widget _switch(String title, IconData icon, bool value, ValueChanged<bool> onChanged) => MenuTile(
        icon: icon,
        title: title,
        trailing: Switch(value: value, onChanged: onChanged),
      );

  @override
  Widget build(BuildContext context) => RepoBuilder(
        builder: (context, repo) => Scaffold(
          appBar: AppBar(title: const Text('Configuración')),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _switch('Notificaciones', Icons.notifications_rounded, repo.notificationsOn, repo.setNotificationsOn),
              _switch('Sonido', Icons.volume_up_rounded, repo.soundOn, repo.setSoundOn),
              _switch('Ubicación', Icons.location_on_rounded, repo.locationOn, repo.setLocationOn),
              _switch('Tema oscuro', Icons.dark_mode_rounded, repo.themeMode == ThemeMode.dark, repo.setDark),
              const MenuTile(
                icon: Icons.language_rounded,
                title: 'Idioma',
                trailing: Text('Español'),
              ),
              MenuTile(
                icon: Icons.cloud_upload_rounded,
                title: 'Respaldo en la nube',
                subtitle: 'Disponible al conectar la base de datos',
                onTap: () => showMsg(context, 'Pendiente: se activará con la base de datos'),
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
