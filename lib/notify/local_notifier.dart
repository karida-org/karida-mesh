import 'dart:convert';
import 'dart:io';
import 'dart:ui';

import 'package:crypto/crypto.dart';
import 'package:flutter/widgets.dart' show basicLocaleListResolution;
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../l10n/app_localizations.dart';
import 'notifier.dart';

/// Notifications of the phone itself. Nothing goes over the internet.
class LocalNotifier implements Notifier {
  final _plugin = FlutterLocalNotificationsPlugin();
  final _lastSound = <String, DateTime>{};

  /// After a gap many messages arrive at once. They make one sound.
  static const _pause = Duration(seconds: 10);
  static const _maxLines = 5;

  /// There may be no screen, so the language comes from the phone.
  static L10n get _texts => lookupL10n(
    basicLocaleListResolution(
      PlatformDispatcher.instance.locales,
      L10n.supportedLocales,
    ),
  );

  /// The same for a conversation after every start. 0 to 9 stay free for the
  /// permanent notification of the connection.
  static int idOf(String talk) {
    final b = sha256.convert(utf8.encode(talk)).bytes;
    final n = (b[0] & 0x7f) << 24 | b[1] << 16 | b[2] << 8 | b[3];
    return n < 10 ? n + 10 : n;
  }

  late void Function(String talk) _onTap;

  void _tapped(NotificationResponse? r) {
    final talk = r?.payload;
    if (talk != null && talk.isNotEmpty) _onTap(talk);
  }

  @override
  Future<void> start(void Function(String talk) onTap) async {
    _onTap = onTap;
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('ic_notification'),
        // The question comes later, when the first device is ready.
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
      ),
      onDidReceiveNotificationResponse: _tapped,
    );
    // On Android there is no screen yet: see [checkLaunch].
    if (Platform.isIOS) await checkLaunch();
  }

  @override
  Future<void> checkLaunch() async {
    final launch = await _plugin.getNotificationAppLaunchDetails();
    if (launch?.didNotificationLaunchApp ?? false) {
      _tapped(launch!.notificationResponse);
    }
  }

  /// The question of Android pauses the app. Without this, a "no" would bring
  /// the same question again at once.
  bool _askedAndroid = false;

  /// On Android the question comes together with the permanent notification.
  /// The demo has none, so it asks here.
  @override
  Future<void> askPermission({bool demo = false}) async {
    if (Platform.isAndroid) {
      if (!demo || _askedAndroid) return;
      _askedAndroid = true;
      await _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >()
          ?.requestNotificationsPermission();
      return;
    }
    await _plugin
        .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin
        >()
        ?.requestPermissions(alert: true, sound: true);
  }

  @override
  Future<void> show({
    required String talk,
    required String title,
    required List<String> lines,
  }) async {
    final t = _texts;
    final now = DateTime.now();
    final last = _lastSound[talk];
    final quiet = last != null && now.difference(last) < _pause;
    if (!quiet) _lastSound[talk] = now;
    final more = lines.length - 1;
    await _plugin.show(
      id: idOf(talk),
      title: title.isEmpty ? t.standardChannel : title,
      body: more == 0 ? lines.last : '${lines.last}\n${t.notifyMore(more)}',
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          'messages',
          t.notifyChannel,
          importance: Importance.high,
          priority: Priority.high,
          category: AndroidNotificationCategory.message,
          number: lines.length,
          silent: quiet,
          styleInformation: more == 0
              ? BigTextStyleInformation(lines.last)
              : InboxStyleInformation([
                  for (final l in lines.reversed.take(_maxLines)) l,
                ], summaryText: t.unread(lines.length)),
        ),
        iOS: DarwinNotificationDetails(
          threadIdentifier: talk,
          presentSound: !quiet,
        ),
      ),
      payload: talk,
    );
  }

  @override
  Future<void> remove(String talk) => _plugin.cancel(id: idOf(talk));
}
