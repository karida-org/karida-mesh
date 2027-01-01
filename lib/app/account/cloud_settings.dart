import 'dart:convert';

/// Which Karida Cloud the app signs in to. Comes from the build, see README.
class CloudSettings {
  const CloudSettings({
    required this.url,
    required this.key,
    required this.site,
    this.backup = false,
  });

  /// The server for accounts, without a slash at the end.
  final String url;

  /// The publishable key. It is not a secret.
  final String key;

  /// The website, for the link that is also in the email.
  final String site;

  /// Saving waypoints and tracks there. Only in builds that ask for it: the
  /// server and the privacy policy have to be ready first.
  final bool backup;

  String get confirmPage => '$site/confirm';

  /// The public page that explains how to delete the account and leads to the
  /// button. A link to the button itself gets lost if the email with the code
  /// is opened in another browser.
  Uri get deletePage => Uri.parse('$site/delete-account');

  static const _url = String.fromEnvironment('CLOUD_URL');
  static const _key = String.fromEnvironment('CLOUD_KEY');
  static const _site = String.fromEnvironment('CLOUD_SITE');
  static const _backup = bool.fromEnvironment('CLOUD_BACKUP');

  /// Null if the build has no settings. Then the app shows no account.
  static CloudSettings? fromBuild() =>
      check(_url, _key, _site, backup: _backup);

  static CloudSettings? check(
    String url,
    String key,
    String site, {
    bool backup = false,
  }) {
    if (url.isEmpty && key.isEmpty && site.isEmpty) return null;
    if (url.isEmpty || key.isEmpty || site.isEmpty) {
      throw ArgumentError('CLOUD_URL, CLOUD_KEY and CLOUD_SITE go together.');
    }
    if (isSecret(key)) {
      throw ArgumentError('CLOUD_KEY is a secret key. Never put it in an app.');
    }
    return CloudSettings(
      url: _trim(url),
      key: key,
      site: _trim(site),
      backup: backup,
    );
  }

  static String _trim(String s) =>
      s.endsWith('/') ? s.substring(0, s.length - 1) : s;

  /// A secret key can read and change everything of everybody.
  static bool isSecret(String key) {
    if (key.startsWith('sb_secret_')) return true;
    final parts = key.split('.');
    if (parts.length != 3) return false;
    try {
      final body = jsonDecode(
        utf8.decode(base64Url.decode(base64Url.normalize(parts[1]))),
      );
      return body is! Map || body['role'] != 'anon';
    } on FormatException {
      return true;
    }
  }
}
