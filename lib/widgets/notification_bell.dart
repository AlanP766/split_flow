import 'package:flutter/material.dart';
import '../views/notifications_screen.dart';
import 'common.dart';

/// Campana con contador de invitaciones pendientes.
class NotificationBell extends StatelessWidget {
  const NotificationBell({super.key});

  @override
  Widget build(BuildContext context) => RepoBuilder(
        builder: (context, repo) {
          final n = repo.pendingIncoming.length;
          return IconButton(
            onPressed: () => push(context, const NotificationsScreen()),
            icon: Badge(
              isLabelVisible: n > 0,
              label: Text('$n'),
              child: const Icon(Icons.notifications_none_rounded, color: Colors.white),
            ),
          );
        },
      );
}
