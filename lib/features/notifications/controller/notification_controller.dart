import 'dart:async';

import 'package:ayar_app/features/notifications/model/notification_model.dart';
import 'package:ayar_app/features/notifications/service/onesignal_service.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:onesignal_flutter/onesignal_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

class NotificationState {
  const NotificationState({
    this.notifications = const [],
    this.unreadCount = 0,
    this.isLoading = false,
    this.error,
    this.hasPermission = false,
    this.isPushEnabled = false,
  });

  final List<AppNotification> notifications;
  final int unreadCount;
  final bool isLoading;
  final String? error;
  final bool hasPermission;
  final bool isPushEnabled;

  NotificationState copyWith({
    List<AppNotification>? notifications,
    int? unreadCount,
    bool? isLoading,
    Object? error = _sentinel,
    bool? hasPermission,
    bool? isPushEnabled,
  }) {
    return NotificationState(
      notifications: notifications ?? this.notifications,
      unreadCount: unreadCount ?? this.unreadCount,
      isLoading: isLoading ?? this.isLoading,
      error: identical(error, _sentinel) ? this.error : error as String?,
      hasPermission: hasPermission ?? this.hasPermission,
      isPushEnabled: isPushEnabled ?? this.isPushEnabled,
    );
  }

  static const _sentinel = Object();
}

class NotificationController extends StateNotifier<NotificationState> {
  NotificationController(this._ref) : super(const NotificationState()) {
    _initialize();
  }

  final Ref _ref;
  StreamSubscription<OSNotification>? _receivedSubscription;
  StreamSubscription<OSNotificationClickEvent>? _openedSubscription;

  static const String _notificationsKey = 'cached_notifications';
  static const int _maxCachedNotifications = 100;

  Future<void> _initialize() async {
    await _loadCachedNotifications();
    await _checkPermissionStatus();
    await _checkPushStatus();
    _setupListeners();
  }

  void _setupListeners() {
    // Listen to received notifications
    _receivedSubscription = OneSignalService.instance.notificationReceived.listen(
      (notification) {
        _handleNotificationReceived(notification);
      },
    );

    // Listen to opened notifications
    _openedSubscription = OneSignalService.instance.notificationOpened.listen(
      (result) {
        _handleNotificationOpened(result);
      },
    );
  }

  Future<void> _loadCachedNotifications() async {
    try {
      state = state.copyWith(isLoading: true);
      final prefs = await SharedPreferences.getInstance();
      final notificationsJson = prefs.getStringList(_notificationsKey);
      
      if (notificationsJson != null && notificationsJson.isNotEmpty) {
        final notifications = <AppNotification>[];
        for (final jsonString in notificationsJson) {
          try {
            // Simple JSON-like format: id|title|body|timestamp|isRead|imageUrl
            final parts = jsonString.split('|');
            if (parts.length >= 5) {
              notifications.add(AppNotification(
                id: parts[0],
                title: parts[1],
                body: parts[2],
                timestamp: DateTime.parse(parts[3]),
                isRead: parts[4] == 'true',
                imageUrl: parts.length > 5 && parts[5].isNotEmpty ? parts[5] : null,
              ));
            }
          } catch (e) {
            debugPrint('[NotificationController] Error parsing notification: $e');
          }
        }
        
        final unreadCount = notifications.where((n) => !n.isRead).length;
        state = state.copyWith(
          notifications: notifications,
          unreadCount: unreadCount,
          isLoading: false,
        );
      } else {
        state = state.copyWith(isLoading: false);
      }
    } catch (e) {
      debugPrint('[NotificationController] Error loading cached notifications: $e');
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> _saveCachedNotifications() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final notificationsJson = state.notifications
          .take(_maxCachedNotifications)
          .map((n) => '${n.id}|${n.title}|${n.body}|${n.timestamp.toIso8601String()}|${n.isRead}|${n.imageUrl ?? ''}')
          .toList();
      await prefs.setStringList(_notificationsKey, notificationsJson);
    } catch (e) {
      debugPrint('[NotificationController] Error saving cached notifications: $e');
    }
  }

  Future<void> _checkPermissionStatus() async {
    final hasPermission = await OneSignalService.instance.hasPermission();
    state = state.copyWith(hasPermission: hasPermission);
  }

  Future<void> _checkPushStatus() async {
    final isPushEnabled = await OneSignalService.instance.isPushEnabled();
    state = state.copyWith(isPushEnabled: isPushEnabled);
  }

