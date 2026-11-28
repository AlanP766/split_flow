import 'package:flutter/material.dart';
import '../data/app_repository.dart';
import '../models/models.dart';
import '../widgets/widgets.dart';
import 'home_shell.dart';

class RoleSelectionScreen extends StatefulWidget {
  const RoleSelectionScreen({super.key});

  @override
  State<RoleSelectionScreen> createState() => _RoleSelectionScreenState();
}

class _RoleSelectionScreenState extends State<RoleSelectionScreen> {
  UserRole _role = UserRole.member;

  Widget _card(UserRole r, IconData icon, String desc) {
    final selected = _role == r;
    return AppCard(
      onTap: () => setState(() => _role = r),
      child: Row(
        children: [
          IconBox(icon, size: 48),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(r.label, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                Text(desc, style: TextStyle(color: Theme.of(context).hintColor, fontSize: 13)),
              ],
            ),
          ),
          Icon(selected ? Icons.check_circle_rounded : Icons.circle_outlined,
              color: selected ? AppColors.primary : Colors.grey),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 16),
                const Text('Selecciona tu rol', style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text('¿Cómo quieres usar SplitFlow?', style: TextStyle(color: Theme.of(context).hintColor)),
                const SizedBox(height: 24),
                _card(UserRole.member, Icons.person_rounded, 'Únete a un grupo y registra gastos'),
                _card(UserRole.organizer, Icons.manage_accounts_rounded, 'Crea y administra grupos'),
                const Spacer(),
                PrimaryButton(
                  label: 'Continuar',
                  onPressed: () {
                    AppRepository.instance.setRole(_role);
                    Navigator.of(context).pushAndRemoveUntil(
                      MaterialPageRoute(builder: (_) => const HomeShell()),
                      (r) => false,
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      );
}
