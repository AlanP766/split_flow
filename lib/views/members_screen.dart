import 'package:flutter/material.dart';
import '../data/app_repository.dart';
import '../models/models.dart';
import '../widgets/widgets.dart';
import 'add_member_screen.dart';
import 'member_detail_screen.dart';

class MembersScreen extends StatelessWidget {
  const MembersScreen({super.key, required this.group});
  final Group group;

  @override
  Widget build(BuildContext context) => RepoBuilder(
        builder: (context, repo) {
          final members = repo.membersOf(group);
          final invites = repo.outgoing
              .where((i) => i.groupId == group.id && i.status != InviteStatus.accepted)
              .toList();
          return Scaffold(
            appBar: AppBar(title: Text('Integrantes (${members.length})')),
            body: Column(
              children: [
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      for (final u in members)
                        AppCard(
                          onTap: () => push(context, MemberDetailScreen(group: group, user: u)),
                          child: Row(
                            children: [
                              Avatar(u.name),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(u.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                                    Text(repo.roleInGroup(group, u.id),
                                        style: TextStyle(fontSize: 12.5, color: Theme.of(context).hintColor)),
                                  ],
                                ),
                              ),
                              const Icon(Icons.chevron_right_rounded),
                            ],
                          ),
                        ),
                      if (invites.isNotEmpty && repo.canManage(group)) ...[
                        const SectionTitle('Invitaciones enviadas'),
                        for (final i in invites)
                          AppCard(
                            child: Row(
                              children: [
                                const IconBox(Icons.mail_outline_rounded, size: 40),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(i.toEmail, style: const TextStyle(fontWeight: FontWeight.w600)),
                                      Text(
                                        i.status == InviteStatus.pending ? 'Pendiente' : 'Rechazada',
                                        style: TextStyle(
                                          fontSize: 12.5,
                                          color: i.status == InviteStatus.pending ? Colors.orange : AppColors.red,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                IconButton(
                                  tooltip: 'Quitar',
                                  icon: const Icon(Icons.close_rounded),
                                  onPressed: () => AppRepository.instance.cancelInvitation(i),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ],
                  ),
                ),
                if (repo.canManage(group))
                  SafeArea(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                      child: PrimaryButton(
                        label: 'Invitar integrante',
                        icon: Icons.person_add_alt_1_rounded,
                        onPressed: () => push(context, AddMemberScreen(group: group)),
                      ),
                    ),
                  ),
              ],
            ),
          );
        },
      );
}
