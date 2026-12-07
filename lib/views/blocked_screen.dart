import 'package:flutter/material.dart';
import '../data/app_repository.dart';
import '../widgets/widgets.dart';
import 'welcome_screen.dart';

/// Se muestra si el administrador bloquea la cuenta con la sesión abierta.
class BlockedScreen extends StatelessWidget {
  const BlockedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final me = AppRepository.instance.me;
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.block_rounded, size: 88, color: AppColors.red),
              const SizedBox(height: 18),
              const Text('Cuenta bloqueada', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              Text(
                me.blockReason.isEmpty
                    ? 'El administrador bloqueó tu cuenta. Contáctalo para más información.'
                    : 'Motivo: ${me.blockReason}',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 28),
              PrimaryButton(
                label: 'Cerrar sesión',
                onPressed: () {
                  Navigator.of(context).pushAndRemoveUntil(
                    MaterialPageRoute(builder: (_) => const WelcomeScreen()),
                    (_) => false,
                  );
                  AppRepository.instance.logout();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
