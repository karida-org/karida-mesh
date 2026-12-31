import 'package:flutter/services.dart';

/// The few things only the phone itself can do.
abstract final class Phone {
  static const _channel = MethodChannel('mesh/phone');

  static Future<Map<String, Object?>> info() async {
    try {
      return await _channel.invokeMapMethod<String, Object?>('info') ??
          const {};
    } on MissingPluginException {
      return const {};
    }
  }

  /// Android only: true once after a screen was created.
  static Future<bool> isNewScreen() async {
    try {
      return await _channel.invokeMethod<bool>('isNewScreen') ?? false;
    } on MissingPluginException {
      return false;
    }
  }

  /// Calls [arrived] when somebody tapped an invitation. It waits on the phone
  /// until [takeLink] gets it.
  static void onLink(void Function() arrived) =>
      _channel.setMethodCallHandler((call) async {
        if (call.method == 'linkArrived') arrived();
      });

  /// The address of the tapped invitation, only once.
  static Future<String?> takeLink() async {
    try {
      return await _channel.invokeMethod<String>('takeLink');
    } on MissingPluginException {
      return null;
    }
  }

  /// Whether the app may use the camera. With [ask] the user is asked if that
  /// is still open.
  static Future<bool> camera({required bool ask}) async {
    try {
      return await _channel.invokeMethod<bool>('camera', ask) ?? false;
    } on MissingPluginException {
      return false;
    }
  }

  /// Whether the map may show where the phone is: "granted", "denied" or "off"
  /// for the whole phone. With [ask] the user is asked if that is still open.
  static Future<String> location({required bool ask}) async {
    try {
      return await _channel.invokeMethod<String>('location', ask) ?? 'denied';
    } on MissingPluginException {
      return 'denied';
    }
  }

  /// The page of this app in the settings of the phone.
  static Future<void> openSettings() async {
    try {
      await _channel.invokeMethod<void>('openSettings');
    } on MissingPluginException {
      return;
    }
  }

  /// iPhone only: saved maps are large and can be loaded again.
  static Future<void> keepMapsOutOfBackup() async {
    try {
      await _channel.invokeMethod<void>('keepMapsOutOfBackup');
    } catch (_) {
      return; // Only the backup gets larger.
    }
  }

  /// Android only: the permanent notification. Returns the reason if refused.
  static Future<String?> keepAlive({required bool on}) async {
    try {
      return await _channel.invokeMethod<String>('keepAlive', on);
    } on MissingPluginException {
      return null;
    }
  }
}
