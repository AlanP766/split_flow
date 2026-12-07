enum LeaveStatus { pending, approved, rejected }

class LeaveRequest {
  final String id;
  final String groupId;
  final String groupName;
  final String userId;
  final String userName;
  final String reason;
  final LeaveStatus status;
  final DateTime createdAt;

  LeaveRequest({
    required this.id,
    required this.groupId,
    required this.groupName,
    required this.userId,
    required this.userName,
    required this.reason,
    required this.status,
    required this.createdAt,
  });
}
