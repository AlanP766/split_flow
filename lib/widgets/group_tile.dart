import 'package:flutter/material.dart';
import '../models/models.dart';
import '../views/group_detail_screen.dart';
import 'app_theme.dart';
import 'common.dart';

class GroupTile extends StatelessWidget {
  const GroupTile(this.group, {super.key});
  final Group group;

  @override
  Widget build(BuildContext context) => AppCard(
        onTap: () => push(context, GroupDetailScreen(group: group)),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            IconBox(group.icon, color: AppColors.primary, size: 46),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(group.name, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15.5)),
                  Text('${group.memberIds.length} integrantes',
                      style: TextStyle(fontSize: 12.5, color: Theme.of(context).hintColor)),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded),
          ],
        ),
      );
}
