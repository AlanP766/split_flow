import 'package:flutter/material.dart';
import '../data/app_repository.dart';
import '../data/format.dart';
import '../models/models.dart';
import '../widgets/widgets.dart';
import 'balance_screen.dart';
import 'debts_screen.dart';
import 'edit_group_screen.dart';
import 'leave_requests_screen.dart';
import 'expenses_screen.dart';
import 'members_screen.dart';
import 'payments_history_screen.dart';
import 'statistics_screen.dart';

class GroupDetailScreen extends StatelessWidget {
  const GroupDetailScreen({super.key, required this.group});
  final Group group;

  @override
  Widget build(BuildContext context) => RepoBuilder(
        builder: (context, repo) {
          final myBalance = repo.balances(group)[repo.me.id] ?? 0;
          final expenses = repo.expensesOf(group.id);
          return Scaffold(
            appBar: AppBar(
              title: Text(group.name),
              actions: [
                if (repo.canManage(group))
                  IconButton(
                    tooltip: 'Editar grupo',
                    icon: const Icon(Icons.edit_outlined),
                    onPressed: () => push(context, EditGroupScreen(group: group)),
                  ),
                if (repo.canManage(group))
                  IconButton(
                    icon: const Icon(Icons.delete_outline_rounded),
                    onPressed: () async {
                      final ok = await confirmDialog(
                        context,
                        title: '¿Eliminar este grupo?',
                        message: 'Se borrarán sus gastos y pagos. Esta acción no se puede deshacer.',
                      );
                      if (ok && context.mounted) {
                        Navigator.pop(context);
                        AppRepository.instance.deleteGroup(group);
                      }
                    },
                  ),
              ],
            ),
            body: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(colors: [AppColors.primary, AppColors.primaryDark]),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 56,
                        height: 56,
                        decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(16)),
                        child: Icon(group.icon, color: Colors.white, size: 30),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(group.name, style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                            Text('${group.memberIds.length} integrantes',
                                style: const TextStyle(color: Colors.white70)),
                            if (group.description.isNotEmpty)
                              Text(group.description, style: const TextStyle(color: Colors.white70, fontSize: 12.5)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: StatTile(
                        icon: myBalance < 0 ? Icons.arrow_upward_rounded : Icons.arrow_downward_rounded,
                        label: myBalance < 0 ? 'Debes' : 'Te deben',
                        value: money(myBalance.abs()),
                        color: myBalance < -0.01 ? AppColors.red : AppColors.green,
                        onTap: () => push(context, BalanceScreen(group: group)),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: StatTile(
                        icon: Icons.payments_rounded,
                        label: 'Total gastado',
                        value: money(repo.totalSpent([group])),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                MenuTile(icon: Icons.receipt_long_rounded, title: 'Gastos del grupo', subtitle: '${expenses.length} registrados', onTap: () => push(context, ExpensesScreen(group: group))),
                MenuTile(icon: Icons.people_alt_rounded, title: 'Integrantes', subtitle: '${group.memberIds.length} personas', onTap: () => push(context, MembersScreen(group: group))),
                MenuTile(icon: Icons.balance_rounded, title: 'Balance del grupo', onTap: () => push(context, BalanceScreen(group: group))),
                MenuTile(icon: Icons.swap_horiz_rounded, title: 'Deudas entre integrantes', subtitle: '${repo.debts(group).length} pendientes', onTap: () => push(context, DebtsScreen(group: group))),
                MenuTile(icon: Icons.history_rounded, title: 'Historial de pagos', onTap: () => push(context, PaymentsHistoryScreen(group: group))),
                MenuTile(icon: Icons.bar_chart_rounded, title: 'Estadísticas', onTap: () => push(context, StatisticsScreen(group: group))),
                if (repo.canManage(group))
                  MenuTile(
                    icon: Icons.exit_to_app_rounded,
                    title: 'Solicitudes de salida',
                    subtitle:
                        '${repo.leaveRequestsFor(group).where((l) => l.status == LeaveStatus.pending).length} pendientes',
                    onTap: () => push(context, LeaveRequestsScreen(group: group)),
                  ),
                if (group.organizerId != repo.me.id && repo.me.role != UserRole.admin)
                  Builder(builder: (_) {
                    final mine = repo.myLeaveRequest(group);
                    final pending = mine != null && mine.status == LeaveStatus.pending;
                    return MenuTile(
                      icon: Icons.logout_rounded,
                      color: AppColors.red,
                      title: pending ? 'Solicitud de salida enviada' : 'Solicitar salir del grupo',
                      subtitle: pending
                          ? 'Esperando respuesta del organizador'
                          : (mine != null && mine.status == LeaveStatus.rejected ? 'Tu última solicitud fue rechazada' : null),
                      onTap: pending ? null : () => askLeaveGroup(context, group),
                    );
                  }),
              ],
            ),
          );
        },
      );
}
