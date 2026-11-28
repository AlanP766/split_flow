import 'package:flutter/material.dart';
import '../data/app_repository.dart';
import '../widgets/widgets.dart';
import 'login_screen.dart';
import 'role_selection_screen.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _pass = TextEditingController();
  final _pass2 = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _pass.dispose();
    _pass2.dispose();
    super.dispose();
  }

  bool _loading = false;

  Future<void> _register() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _loading = true);
    final err = await AppRepository.instance.register(_name.text, _email.text, _pass.text);
    if (!mounted) return;
    setState(() => _loading = false);
    if (err != null) {
      showMsg(context, err);
      return;
    }
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const RoleSelectionScreen()),
      (r) => false,
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Crear cuenta')),
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              const Center(child: Icon(Icons.groups_rounded, size: 64, color: AppColors.primary)),
              const SizedBox(height: 8),
              const Center(child: Text('Únete a SplitFlow', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold))),
              const SizedBox(height: 24),
              Form(
                key: _form,
                child: Column(
                  children: [
                    AppTextField(controller: _name, label: 'Nombre completo', icon: Icons.person_outline_rounded, validator: requiredField),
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
                      validator: (v) => (v == null || v.length < 6) ? 'Mínimo 6 caracteres' : null,
                    ),
                    AppTextField(
                      controller: _pass2,
                      label: 'Confirmar contraseña',
                      icon: Icons.lock_outline_rounded,
                      obscure: true,
                      validator: (v) => v != _pass.text ? 'Las contraseñas no coinciden' : null,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 4),
              PrimaryButton(label: _loading ? 'Creando cuenta...' : 'Registrarse', onPressed: _loading ? null : _register),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('¿Ya tienes cuenta?'),
                  TextButton(
                    onPressed: () => Navigator.of(context).pushReplacement(
                      MaterialPageRoute(builder: (_) => const LoginScreen()),
                    ),
                    child: const Text('Inicia sesión'),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
}
