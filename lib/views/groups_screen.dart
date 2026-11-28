import 'package:flutter/material.dart';
import '../widgets/widgets.dart';
import 'create_group_screen.dart';

class GroupsScreen extends StatefulWidget {
  const GroupsScreen({super.key, this.standalone = false});
  final bool standalone;

  @override
  State<GroupsScreen> createState() => _GroupsScreenState();
}

class _GroupsScreenState extends State<GroupsScreen> {
  String _q = '';

  @override
  Widget build(BuildContext context) => RepoBuilder(
        builder: (context, repo) {
          final all = repo.groupsOf(repo.me);
          final groups = all.where((g) => g.name.toLowerCase().contains(_q.toLowerCase())).toList();
          return Scaffold(
            appBar: AppBar(
              title: const Text('Mis grupos'),
              automaticallyImplyLeading: widget.standalone,
            ),
            floatingActionButton: repo.canCreateGroups()
                ? FloatingActionButton(
                    onPressed: () => push(context, const CreateGroupScreen()),
                    child: const Icon(Icons.add_rounded),
                  )
                : null,
            body: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                  child: TextField(
                    onChanged: (v) => setState(() => _q = v),
                    decoration: const InputDecoration(hintText: 'Buscar grupos...', prefixIcon: Icon(Icons.search_rounded)),
                  ),
                ),
                Expanded(
                  child: groups.isEmpty
                      ? EmptyState(
                          icon: Icons.groups_outlined,
                          title: all.isEmpty ? 'Aún no hay grupos' : 'Sin resultados',
                          message: all.isEmpty
                              ? (repo.canCreateGroups()
                                  ? 'Crea tu primer grupo para empezar a dividir gastos.'
                                  : 'Pide a un organizador que te invite con tu correo.')
                              : null,
                          actionLabel: all.isEmpty && repo.canCreateGroups() ? 'Crear grupo' : null,
                          onAction: () => push(context, const CreateGroupScreen()),
                        )
                      : ListView(
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 90),
                          children: [for (final g in groups) GroupTile(g)],
                        ),
                ),
              ],
            ),
          );
        },
      );
}
