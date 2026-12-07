import 'package:flutter/material.dart';
import '../data/app_repository.dart';
import '../data/format.dart';
import '../models/models.dart';
import '../widgets/widgets.dart';

class AdminReportsScreen extends StatefulWidget {
  const AdminReportsScreen({super.key});

  @override
  State<AdminReportsScreen> createState() => _AdminReportsScreenState();
}

class _AdminReportsScreenState extends State<AdminReportsScreen> {
  bool _open = true;

  @override
  Widget build(BuildContext context) => RepoBuilder(
        builder: (context, repo) {
          final list = repo.reports
              .where((r) => _open ? r.status == ReportStatus.open : r.status != ReportStatus.open)
              .toList();
          return Scaffold(
            appBar: AppBar(title: const Text('Reportes de usuarios')),
            body: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                  child: Row(
                    children: [
                      ChoiceChip(
                        label: Text('Pendientes (${repo.openReports.length})'),
                        selected: _open,
                        onSelected: (_) => setState(() => _open = true),
                      ),
                      const SizedBox(width: 8),
                      ChoiceChip(
                        label: const Text('Atendidos'),
                        selected: !_open,
                        onSelected: (_) => setState(() => _open = false),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: list.isEmpty
                      ? EmptyState(
                          icon: Icons.flag_outlined,
                          title: _open ? 'Sin reportes pendientes' : 'Aún no hay reportes atendidos',
                        )
                      : ListView(
                          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                          children: [
                            for (final r in list)
                              MenuTile(
                                icon: Icons.flag_rounded,
                                color: r.status == ReportStatus.open ? AppColors.red : AppColors.green,
                                title: '${r.reportedName} · ${r.category}',
                                subtitle: 'Por ${r.reporterName} · ${r.groupName} · ${timeAgo(r.createdAt)}',
                                onTap: () => push(context, AdminReportDetailScreen(report: r)),
                              ),
                          ],
                        ),
                ),
              ],
            ),
          );
        },
      );
}

class AdminReportDetailScreen extends StatefulWidget {
  const AdminReportDetailScreen({super.key, required this.report});
  final UserReport report;

  @override
  State<AdminReportDetailScreen> createState() => _AdminReportDetailScreenState();
}

class _AdminReportDetailScreenState extends State<AdminReportDetailScreen> {
  final _note = TextEditingController();

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Widget _row(String k, String v) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 5),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(width: 92, child: Text(k, style: const TextStyle(color: Colors.grey))),
            Expanded(child: Text(v, style: const TextStyle(fontWeight: FontWeight.w600))),
          ],
        ),
      );

  @override
  Widget build(BuildContext context) {
    final r = widget.report;
    return RepoBuilder(
      builder: (context, repo) {
        final target = repo.users.where((u) => u.id == r.reportedId).toList();
        final blocked = target.isNotEmpty && target.first.blocked;
        final isOpen = r.status == ReportStatus.open;
        return Scaffold(
          appBar: AppBar(title: const Text('Detalle del reporte')),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              AppCard(
                child: Column(
                  children: [
                    _row('Reportado', r.reportedName),
                    _row('Reportó', r.reporterName),
                    _row('Grupo', r.groupName),
                    _row('Tipo', r.category),
                    _row('Fecha', fmtDate(r.createdAt)),
                    _row('Estado', r.status == ReportStatus.open ? 'Pendiente' : (r.status == ReportStatus.resolved ? 'Resuelto' : 'Descartado')),
                  ],
                ),
              ),
              const SectionTitle('Descripción'),
              AppCard(child: Text(r.detail)),
              if (!isOpen && r.resolution.isNotEmpty) ...[
                const SectionTitle('Resolución'),
                AppCard(child: Text(r.resolution)),
              ],
              if (blocked)
                AppCard(
                  color: AppColors.red.withValues(alpha: 0.08),
                  child: const Row(children: [
                    Icon(Icons.block_rounded, color: AppColors.red),
                    SizedBox(width: 10),
                    Expanded(child: Text('Este usuario está bloqueado actualmente.')),
                  ]),
                ),
              if (isOpen) ...[
                const SectionTitle('Resolver'),
                AppTextField(controller: _note, label: 'Nota para el organizador (opcional)', maxLines: 3),
                if (target.isNotEmpty && !target.first.blocked)
                  PrimaryButton(
                    label: 'Bloquear usuario y resolver',
                    icon: Icons.block_rounded,
                    danger: true,
                    onPressed: () async {
                      final ok = await confirmDialog(
                        context,
                        title: '¿Bloquear a ${r.reportedName}?',
                        message: 'No podrá iniciar sesión hasta que lo desbloquees.',
                        confirmLabel: 'Bloquear',
                      );
                      if (!ok || !context.mounted) return;
                      AppRepository.instance.resolveReport(r, dismiss: false, resolution: _note.text, block: true);
                      Navigator.pop(context);
                      showMsg(context, 'Usuario bloqueado y reporte resuelto');
                    },
                  ),
                const SizedBox(height: 10),
                SecondaryButton(
                  label: 'Marcar como resuelto',
                  icon: Icons.check_circle_outline_rounded,
                  onPressed: () {
                    AppRepository.instance.resolveReport(r, dismiss: false, resolution: _note.text);
                    Navigator.pop(context);
                    showMsg(context, 'Reporte resuelto');
                  },
                ),
                const SizedBox(height: 10),
                SecondaryButton(
                  label: 'Descartar reporte',
                  icon: Icons.close_rounded,
                  onPressed: () {
                    AppRepository.instance.resolveReport(r, dismiss: true, resolution: _note.text);
                    Navigator.pop(context);
                    showMsg(context, 'Reporte descartado');
                  },
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}
