import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

/// Cross-platform notification helper for KampusTrade.
/// - On Android: displays native system heads-up notifications with sound & vibration.
/// - On Web & tests: safely no-ops native plugin calls while the in-app
///   floating notification banner displays live chat and offer alerts.
// AI-assisted: Google Antigravity, see AI Log #4
class NotificationService {
  NotificationService._();

  static final NotificationService instance = NotificationService._();

  static const String _channelId = 'kampustrade_alerts';
  static const String _channelName = 'Chat & Offer Alerts';
  static const String _channelDesc =
      'Real-time notifications for student chat messages, price offers, and meetup updates.';

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  bool _initialized = false;
  int _nextId = 100;

  /// Tracks the currently open chat room ID so we do not buzz for a chat the
  /// user is already actively reading.
  String? activeChatId;

  Future<void> initialize() async {
    if (_initialized || kIsWeb) return;
    try {
      const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
      const initSettings = InitializationSettings(android: androidInit);
      await _plugin.initialize(initSettings);

      const channel = AndroidNotificationChannel(
        _channelId,
        _channelName,
        description: _channelDesc,
        importance: Importance.max,
        playSound: true,
        enableVibration: true,
      );

      final androidImpl = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      await androidImpl?.createNotificationChannel(channel);
      _initialized = true;
    } catch (e) {
      debugPrint('NotificationService init skipped: $e');
    }
  }

  /// Requests Android 13+ runtime notification permission when applicable.
  Future<bool> requestPermission() async {
    if (kIsWeb) return true;
    await initialize();
    try {
      final androidImpl = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      final granted = await androidImpl?.requestNotificationsPermission();
      return granted ?? true;
    } catch (e) {
      debugPrint('Notification permission request error: $e');
      return false;
    }
  }

  /// Fires a native Android status-bar heads-up notification.
  Future<void> showSystemNotification({
    required String title,
    required String body,
  }) async {
    if (kIsWeb) return;
    await initialize();
    try {
      const androidDetails = AndroidNotificationDetails(
        _channelId,
        _channelName,
        channelDescription: _channelDesc,
        importance: Importance.max,
        priority: Priority.high,
        playSound: true,
        enableVibration: true,
        icon: '@mipmap/ic_launcher',
      );
      const details = NotificationDetails(android: androidDetails);
      await _plugin.show(_nextId++, title, body, details);
    } catch (e) {
      debugPrint('showSystemNotification error: $e');
    }
  }
}
