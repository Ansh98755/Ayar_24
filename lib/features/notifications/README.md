# OneSignal Push Notifications Implementation

This directory contains a complete OneSignal push notification implementation for Android and iOS.

## Setup Instructions

### 1. Get Your OneSignal App ID

1. Go to [OneSignal Dashboard](https://app.onesignal.com)
2. Create a new app or select an existing one
3. Copy your App ID from the Settings > Keys & IDs page

### 2. Configure OneSignal App ID

You have two options:

#### Option A: Environment Variable (Recommended for CI/CD)
```bash
flutter run --dart-define=ONESIGNAL_APP_ID=your-app-id-here
```

#### Option B: Update the Constant
Edit `lib/features/notifications/service/onesignal_service.dart`:
```dart
const String _oneSignalAppId = 'your-app-id-here';
```

### 3. Android Setup

The Android configuration is already complete:
- ✅ Permissions added to `AndroidManifest.xml`
- ✅ OneSignal services and receivers configured
- ✅ No additional setup needed

### 4. iOS Setup

The iOS configuration is already complete:
- ✅ Background modes enabled in `Info.plist`
- ✅ AppDelegate configured for notifications
- ✅ No additional setup needed

### 5. Install Dependencies

Run:
```bash
flutter pub get
```

## Usage

### Initialize OneSignal

OneSignal is automatically initialized in `main.dart`. No additional code needed.

### Set User Information (After Login)

```dart
// Set external user ID (link to your backend user ID)
await OneSignalService.instance.setExternalUserId('user123');

// Set user email
await OneSignalService.instance.setEmail('user@example.com');

// Set user phone number
await OneSignalService.instance.setPhoneNumber('+1234567890');

// Set user tags for segmentation
await OneSignalService.instance.setTags({
  'subscription_tier': 'premium',
  'language': 'en',
});
```

### Remove User Information (On Logout)

```dart
await OneSignalService.instance.removeExternalUserId();
```

### Request Notification Permission

```dart
final granted = await OneSignalService.instance.requestPermission();
if (granted) {
  print('Notification permission granted');
}
```

### Check Permission Status

```dart
final hasPermission = await OneSignalService.instance.hasPermission();
```

### Enable/Disable Push Notifications

```dart
// Enable
await OneSignalService.instance.enablePush();

// Disable
await OneSignalService.instance.disablePush();

// Check status
final isEnabled = await OneSignalService.instance.isPushEnabled();
```

### Listen to Notifications

The `NotificationController` automatically handles:
- ✅ Notification received (when app is in foreground/background)
- ✅ Notification opened (when user taps a notification)
- ✅ Caching notifications locally
- ✅ Marking notifications as read
- ✅ Managing unread count

### Access Notifications in UI

```dart
final state = ref.watch(notificationControllerProvider);

// Get all notifications
final notifications = state.notifications;

// Get unread count
final unreadCount = state.unreadCount;

// Mark notification as read
ref.read(notificationControllerProvider.notifier)
    .markAsRead(notificationId);

// Mark all as read
ref.read(notificationControllerProvider.notifier)
    .markAllAsRead();

// Delete notification
ref.read(notificationControllerProvider.notifier)
    .deleteNotification(notificationId);
```

## Features

- ✅ **Cross-platform**: Works on both Android and iOS
- ✅ **Permission handling**: Automatic permission requests with fallbacks
- ✅ **Foreground notifications**: Shows notifications even when app is open
- ✅ **Notification caching**: Stores notifications locally for offline access
- ✅ **Unread tracking**: Tracks unread notification count
- ✅ **User targeting**: Support for external user IDs, email, phone, and tags
- ✅ **Event handling**: Handles notification received and opened events
- ✅ **Error handling**: Comprehensive error handling and logging
- ✅ **Optimized**: Efficient caching and state management

## Testing

### Test Notification from OneSignal Dashboard

1. Go to OneSignal Dashboard > Messages > New Push
2. Select your app
3. Compose your message
4. Click "Send Message"

### Test Notification via API

Use the OneSignal REST API to send test notifications:
```bash
curl --include \
     --request POST \
     --header "Content-Type: application/json; charset=utf-8" \
     --header "Authorization: Basic YOUR_REST_API_KEY" \
     --data-binary "{\"app_id\":\"YOUR_APP_ID\",\"contents\":{\"en\":\"Test message\"},\"included_segments\":[\"All\"]}" \
     https://onesignal.com/api/v1/notifications
```

## Troubleshooting

### Notifications not received on Android

1. Check if notification permission is granted (Android 13+)
2. Verify OneSignal App ID is correct
3. Check device notification settings
4. Verify app is not in battery optimization mode

### Notifications not received on iOS

1. Check if notification permission is granted
2. Verify OneSignal App ID is correct
3. Check device notification settings
4. Ensure app has proper capabilities in Xcode

### Permission denied

- User can manually enable in app settings
- Use `OneSignalService.instance.openAppSettings()` to guide users

## Architecture

```
lib/features/notifications/
├── service/
│   └── onesignal_service.dart      # OneSignal service wrapper
├── controller/
│   └── notification_controller.dart # Riverpod state management
├── model/
│   └── notification_model.dart     # Notification data model
└── view/
    └── screens/
        └── notifications_screen.dart # UI for notifications list
```

## Additional Resources

- [OneSignal Flutter SDK Documentation](https://documentation.onesignal.com/docs/flutter-sdk-setup)
- [OneSignal Dashboard](https://app.onesignal.com)
- [OneSignal REST API](https://documentation.onesignal.com/reference)
