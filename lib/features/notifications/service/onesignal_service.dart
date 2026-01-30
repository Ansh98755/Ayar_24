import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:onesignal_flutter/onesignal_flutter.dart';
import 'package:permission_handler/permission_handler.dart'
    as permission_handler;

/// OneSignal App ID - Replace with your actual OneSignal App ID
/// Get this from your OneSignal dashboard: https://app.onesignal.com
const String _oneSignalAppId = String.fromEnvironment(
  'ONESIGNAL_APP_ID',
  defaultValue: '090eb0c5-fd39-427a-b8a8-957f067667c8',
);

/// Service for managing OneSignal push notifications
/// Handles initialization, permissions, and notification events
class OneSignalService {
  OneSignalService._();
  static final OneSignalService instance = OneSignalService._();
  bool _initialized = false;
  String? _playerId;
  String? _pushToken;
  final _notificationReceivedController =
      StreamController<OSNotification>.broadcast();
  final _notificationOpenedController =
      StreamController<OSNotificationClickEvent>.broadcast();

  /// Stream of received notifications
  Stream<OSNotification> get notificationReceived =>
      _notificationReceivedController.stream;

  /// Stream of opened notifications
  Stream<OSNotificationClickEvent> get notificationOpened =>
      _notificationOpenedController.stream;

  /// Current player ID (OneSignal user ID)
  String? get playerId => _playerId;

  /// Current push token
  String? get pushToken => _pushToken;

  /// Whether OneSignal is initialized
  bool get isInitialized => _initialized;

  /// Initialize OneSignal with proper configuration
  /// Call this in main.dart before runApp()
  Future<void> initialize() async {
    if (_initialized) {
      debugPrint('[OneSignal] Already initialized');
      return;
    }

    try {
      debugPrint('[OneSignal] Initializing...');

      // Validate App ID
      if (_oneSignalAppId == 'YOUR_ONESIGNAL_APP_ID') {
        debugPrint('[OneSignal] ⚠️  WARNING: OneSignal App ID not configured!');
        debugPrint(
          '[OneSignal] Set ONESIGNAL_APP_ID environment variable or update the constant',
        );
        return;
      }

      // Set App ID
      OneSignal.initialize(_oneSignalAppId);

      // Configure notification settings and handlers first (iOS needs these before permission request)
      _configureNotificationSettings();
      _setupNotificationHandlers();

      // Request permission (iOS) - must use OneSignal API to show native dialog
      if (Platform.isIOS) {
        await _requestIOSPermission();
      }

      // Request permission (Android 13+)
      if (Platform.isAndroid) {
        await _requestAndroidPermission();
      }

      // Get initial player ID (async, may be null initially)
      try {
        _playerId = await OneSignal.User.getOnesignalId();
        debugPrint('[OneSignal] Player ID: $_playerId');
      } catch (e) {
        debugPrint('[OneSignal] Player ID not available yet: $e');
      }

      // Get push token (async, may be null initially)
      try {
        final subscription = OneSignal.User.pushSubscription;
        _pushToken = subscription.id;
        debugPrint('[OneSignal] Push Token: $_pushToken');
      } catch (e) {
        debugPrint('[OneSignal] Push Token not available yet: $e');
      }

      _initialized = true;
      debugPrint('[OneSignal] ✅ Initialized successfully');
    } catch (e, stackTrace) {
      debugPrint('[OneSignal] ❌ Initialization error: $e');
      debugPrint('[OneSignal] Stack trace: $stackTrace');
    }
  }

  /// Request notification permission on iOS (OneSignal API shows native system dialog)
  Future<void> _requestIOSPermission() async {
    try {
      // Defer so native UNUserNotificationCenter is ready after OneSignal init
      await Future<void>.delayed(const Duration(milliseconds: 300));
      final granted = await OneSignal.Notifications.requestPermission(true);
      debugPrint('[OneSignal] iOS notification permission: $granted');
      if (!granted) {
        debugPrint('[OneSignal] ⚠️  iOS notification permission denied');
      }
    } catch (e) {
      debugPrint('[OneSignal] Error requesting iOS permission: $e');
    }
  }

  /// Request notification permission on Android 13+
  Future<void> _requestAndroidPermission() async {
    try {
      final status = await permission_handler.Permission.notification.request();
      debugPrint('[OneSignal] Android notification permission: $status');

      if (status.isDenied) {
        debugPrint('[OneSignal] ⚠️  Android notification permission denied');
      } else if (status.isPermanentlyDenied) {
        debugPrint(
          '[OneSignal] ⚠️  Android notification permission permanently denied',
        );
        // Optionally open app settings
        // await permission_handler.openAppSettings();
      }
    } catch (e) {
      debugPrint('[OneSignal] Error requesting Android permission: $e');
    }
  }

  /// Configure OneSignal notification settings
  void _configureNotificationSettings() {
    // Set notification will show in foreground handler
    OneSignal.Notifications.addForegroundWillDisplayListener((event) {
      debugPrint(
        '[OneSignal] Notification will show in foreground: ${event.notification.notificationId}',
      );
      // Display the notification even when app is in foreground
      event.notification.display();

      // Also add to received stream for our controller
      _notificationReceivedController.add(event.notification);
    });

    // Privacy consent (GDPR compliance)
    OneSignal.consentRequired(false);
  }

  /// Set up notification event handlers
  void _setupNotificationHandlers() {
    // Handle notification clicked/opened
    OneSignal.Notifications.addClickListener((event) {
      debugPrint(
        '[OneSignal] Notification clicked: ${event.notification.notificationId}',
      );
      _notificationOpenedController.add(event);
    });

    // Handle notification received (when app is in foreground)
    // Note: Background notifications are handled automatically by OneSignal
    // This listener is already set up in _configureNotificationSettings
    // via addForegroundWillDisplayListener, which also triggers on receive
  }

