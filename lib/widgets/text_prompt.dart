import 'package:flutter/material.dart';
import 'app_theme.dart';

/// Diálogo con un campo de texto.
/// Devuelve el texto escrito ('' si lo dejó vacío) o null si cancela.
/// El controlador vive dentro del propio diálogo y se libera en su dispose,
/// así que no hay errores al cerrarlo.
Future<String?> askText(
  BuildContext context, {
  required String title,
  String? message,
  String hint = '',
  String confirmLabel = 'Aceptar',
  IconData? icon,
  bool danger = false,
  int maxLines = 2,
}) {
  return showDialog<String>(
    context: context,
    builder: (_) => _TextPromptDialog(
      title: title,
      message: message,
      hint: hint,
      confirmLabel: confirmLabel,
      icon: icon,
      danger: danger,
      maxLines: maxLines,
    ),
  );
}

class _TextPromptDialog extends StatefulWidget {
  const _TextPromptDialog({
    required this.title,
    required this.message,
    required this.hint,
    required this.confirmLabel,
    required this.icon,
    required this.danger,
    required this.maxLines,
  });
  final String title;
  final String? message;
  final String hint;
  final String confirmLabel;
  final IconData? icon;
  final bool danger;
  final int maxLines;

  @override
  State<_TextPromptDialog> createState() => _TextPromptDialogState();
}

class _TextPromptDialogState extends State<_TextPromptDialog> {
  final TextEditingController _ctrl = TextEditingController();

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
        icon: widget.icon == null
            ? null
            : Icon(widget.icon, size: 40, color: widget.danger ? AppColors.red : AppColors.primary),
        title: Text(widget.title, textAlign: widget.icon == null ? TextAlign.start : TextAlign.center),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (widget.message != null) ...[
              Text(widget.message!, textAlign: widget.icon == null ? TextAlign.start : TextAlign.center),
              const SizedBox(height: 12),
            ],
            TextField(
              controller: _ctrl,
              maxLines: widget.maxLines,
              decoration: InputDecoration(hintText: widget.hint),
            ),
          ],
        ),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
          FilledButton(
            style: FilledButton.styleFrom(
              minimumSize: const Size(110, 44),
              backgroundColor: widget.danger ? AppColors.red : AppColors.primary,
            ),
            onPressed: () => Navigator.pop(context, _ctrl.text),
            child: Text(widget.confirmLabel),
          ),
        ],
      );
}
