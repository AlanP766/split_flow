enum NotifType { expense, payment, reminder, group }

class AppNotification {
  final String id;
  final String title;
  final NotifType type;
  final DateTime date;

  AppNotification({
    required this.id,
    required this.title,
    required this.type,
    required this.date,
  });
}
