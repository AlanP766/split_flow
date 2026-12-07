import 'package:flutter/material.dart';
import '../models/models.dart';
import '../widgets/widgets.dart';
import 'admin_home.dart';
import 'blocked_screen.dart';
import 'groups_screen.dart';
import 'member_home.dart';
import 'organizer_home.dart';
import 'profile_screen.dart';
import 'statistics_screen.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) => RepoBuilder(
        builder: (context, repo) {
          if (repo.me.blocked) return const BlockedScreen();
          final role = repo.me.role;
          final home = role == UserRole.admin
              ? const AdminHome()
              : role == UserRole.organizer
                  ? const OrganizerHome()
                  : const MemberHome();
          return Scaffold(
            body: IndexedStack(
              index: _index,
              children: [home, const GroupsScreen(), const StatisticsScreen(), const ProfileScreen()],
            ),
            bottomNavigationBar: NavigationBar(
              selectedIndex: _index,
              onDestinationSelected: (i) => setState(() => _index = i),
              destinations: const [
                NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home_rounded), label: 'Inicio'),
                NavigationDestination(icon: Icon(Icons.groups_outlined), selectedIcon: Icon(Icons.groups_rounded), label: 'Grupos'),
                NavigationDestination(icon: Icon(Icons.bar_chart_outlined), selectedIcon: Icon(Icons.bar_chart_rounded), label: 'Estadísticas'),
                NavigationDestination(icon: Icon(Icons.person_outline_rounded), selectedIcon: Icon(Icons.person_rounded), label: 'Perfil'),
              ],
            ),
          );
        },
      );
}
