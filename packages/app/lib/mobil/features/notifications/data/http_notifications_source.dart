import '../../../shared/api/api_client.dart';
import 'notification_item.dart';
import 'notifications_source.dart';

/// Ekranın gösterdiği tek sayfanın boyutu.
const notificationsPageSize = 20;

/// Öğrencinin bildirimleri: `GET /api/me/notifications` (ilk sayfa) ve
/// `PUT /api/me/notifications/{id}/read`.
class HttpNotificationsSource implements NotificationsSource {
  HttpNotificationsSource(this._api);

  final ApiClient _api;

  @override
  Future<NotificationsResult> fetchFirstPage() async {
    final response = await _api.get(
      '/api/me/notifications',
      query: {'page': '1', 'pageSize': '$notificationsPageSize'},
    );
    if (response case ApiSuccess(
      body: {
        'unreadCount': final int unreadCount,
        'items': final List<Object?> items,
      },
    )) {
      final notifications = <NotificationItem>[];
      for (final item in items) {
        final notification = item is Map<String, Object?>
            ? NotificationItem.fromJson(item)
            : null;
        if (notification == null) return const NotificationsFailed();
        notifications.add(notification);
      }
      return NotificationsLoaded(
        items: notifications,
        unreadCount: unreadCount,
      );
    }
    return const NotificationsFailed();
  }

  @override
  Future<bool> markRead(String notificationId) async {
    final response = await _api.put(
      '/api/me/notifications/$notificationId/read',
    );
    return response is ApiSuccess;
  }
}
