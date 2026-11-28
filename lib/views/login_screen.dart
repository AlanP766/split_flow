import 'package:flutter/material.dart';
import '../data/app_repository.dart';
import '../widgets/widgets.dart';
import 'home_shell.dart';
import 'recover_screen.dart';
import 'register_screen.dart';
import 'role_selection_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _pass = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    _pass.dispose();
    super.dispose();
  }

  bool _loading = false;

  Future<void> _login() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _loading = true);
    final err = await AppRepository.instance.login(_email.text, _pass.text);
    if (!mounted) return;
    setState(() => _loading = false);
    if (err != null) {
      showMsg(context, err);
      return;
    }
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const HomeShell()),
      (r) => false,
    );
  }

  Future<void> _google() async {
    setState(() => _loading = true);
    final r = await AppRepository.instance.loginWithGoogle();
    if (!mounted) return;
    setState(() => _loading = false);
    if (r.error != null) {
      showMsg(context, r.error!);
      return;
    }
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => r.isNew ? const RoleSelectionScreen() : const HomeShell()),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Iniciar sesión')),
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              const Center(child: Icon(Icons.groups_rounded, size: 64, color: AppColors.primary)),
              const SizedBox(height: 8),
              const Center(child: Text('Bienvenido de nuevo', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold))),
              const SizedBox(height: 24),
              Form(
                key: _form,
                child: Column(
                  children: [
                    AppTextField(
                      controller: _email,
                      label: 'Correo electrónico',
                      icon: Icons.mail_outline_rounded,
                      keyboard: TextInputType.emailAddress,
                      validator: (v) => (v == null || !v.contains('@')) ? 'Correo no válido' : null,
                    ),
                    AppTextField(
                      controller: _pass,
                      label: 'Contraseña',
                      icon: Icons.lock_outline_rounded,
                      obscure: true,
                      validator: requiredField,
                    ),
                  ],
                ),
              ),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () => push(context, const RecoverScreen()),
                  child: const Text('¿Olvidaste tu contraseña?'),
                ),
              ),
              PrimaryButton(label: _loading ? 'Entrando...' : 'Iniciar sesión', onPressed: _loading ? null : _login),
              const SizedBox(height: 18),
              const Row(children: [
                Expanded(child: Divider()),
                Padding(padding: EdgeInsets.symmetric(horizontal: 10), child: Text('o continúa con')),
                Expanded(child: Divider()),
              ]),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: OutlinedButton.icon(
                  onPressed: _loading ? null : _google,
                  icon: const Icon(Icons.g_mobiledata_rounded, size: 32),
                  label: const Text('Continuar con Google'),
                ),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('¿No tienes cuenta?'),
                  TextButton(
                    onPressed: () => Navigator.of(context).pushReplacement(
                      MaterialPageRoute(builder: (_) => const RegisterScreen()),
                    ),
                    child: const Text('Regístrate'),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
}
