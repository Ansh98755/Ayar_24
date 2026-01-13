import 'package:ayar_app/features/notifications/data/notification_data.dart';
import 'package:ayar_app/theme/ayar_theme.dart';
import 'package:ayar_app/widgets/ayar_app_bar.dart';
import 'package:ayar_app/ui/ayar_material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  static Route<void> route() {
    return MaterialPageRoute<void>(builder: (_) => const NotificationsScreen());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AyarTheme.charcoal,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w), // Responsive padding
              child: AyarAppBar(onBellTap: () {}),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.of(context).maybePop(),
                    icon: const Icon(
                      Icons.arrow_back_ios_new,
                      color: Colors.white,
                    ),
                  ),
                  SizedBox(width: 8.w), // Responsive spacing
                  Text(
                    'Notifications',
                    style: AyarTheme.title.copyWith(fontSize: 24.sp), // Increased from 22 to 24.sp
                  ),
                  const Spacer(),
                  const Icon(Icons.notifications_none, color: AyarTheme.gold),
                ],
              ),
            ),
            SizedBox(height: 12.h), // Responsive spacing
            Expanded(
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 20.w), // Responsive padding
                child: Column(
                  children: [
                    const _NotificationHero(),
                    SizedBox(height: 16.h), // Responsive spacing
                    Expanded(
                      child: ListView.separated(
                        itemCount: kNotifications.length,
                        separatorBuilder: (_, __) => SizedBox(height: 12.h), // Responsive spacing
                        itemBuilder: (context, index) {
                          final notification = kNotifications[index];
                          return _NotificationCard(item: notification);
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NotificationHero extends StatelessWidget {
  const _NotificationHero();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(24.w), // Responsive padding
      decoration: BoxDecoration(
        color: AyarTheme.surface,
        borderRadius: BorderRadius.circular(28.r), // Responsive border radius
        border: Border.all(color: Colors.white.withOpacity(0.08)),
      ),
      child: Column(
        children: [
          Icon(
            Icons.notifications_active,
            color: AyarTheme.gold,
            size: 48.w, // Responsive icon size
          ),
          SizedBox(height: 12.h), // Responsive spacing
          Text(
            'You haven\'t gotten any notifications yet!',
            style: AyarTheme.title.copyWith(fontSize: 20.sp), // Increased from 18 to 20.sp
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 8.h), // Responsive spacing
          Text(
            'We\'ll alert you when something cool happens.',
            style: AyarTheme.body,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _NotificationCard extends StatelessWidget {
  const _NotificationCard({required this.item});

  final NotificationItem item;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(16.w), // Responsive padding
      decoration: BoxDecoration(
        color: AyarTheme.surface,
        borderRadius: BorderRadius.circular(22.r), // Responsive border radius
        border: Border.all(color: Colors.white.withOpacity(0.08)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(item.title, style: AyarTheme.title.copyWith(fontSize: 18.sp)), // Increased from 16 to 18.sp
          SizedBox(height: 6.h), // Responsive spacing
          Text(item.message, style: AyarTheme.body),
          SizedBox(height: 6.h), // Responsive spacing
          Text(
            _formatTimestamp(item.timestamp),
            style: AyarTheme.hint.copyWith(fontSize: 14.sp), // Increased from 12 to 14.sp
          ),
        ],
      ),
    );
  }

  String _formatTimestamp(DateTime time) {
    return '${time.day.toString().padLeft(2, '0')} '
        '${_month(time.month)} ${time.year} • '
        '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
  }

  String _month(int month) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return months[month - 1];
  }
}