  void _handleNotificationReceived(OSNotification notification) {
    try {
      // Access notification properties safely
      final notificationId = (notification.notificationId?.isNotEmpty ?? false)
          ? notification.notificationId!
          : DateTime.now().millisecondsSinceEpoch.toString();
      final title = (notification.title?.isNotEmpty ?? false) 
          ? notification.title! 
          : 'Notification';
      final body = (notification.body?.isNotEmpty ?? false) 
          ? notification.body! 
          : '';
      final additionalData = notification.additionalData;
      final bigPicture = notification.bigPicture;
      
      final appNotification = AppNotification(
        id: notificationId,
        title: title,
        body: body,
        timestamp: DateTime.now(),
        data: additionalData,
        imageUrl: bigPicture,
        isRead: false,
      );

      final updatedNotifications = [appNotification, ...state.notifications];
      final unreadCount = updatedNotifications.where((n) => !n.isRead).length;

      state = state.copyWith(
        notifications: updatedNotifications,
        unreadCount: unreadCount,
      );

      _saveCachedNotifications();
    } catch (e) {
      debugPrint('[NotificationController] Error handling notification received: $e');
    }
  }

  void _handleNotificationOpened(OSNotificationClickEvent event) {
    try {
      final notification = event.notification;
      final notificationId = (notification.notificationId?.isNotEmpty ?? false)
          ? notification.notificationId!
          : DateTime.now().millisecondsSinceEpoch.toString();

      // Check if this notification is already in our list
      final existingIndex = state.notifications.indexWhere((n) => n.id == notificationId);
      
      List<AppNotification> updatedNotifications;
      if (existingIndex >= 0) {
        // Update existing notification
        updatedNotifications = List.from(state.notifications);
        updatedNotifications[existingIndex] = updatedNotifications[existingIndex].copyWith(isRead: true);
      } else {
        // Add new notification if not found
        final title = (notification.title?.isNotEmpty ?? false) 
            ? notification.title! 
            : 'Notification';
        final body = (notification.body?.isNotEmpty ?? false) 
            ? notification.body! 
            : '';
        final appNotification = AppNotification(
          id: notificationId,
          title: title,
          body: body,
          timestamp: DateTime.now(),
          data: notification.additionalData,
          imageUrl: notification.bigPicture,
          isRead: true, // Mark as read since user opened it
        );
        updatedNotifications = [appNotification, ...state.notifications];
      }

      final unreadCount = updatedNotifications.where((n) => !n.isRead).length;

      state = state.copyWith(
        notifications: updatedNotifications,
        unreadCount: unreadCount,
      );

      _saveCachedNotifications();

      // Handle notification action/data if needed
      final additionalData = notification.additionalData;
      if (additionalData != null) {
        debugPrint('[NotificationController] Notification opened with data: $additionalData');
        // You can navigate to specific screens based on data here
      }
    } catch (e) {
      debugPrint('[NotificationController] Error handling notification opened: $e');
    }
  }

  Future<void> markAsRead(String notificationId) async {
    try {
      final updatedNotifications = state.notifications.map((n) {
        if (n.id == notificationId) {
          return n.copyWith(isRead: true);
        }
        return n;
      }).toList();

      final unreadCount = updatedNotifications.where((n) => !n.isRead).length;

      state = state.copyWith(
        notifications: updatedNotifications,
        unreadCount: unreadCount,
      );

      await _saveCachedNotifications();
    } catch (e) {
      debugPrint('[NotificationController] Error marking as read: $e');
    }
  }

  Future<void> markAllAsRead() async {
    try {
      final updatedNotifications = state.notifications
          .map((n) => n.copyWith(isRead: true))
          .toList();

      state = state.copyWith(
        notifications: updatedNotifications,
        unreadCount: 0,
      );

      await _saveCachedNotifications();
    } catch (e) {
      debugPrint('[NotificationController] Error marking all as read: $e');
    }
  }

  Future<void> deleteNotification(String notificationId) async {
    try {
      final updatedNotifications = state.notifications
          .where((n) => n.id != notificationId)
          .toList();

      final unreadCount = updatedNotifications.where((n) => !n.isRead).length;

      state = state.copyWith(
        notifications: updatedNotifications,
        unreadCount: unreadCount,
      );

      await _saveCachedNotifications();
    } catch (e) {
      debugPrint('[NotificationController] Error deleting notification: $e');
    }
  }

  Future<void> clearAll() async {
    try {
      state = state.copyWith(
        notifications: [],
        unreadCount: 0,
      );

      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_notificationsKey);
    } catch (e) {
      debugPrint('[NotificationController] Error clearing all: $e');
    }
  }

  Future<void> requestPermission() async {
    try {
      state = state.copyWith(isLoading: true);
      final granted = await OneSignalService.instance.requestPermission();
      state = state.copyWith(
        hasPermission: granted,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  Future<void> refresh() async {
    await _checkPermissionStatus();
    await _checkPushStatus();
  }

  @override
  void dispose() {
    _receivedSubscription?.cancel();
    _openedSubscription?.cancel();
    super.dispose();
  }
}

final notificationControllerProvider =
    StateNotifierProvider<NotificationController, NotificationState>((ref) {
  return NotificationController(ref);
});
