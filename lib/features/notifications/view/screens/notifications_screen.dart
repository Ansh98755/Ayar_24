import 'package:ayar_app/features/notifications/controller/notification_controller.dart';
import 'package:ayar_app/features/notifications/model/notification_model.dart';
import 'package:ayar_app/theme/ayar_theme.dart';
import 'package:ayar_app/ui/ayar_material.dart' hide Text;
import 'package:ayar_app/widgets/ayar_app_bar.dart';
import 'package:ayar_app/widgets/ayar_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class NotificationsScreen extends ConsumerStatefulWidget {
  const NotificationsScreen({super.key});

  static Route<void> route() {
    return MaterialPageRoute<void>(builder: (_) => const NotificationsScreen());
  }

  @override
  ConsumerState<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends ConsumerState<NotificationsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(notificationControllerProvider.notifier).refresh();
    });
  }

  Future<void> _refresh() async {
    await ref.read(notificationControllerProvider.notifier).refresh();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(notificationControllerProvider);

    return Scaffold(
      backgroundColor: AyarTheme.charcoal,
      body: SafeArea(
        top: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: AyarAppBar(onBellTap: () {}),
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.w),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.of(context).maybePop(),
                    icon: const Icon(
                      Icons.arrow_back_ios_new,
                      color: Colors.white,
                    ),
                  ),
                  SizedBox(width: 8.w),
                  Text(
                    'Notifications',
                    style: AyarTheme.title.copyWith(fontSize: 24.sp),
                  ),
                  const Spacer(),
                  if (state.unreadCount > 0)
                    Container(
                      padding: EdgeInsets.all(4.w),
                      decoration: BoxDecoration(
                        color: AyarTheme.gold,
                        shape: BoxShape.circle,
                      ),
                      child: Text(
                        '${state.unreadCount > 99 ? '99+' : state.unreadCount}',
                        style: TextStyle(
                          color: AyarTheme.charcoal,
                          fontSize: 12.sp,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  SizedBox(width: 8.w),
                  const Icon(Icons.notifications_none, color: AyarTheme.gold),
                ],
              ),
            ),
            SizedBox(height: 12.h),
            Expanded(
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 20.w),
                child: _buildContent(state),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContent(NotificationState state) {
    if (state.isLoading && state.notifications.isEmpty) {
      return Center(
        child: CircularProgressIndicator(color: AyarTheme.gold),
      );
    }

    if (state.error != null && state.notifications.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, color: AyarTheme.danger, size: 48.w),
            SizedBox(height: 12.h),
            Text(
              'Error loading notifications',
              style: AyarTheme.title.copyWith(fontSize: 20.sp),
            ),
            SizedBox(height: 6.h),
            Text(
              state.error!,
              style: AyarTheme.body.copyWith(color: Colors.white70),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 16.h),
            AyarButton(
              label: 'Retry',
              expanded: false,
              onPressed: _refresh,
            ),
          ],
        ),
      );
    }

    if (!state.hasPermission) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.notifications_off, color: AyarTheme.gold, size: 48.w),
            SizedBox(height: 12.h),
            Text(
              'Notifications Disabled',
              style: AyarTheme.title.copyWith(fontSize: 20.sp),
            ),
            SizedBox(height: 6.h),
            Text(
              'Enable notifications to receive updates',
              style: AyarTheme.body.copyWith(color: Colors.white70),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 16.h),
            AyarButton(
              label: 'Enable Notifications',
              expanded: false,
              onPressed: () {
                ref.read(notificationControllerProvider.notifier).requestPermission();
              },
            ),
          ],
        ),
      );
    }

    if (state.notifications.isEmpty) {
      return const _NotificationHero();
    }

    return Column(
      children: [
        if (state.unreadCount > 0)
          Padding(
            padding: EdgeInsets.only(bottom: 12.h),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () {
                    ref.read(notificationControllerProvider.notifier).markAllAsRead();
                  },
                  child: Text(
                    'Mark all as read',
                    style: AyarTheme.body.copyWith(color: AyarTheme.gold),
                  ),
                ),
              ],
            ),
          ),
        Expanded(
          child: RefreshIndicator(
            color: AyarTheme.gold,
            onRefresh: _refresh,
            child: ListView.separated(
              itemCount: state.notifications.length,
              separatorBuilder: (_, __) => SizedBox(height: 12.h),
              itemBuilder: (context, index) {
                final notification = state.notifications[index];
                return _NotificationCard(
                  notification: notification,
                  onTap: () {
                    if (!notification.isRead) {
                      ref.read(notificationControllerProvider.notifier)
                          .markAsRead(notification.id);
                    }
                  },
                  onDelete: () {
                    ref.read(notificationControllerProvider.notifier)
                        .deleteNotification(notification.id);
                  },
                );
              },
            ),
          ),
        ),
      ],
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
  const _NotificationCard({
    required this.notification,
    required this.onTap,
    required this.onDelete,
  });

  final AppNotification notification;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: Key(notification.id),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => onDelete(),
      background: Container(
        alignment: Alignment.centerRight,
        padding: EdgeInsets.symmetric(horizontal: 20.w),
        decoration: BoxDecoration(
          color: AyarTheme.danger,
          borderRadius: BorderRadius.circular(22.r),
        ),
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22.r),
        child: Container(
          padding: EdgeInsets.all(16.w),
          decoration: BoxDecoration(
            color: notification.isRead
                ? AyarTheme.surface
                : AyarTheme.surface.withOpacity(0.7),
            borderRadius: BorderRadius.circular(22.r),
            border: Border.all(
              color: notification.isRead
                  ? Colors.white.withOpacity(0.08)
                  : AyarTheme.gold.withOpacity(0.3),
              width: notification.isRead ? 1 : 1.5,
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (!notification.isRead)
                Container(
                  width: 8.w,
                  height: 8.h,
                  margin: EdgeInsets.only(right: 12.w, top: 6.h),
                  decoration: BoxDecoration(
                    color: AyarTheme.gold,
                    shape: BoxShape.circle,
                  ),
                ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      notification.title,
                      style: AyarTheme.title.copyWith(
                        fontSize: 18.sp,
                        fontWeight: notification.isRead
                            ? FontWeight.normal
                            : FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 6.h),
                    Text(
                      notification.body,
                      style: AyarTheme.body.copyWith(
                        color: notification.isRead
                            ? Colors.white70
                            : Colors.white,
                      ),
                    ),
                    SizedBox(height: 6.h),
                    Text(
                      _formatTimestamp(notification.timestamp),
                      style: AyarTheme.hint.copyWith(fontSize: 14.sp),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatTimestamp(DateTime time) {
    final now = DateTime.now();
    final difference = now.difference(time);

    if (difference.inDays == 0) {
      if (difference.inHours == 0) {
        if (difference.inMinutes == 0) {
          return 'Just now';
        }
        return '${difference.inMinutes}m ago';
      }
      return '${difference.inHours}h ago';
    } else if (difference.inDays == 1) {
      return 'Yesterday • ${_formatTime(time)}';
    } else if (difference.inDays < 7) {
      return '${difference.inDays}d ago • ${_formatTime(time)}';
    } else {
      return '${time.day.toString().padLeft(2, '0')} '
          '${_month(time.month)} ${time.year} • '
          '${_formatTime(time)}';
    }
  }

  String _formatTime(DateTime time) {
    return '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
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
