import 'package:flutter/material.dart';
import '../data/app_repository.dart';
import '../widgets/widgets.dart';

class RecoverScreen extends StatefulWidget {
  const RecoverScreen({super.key});

  @override
  State<RecoverScreen> createState() => _RecoverScreenState();
}

class _RecoverScreenState extends State<RecoverScreen> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  bool _sent = false;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (!_form.currentState!.validate()) return;
    final err = await AppRepository.instance.sendRecovery(_email.text);
    if (!mounted) return;
    if (err != null) {
      showMsg(context, err);
      return;
    }
    setState(() => _sent = true);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Recuperar cuenta')),
        body: Padding(
          padding: const EdgeInsets.all(24),
          child: _sent
              ? Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.mark_email_read_rounded, size: 80, color: AppColors.green),
                    const SizedBox(height: 16),
                    const Text('¡Enlace enviado!', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Text('Revisa ${_email.text.trim()} para restablecer tu contraseña.', textAlign: TextAlign.center),
                    const SizedBox(height: 28),
                    PrimaryButton(label: 'Volver al inicio de sesión', onPressed: () => Navigator.pop(context)),
                  ],
                )
              : Form(
                  key: _form,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.lock_reset_rounded, size: 64, color: AppColors.primary),
                      const SizedBox(height: 12),
                      const Text('Recuperar contraseña', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 6),
                      Text('Ingresa tu correo para recibir un enlace de recuperación.',
                          style: TextStyle(color: Theme.of(context).hintColor)),
                      const SizedBox(height: 22),
                      AppTextField(
                        controller: _email,
                        label: 'Correo electrónico',
                        icon: Icons.mail_outline_rounded,
                        keyboard: TextInputType.emailAddress,
                        validator: (v) => (v == null || !v.contains('@')) ? 'Correo no válido' : null,
                      ),
                      PrimaryButton(label: 'Enviar enlace', onPressed: _send),
                      Center(
                        child: TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text('Volver al inicio de sesión'),
                        ),
                      ),
                    ],
                  ),
                ),
        ),
      );
}
