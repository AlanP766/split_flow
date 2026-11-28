enum InviteStatus { pending, accepted, rejected }

class Invitation {
  final String id;
  final String groupId;
  final String groupName;
  final String fromId;
  final String fromName;
  final String toEmail;
  final InviteStatus status;
  final DateTime createdAt;

  Invitation({
    required this.id,
    required this.groupId,
    required this.groupName,
    required this.fromId,
    required this.fromName,
    required this.toEmail,
    required this.status,
    required this.createdAt,
  });
}
