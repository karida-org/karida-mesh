// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class L10nEn extends L10n {
  L10nEn([String locale = 'en']) : super(locale);

  @override
  String get tabMessages => 'Messages';

  @override
  String get tabTeam => 'Team';

  @override
  String get tabDevices => 'Devices';

  @override
  String get linkNone => 'No device yet';

  @override
  String get linkOff => 'Not connected';

  @override
  String get linkConnecting => 'Connecting';

  @override
  String get linkReading => 'Reading the device';

  @override
  String get linkReady => 'Connected to your device';

  @override
  String get linkWaiting => 'Out of reach, connects again by itself';

  @override
  String get linkFailed => 'Could not connect';

  @override
  String battery(int level) {
    return 'Battery $level%';
  }

  @override
  String get batteryPlugged => 'Charging';

  @override
  String get teamEverybody => 'Whole team';

  @override
  String get toOnePerson => 'One person';

  @override
  String get standardChannel => 'Public channel';

  @override
  String get standardChannelNote =>
      'Everybody nearby with a Meshtastic device can read this.';

  @override
  String get quickOk => 'OK';

  @override
  String get quickArrived => 'I have arrived';

  @override
  String get quickBreak => 'Taking a break';

  @override
  String get writeMessage => 'Write a message';

  @override
  String get send => 'Send';

  @override
  String get noEmergency =>
      'This app cannot call the police, fire or ambulance.';

  @override
  String get tooLong => 'Too long for one message';

  @override
  String get connectToSend => 'Connect your device to send.';

  @override
  String get notSetUp => 'This device is not set up for sending yet.';

  @override
  String get noMessages => 'No messages yet';

  @override
  String get dSending => 'Sending';

  @override
  String get dSent => 'Sent';

  @override
  String get dPassedOn => 'Another device passed it on';

  @override
  String get dReceived => 'Their device received it';

  @override
  String get dFailedTeam => 'No other device was heard';

  @override
  String get dFailedPerson => 'No confirmation';

  @override
  String get sendAgain => 'Send again';

  @override
  String get people => 'Heard by your device';

  @override
  String get noPeople => 'Nobody heard yet';

  @override
  String get justNow => 'Heard just now';

  @override
  String minutesAgo(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Heard $n minutes ago',
      one: 'Heard 1 minute ago',
    );
    return '$_temp0';
  }

  @override
  String hoursAgo(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Heard $n hours ago',
      one: 'Heard 1 hour ago',
    );
    return '$_temp0';
  }

  @override
  String daysAgo(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Heard $n days ago',
      one: 'Heard 1 day ago',
    );
    return '$_temp0';
  }

  @override
  String get neverHeard => 'Time unknown';

  @override
  String get noKeyTitle => 'Not possible yet';

  @override
  String noKey(String name) {
    return 'Your device does not have the key of $name yet. Without it, others could read the message. It usually arrives by itself after a while.';
  }

  @override
  String get close => 'Close';

  @override
  String get myDevices => 'My devices';

  @override
  String get addDevice => 'Add a device';

  @override
  String get connect => 'Connect';

  @override
  String get disconnect => 'Disconnect';

  @override
  String get connectedNow => 'Connected';

  @override
  String get model => 'Model';

  @override
  String get firmware => 'Firmware';

  @override
  String get region => 'Region';

  @override
  String get radio => 'Radio setting';

  @override
  String get regionJp => 'Japan';

  @override
  String slot(String preset, int slot) {
    return '$preset, slot $slot';
  }

  @override
  String get noDevicesTitle => 'Connect your device';

  @override
  String get noDevices => 'Turn on your T1000-E and keep it near the phone.';

  @override
  String get findDevice => 'Find a device';

  @override
  String get found => 'Devices found';

  @override
  String get searching => 'Searching';

  @override
  String get veryNear => 'Very near';

  @override
  String get near => 'Near';

  @override
  String get far => 'A little away';

  @override
  String get pinHelp =>
      'If you are asked for a number, enter these 6 digits (unless you changed them):';

  @override
  String get otherApp =>
      'Not in the list? Disconnect it in other apps first. A device talks to only one app at a time.';

  @override
  String get btProblem =>
      'Bluetooth is off, or this app may not use it. Please check the settings of the phone.';

  @override
  String get pairingFailed => 'The number was not accepted. Please try again.';

  @override
  String get connectFailed => 'The device did not answer. Is it on and near?';

  @override
  String get notifyChannel => 'New messages';

  @override
  String notifyMore(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n more new messages',
      one: '1 more new message',
    );
    return '$_temp0';
  }

  @override
  String unread(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n new messages',
      one: '1 new message',
    );
    return '$_temp0';
  }

  @override
  String get noKeyNow =>
      'You cannot write to this person now: your device does not have their key.';
}
