import 'package:flutter/material.dart';
import '../widgets/widgets.dart';
import 'login_screen.dart';
import 'register_screen.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                const Spacer(),
                Container(
                  width: 150,
                  height: 150,
                  decoration: const BoxDecoration(color: AppColors.soft, shape: BoxShape.circle),
                  child: const Icon(Icons.diversity_3_rounded, size: 84, color: AppColors.primary),
                ),
                const SizedBox(height: 28),
                const Text('SplitFlow',
                    style: TextStyle(fontSize: 34, fontWeight: FontWeight.bold, color: AppColors.primary)),
                const SizedBox(height: 10),
                const Text(
                  'Administra tus gastos en grupo fácilmente',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 19, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8),
                Text(
                  'Crea grupos, registra gastos y mantén todo en orden.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Theme.of(context).hintColor),
                ),
                const Spacer(),
                PrimaryButton(label: 'Comenzar', onPressed: () => push(context, const RegisterScreen())),
                const SizedBox(height: 12),
                SecondaryButton(label: 'Iniciar sesión', onPressed: () => push(context, const LoginScreen())),
              ],
            ),
          ),
        ),
      );
}
