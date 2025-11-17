import 'package:ayar_app/features/notifications/view/screens/notifications_screen.dart';
import 'package:ayar_app/ui/ayar_material.dart';

class NotificationLauncher {
  const NotificationLauncher._();

  static void open(BuildContext context) {
    Navigator.of(context).push(NotificationsScreen.route());
  }
}
