import 'package:ayar_app/ui/ayar_material.dart';

class NotificationItem {
  const NotificationItem({
    required this.title,
    required this.message,
    required this.timestamp,
  });

  final String title;
  final String message;
  final DateTime timestamp;
}

List<NotificationItem> kNotifications = [
  NotificationItem(
    title: 'Funds Added',
    message: '200.000 KD were added to your fund balance.',
    timestamp: DateTime(2025, 10, 23, 14, 24),
  ),
  NotificationItem(
    title: 'New Arrival',
    message:
        'A new Hala February Collection has just arrived, visit ayar24.com.kw for more details.',
    timestamp: DateTime(2025, 10, 20, 9, 42),
  ),
  NotificationItem(
    title: 'Order Placed',
    message: 'Your order no. #2345 has been initiated and is under review.',
    timestamp: DateTime(2025, 10, 16, 18, 10),
  ),
  NotificationItem(
    title: 'Gold Sold',
    message: '2.500 gm gold was sold from your account on 23rd Oct, 2025.',
    timestamp: DateTime(2025, 10, 10, 11, 05),
  ),
];