  /// Set user email for targeting
  Future<void> setEmail(String email) async {
    try {
      await OneSignal.User.addEmail(email);
      debugPrint('[OneSignal] Email set: $email');
    } catch (e) {
      debugPrint('[OneSignal] Error setting email: $e');
    }
  }

  /// Set user phone number for targeting
  Future<void> setPhoneNumber(String phoneNumber) async {
    try {
      await OneSignal.User.addSms(phoneNumber);
      debugPrint('[OneSignal] Phone number set: $phoneNumber');
    } catch (e) {
      debugPrint('[OneSignal] Error setting phone number: $e');
    }
  }

  /// Set external user ID (link to your backend user ID)
  /// Must call login() first before using addAlias()
  Future<void> setExternalUserId(String userId) async {
    try {
      // Login first to establish external ID
      await OneSignal.login(userId);
      // Optionally add alias after login
      // await OneSignal.User.addAlias('user_id', userId);
      debugPrint('[OneSignal] External user ID set: $userId');

      // Update player ID after login
      try {
        _playerId = await OneSignal.User.getOnesignalId();
        debugPrint('[OneSignal] Updated Player ID: $_playerId');
      } catch (e) {
        debugPrint('[OneSignal] Could not update Player ID: $e');
      }
    } catch (e) {
      debugPrint('[OneSignal] Error setting external user ID: $e');
    }
  }

  /// Remove external user ID (logout)
  Future<void> removeExternalUserId() async {
    try {
      await OneSignal.logout();
      debugPrint('[OneSignal] External user ID removed');
    } catch (e) {
      debugPrint('[OneSignal] Error removing external user ID: $e');
    }
  }

  /// Set user tags for segmentation
  Future<void> setTags(Map<String, String> tags) async {
    try {
      await OneSignal.User.addTags(tags);
      debugPrint('[OneSignal] Tags set: $tags');
    } catch (e) {
      debugPrint('[OneSignal] Error setting tags: $e');
    }
  }

  /// Remove user tags
  Future<void> removeTags(List<String> keys) async {
    try {
      await OneSignal.User.removeTags(keys);
      debugPrint('[OneSignal] Tags removed: $keys');
    } catch (e) {
      debugPrint('[OneSignal] Error removing tags: $e');
    }
  }

  /// Send a tag
  Future<void> sendTag(String key, String value) async {
    try {
      await OneSignal.User.addTags({key: value});
      debugPrint('[OneSignal] Tag sent: $key = $value');
    } catch (e) {
      debugPrint('[OneSignal] Error sending tag: $e');
    }
  }

  /// Delete a tag
  Future<void> deleteTag(String key) async {
    try {
      await OneSignal.User.removeTags([key]);
      debugPrint('[OneSignal] Tag deleted: $key');
    } catch (e) {
      debugPrint('[OneSignal] Error deleting tag: $e');
    }
  }

  /// Enable push notifications
  Future<void> enablePush() async {
    try {
      await OneSignal.User.pushSubscription.optIn();
      debugPrint('[OneSignal] Push notifications enabled');
    } catch (e) {
      debugPrint('[OneSignal] Error enabling push: $e');
    }
  }

  /// Disable push notifications
  Future<void> disablePush() async {
    try {
      await OneSignal.User.pushSubscription.optOut();
      debugPrint('[OneSignal] Push notifications disabled');
    } catch (e) {
      debugPrint('[OneSignal] Error disabling push: $e');
    }
  }

  /// Check if push notifications are enabled
  Future<bool> isPushEnabled() async {
    try {
      final subscription = OneSignal.User.pushSubscription;
      // Check if opted in and has permission
      final optedIn = subscription.optedIn ?? false;
      final hasPerm = await hasPermission();
      return optedIn && hasPerm;
    } catch (e) {
      debugPrint('[OneSignal] Error checking push status: $e');
      return false;
    }
  }

  /// Request notification permission explicitly
  Future<bool> requestPermission() async {
    try {
      if (Platform.isIOS) {
        // Request permission via OneSignal
        final granted = await OneSignal.Notifications.requestPermission(true);
        return granted;
      } else if (Platform.isAndroid) {
        // For Android 13+, use permission_handler
        final status =
            await permission_handler.Permission.notification.request();
        if (status.isGranted) {
          // Also request via OneSignal for consistency
          await OneSignal.Notifications.requestPermission(true);
        }
        return status.isGranted;
      }
      return false;
    } catch (e) {
      debugPrint('[OneSignal] Error requesting permission: $e');
      return false;
    }
  }

  /// Check notification permission status
  Future<bool> hasPermission() async {
    try {
      if (Platform.isIOS) {
        // Check OneSignal permission status
        final permission = OneSignal.Notifications.permission;
        return permission;
      } else if (Platform.isAndroid) {
        // For Android 13+, check system permission
        final status = await permission_handler.Permission.notification.status;
        return status.isGranted;
      }
      return false;
    } catch (e) {
      debugPrint('[OneSignal] Error checking permission: $e');
      return false;
    }
  }

  /// Open app settings for notification permissions
  Future<void> openAppSettings() async {
    try {
      // If permission is permanently denied, open app settings
      final status = await permission_handler.Permission.notification.status;
      if (status.isPermanentlyDenied) {
        await permission_handler.openAppSettings();
        debugPrint('[OneSignal] Opened app settings');
      } else {
        // Try requesting permission first
        await requestPermission();
      }
    } catch (e) {
      debugPrint('[OneSignal] Error opening app settings: $e');
    }
  }

  /// Dispose resources
  void dispose() {
    _notificationReceivedController.close();
    _notificationOpenedController.close();
  }
}
