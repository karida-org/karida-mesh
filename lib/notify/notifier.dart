/// Tells the user about new messages while the app is not on the screen.
abstract interface class Notifier {
  Future<void> start(void Function(String talk) onTap);

  /// Looks whether a tap opened the current screen, and reports it.
  Future<void> checkLaunch();

  /// [demo]: there is no permanent notification, which asks on Android.
  Future<void> askPermission({bool demo = false});

  /// One notification for each conversation. The next one replaces it.
  /// [lines] are the new messages, the newest last.
  Future<void> show({
    required String talk,
    required String title,
    required List<String> lines,
  });
  Future<void> remove(String talk);
}

class NoNotifier implements Notifier {
  const NoNotifier();
  @override
  Future<void> start(void Function(String talk) onTap) async {}
  @override
  Future<void> checkLaunch() async {}
  @override
  Future<void> askPermission({bool demo = false}) async {}
  @override
  Future<void> show({
    required String talk,
    required String title,
    required List<String> lines,
  }) async {}
  @override
  Future<void> remove(String talk) async {}
}
