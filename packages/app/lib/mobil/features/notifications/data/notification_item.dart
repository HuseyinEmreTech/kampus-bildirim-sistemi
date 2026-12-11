/// Öğrenciye gelen "çözüldü" bildirimi (03-domain-design: Notification).
class NotificationItem {
  const NotificationItem({
    required this.id,
    required this.reportId,
    required this.message,
    required this.createdAt,
    required this.isRead,
  });

  final String id;
  final String reportId;
  final String message;
  final DateTime createdAt;
  final bool isRead;

  /// Sunucudaki bir bildirimi okur (`notificationId, reportId, message,
  /// createdAt, readAt`); biçim beklenenden farklıysa `null`. `readAt` doluysa
  /// okunmuş.
  static NotificationItem? fromJson(Map<String, Object?> json) {
    if (json case {
      'notificationId': final String id,
      'reportId': final String reportId,
      'message': final String message,
      'createdAt': final String createdAtValue,
    }) {
      final createdAt = DateTime.tryParse(createdAtValue);
      if (createdAt == null) return null;
      return NotificationItem(
        id: id,
        reportId: reportId,
        message: message,
        createdAt: createdAt,
        isRead: json['readAt'] != null,
      );
    }
    return null;
  }

  /// Okundu işaretlenmiş kopyası.
  NotificationItem markedRead() => NotificationItem(
    id: id,
    reportId: reportId,
    message: message,
    createdAt: createdAt,
    isRead: true,
  );
}
