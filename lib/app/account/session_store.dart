import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Where the login is kept. One text, so that it is never half written.
abstract interface class SessionStore {
  Future<String?> read();

  /// With [fresh], after signing in, what is there may be thrown away if the
  /// phone can no longer write to it.
  Future<void> write(String text, {bool fresh = false});
  Future<void> clear();
}

/// The protected storage of the phone: Keychain and Android Keystore.
class PhoneSessionStore implements SessionStore {
  const PhoneSessionStore();

  static const _key = 'account';
  static const _storage = FlutterSecureStorage(
    // Only on this phone and never in a backup: two phones with the same login
    // would sign each other out. Also readable while the phone is locked,
    // because the system may start the app then.
    iOptions: IOSOptions(
      accessibility: KeychainAccessibility.first_unlock_this_device,
    ),
    // By default, everything is deleted if it cannot be read once.
    // For backups see res/xml/data_extraction_rules.xml.
    aOptions: AndroidOptions(resetOnError: false),
  );

  @override
  Future<String?> read() => _storage.read(key: _key);

  @override
  Future<void> write(String text, {bool fresh = false}) async {
    try {
      await _storage.write(key: _key, value: text);
    } catch (_) {
      if (!fresh) rethrow;
      await _storage.deleteAll();
      await _storage.write(key: _key, value: text);
    }
  }

  @override
  Future<void> clear() => _storage.delete(key: _key);
}
