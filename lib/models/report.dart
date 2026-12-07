enum ReportStatus { open, resolved, dismissed }

class UserReport {
  final String id;
  final String groupId;
  final String groupName;
  final String reportedId;
  final String reportedName;
  final String reporterId;
  final String reporterName;
  final String category;
  final String detail;
  final ReportStatus status;
  final String resolution;
  final DateTime createdAt;

  UserReport({
    required this.id,
    required this.groupId,
    required this.groupName,
    required this.reportedId,
    required this.reportedName,
    required this.reporterId,
    required this.reporterName,
    required this.category,
    required this.detail,
    required this.status,
    required this.resolution,
    required this.createdAt,
  });
}
