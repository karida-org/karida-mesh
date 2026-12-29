import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ja.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of L10n
/// returned by `L10n.of(context)`.
///
/// Applications need to include `L10n.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: L10n.localizationsDelegates,
///   supportedLocales: L10n.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the L10n.supportedLocales
/// property.
abstract class L10n {
  L10n(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static L10n of(BuildContext context) {
    return Localizations.of<L10n>(context, L10n)!;
  }

  static const LocalizationsDelegate<L10n> delegate = _L10nDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('ja'),
  ];

  /// No description provided for @tabMessages.
  ///
  /// In en, this message translates to:
  /// **'Messages'**
  String get tabMessages;

  /// No description provided for @tabTeam.
  ///
  /// In en, this message translates to:
  /// **'Team'**
  String get tabTeam;

  /// No description provided for @tabDevices.
  ///
  /// In en, this message translates to:
  /// **'Devices'**
  String get tabDevices;

  /// No description provided for @linkNone.
  ///
  /// In en, this message translates to:
  /// **'No device yet'**
  String get linkNone;

  /// No description provided for @linkOff.
  ///
  /// In en, this message translates to:
  /// **'Not connected'**
  String get linkOff;

  /// No description provided for @linkConnecting.
  ///
  /// In en, this message translates to:
  /// **'Connecting'**
  String get linkConnecting;

  /// No description provided for @linkReading.
  ///
  /// In en, this message translates to:
  /// **'Reading the device'**
  String get linkReading;

  /// No description provided for @linkReady.
  ///
  /// In en, this message translates to:
  /// **'Connected to your device'**
  String get linkReady;

  /// No description provided for @linkWaiting.
  ///
  /// In en, this message translates to:
  /// **'Out of reach, connects again by itself'**
  String get linkWaiting;

  /// No description provided for @linkFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not connect'**
  String get linkFailed;

  /// No description provided for @battery.
  ///
  /// In en, this message translates to:
  /// **'Battery {level}%'**
  String battery(int level);

  /// No description provided for @batteryPlugged.
  ///
  /// In en, this message translates to:
  /// **'Charging'**
  String get batteryPlugged;

  /// No description provided for @teamEverybody.
  ///
  /// In en, this message translates to:
  /// **'Whole team'**
  String get teamEverybody;

  /// No description provided for @toOnePerson.
  ///
  /// In en, this message translates to:
  /// **'One person'**
  String get toOnePerson;

  /// No description provided for @standardChannel.
  ///
  /// In en, this message translates to:
  /// **'Public channel'**
  String get standardChannel;

  /// No description provided for @standardChannelNote.
  ///
  /// In en, this message translates to:
  /// **'Everybody nearby with a Meshtastic device can read this.'**
  String get standardChannelNote;

  /// No description provided for @quickOk.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get quickOk;

  /// No description provided for @quickArrived.
  ///
  /// In en, this message translates to:
  /// **'I have arrived'**
  String get quickArrived;

  /// No description provided for @quickBreak.
  ///
  /// In en, this message translates to:
  /// **'Taking a break'**
  String get quickBreak;

  /// No description provided for @writeMessage.
  ///
  /// In en, this message translates to:
  /// **'Write a message'**
  String get writeMessage;

  /// No description provided for @send.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get send;

  /// No description provided for @noEmergency.
  ///
  /// In en, this message translates to:
  /// **'This app cannot call the police, fire or ambulance.'**
  String get noEmergency;

  /// No description provided for @tooLong.
  ///
  /// In en, this message translates to:
  /// **'Too long for one message'**
  String get tooLong;

  /// No description provided for @connectToSend.
  ///
  /// In en, this message translates to:
  /// **'Connect your device to send.'**
  String get connectToSend;

  /// No description provided for @notSetUp.
  ///
  /// In en, this message translates to:
  /// **'This device is not set up for sending yet.'**
  String get notSetUp;

  /// No description provided for @noMessages.
  ///
  /// In en, this message translates to:
  /// **'No messages yet'**
  String get noMessages;

  /// No description provided for @dSending.
  ///
  /// In en, this message translates to:
  /// **'Sending'**
  String get dSending;

  /// No description provided for @dSent.
  ///
  /// In en, this message translates to:
  /// **'Sent'**
  String get dSent;

  /// No description provided for @dPassedOn.
  ///
  /// In en, this message translates to:
  /// **'Another device passed it on'**
  String get dPassedOn;

  /// No description provided for @dReceived.
  ///
  /// In en, this message translates to:
  /// **'Their device received it'**
  String get dReceived;

  /// No description provided for @dFailedTeam.
  ///
  /// In en, this message translates to:
  /// **'No other device was heard'**
  String get dFailedTeam;

  /// No description provided for @dFailedPerson.
  ///
  /// In en, this message translates to:
  /// **'No confirmation'**
  String get dFailedPerson;

  /// No description provided for @sendAgain.
  ///
  /// In en, this message translates to:
  /// **'Send again'**
  String get sendAgain;

  /// No description provided for @people.
  ///
  /// In en, this message translates to:
  /// **'Heard by your device'**
  String get people;

  /// No description provided for @noPeople.
  ///
  /// In en, this message translates to:
  /// **'Nobody heard yet'**
  String get noPeople;

  /// No description provided for @justNow.
  ///
  /// In en, this message translates to:
  /// **'Heard just now'**
  String get justNow;

  /// No description provided for @minutesAgo.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, one{Heard 1 minute ago} other{Heard {n} minutes ago}}'**
  String minutesAgo(int n);

  /// No description provided for @hoursAgo.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, one{Heard 1 hour ago} other{Heard {n} hours ago}}'**
  String hoursAgo(int n);

  /// No description provided for @daysAgo.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, one{Heard 1 day ago} other{Heard {n} days ago}}'**
  String daysAgo(int n);

  /// No description provided for @neverHeard.
  ///
  /// In en, this message translates to:
  /// **'Time unknown'**
  String get neverHeard;

  /// No description provided for @noKeyTitle.
  ///
  /// In en, this message translates to:
  /// **'Not possible yet'**
  String get noKeyTitle;

  /// No description provided for @noKey.
  ///
  /// In en, this message translates to:
  /// **'Your device does not have the key of {name} yet. Without it, others could read the message. It usually arrives by itself after a while.'**
  String noKey(String name);

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @myDevices.
  ///
  /// In en, this message translates to:
  /// **'My devices'**
  String get myDevices;

  /// No description provided for @addDevice.
  ///
  /// In en, this message translates to:
  /// **'Add a device'**
  String get addDevice;

  /// No description provided for @connect.
  ///
  /// In en, this message translates to:
  /// **'Connect'**
  String get connect;

  /// No description provided for @disconnect.
  ///
  /// In en, this message translates to:
  /// **'Disconnect'**
  String get disconnect;

  /// No description provided for @connectedNow.
  ///
  /// In en, this message translates to:
  /// **'Connected'**
  String get connectedNow;

  /// No description provided for @model.
  ///
  /// In en, this message translates to:
  /// **'Model'**
  String get model;

  /// No description provided for @firmware.
  ///
  /// In en, this message translates to:
  /// **'Firmware'**
  String get firmware;

  /// No description provided for @region.
  ///
  /// In en, this message translates to:
  /// **'Region'**
  String get region;

  /// No description provided for @radio.
  ///
  /// In en, this message translates to:
  /// **'Radio setting'**
  String get radio;

  /// No description provided for @regionJp.
  ///
  /// In en, this message translates to:
  /// **'Japan'**
  String get regionJp;

  /// No description provided for @slot.
  ///
  /// In en, this message translates to:
  /// **'{preset}, slot {slot}'**
  String slot(String preset, int slot);

  /// No description provided for @noDevicesTitle.
  ///
  /// In en, this message translates to:
  /// **'Connect your device'**
  String get noDevicesTitle;

  /// No description provided for @noDevices.
  ///
  /// In en, this message translates to:
  /// **'Turn on your T1000-E and keep it near the phone.'**
  String get noDevices;

  /// No description provided for @findDevice.
  ///
  /// In en, this message translates to:
  /// **'Find a device'**
  String get findDevice;

  /// No description provided for @found.
  ///
  /// In en, this message translates to:
  /// **'Devices found'**
  String get found;

  /// No description provided for @searching.
  ///
  /// In en, this message translates to:
  /// **'Searching'**
  String get searching;

  /// No description provided for @veryNear.
  ///
  /// In en, this message translates to:
  /// **'Very near'**
  String get veryNear;

  /// No description provided for @near.
  ///
  /// In en, this message translates to:
  /// **'Near'**
  String get near;

  /// No description provided for @far.
  ///
  /// In en, this message translates to:
  /// **'A little away'**
  String get far;

  /// No description provided for @pinHelp.
  ///
  /// In en, this message translates to:
  /// **'If you are asked for a number, enter these 6 digits (unless you changed them):'**
  String get pinHelp;

  /// No description provided for @otherApp.
  ///
  /// In en, this message translates to:
  /// **'Not in the list? Disconnect it in other apps first. A device talks to only one app at a time.'**
  String get otherApp;

  /// No description provided for @btProblem.
  ///
  /// In en, this message translates to:
  /// **'Bluetooth is off, or this app may not use it. Please check the settings of the phone.'**
  String get btProblem;

  /// No description provided for @pairingFailed.
  ///
  /// In en, this message translates to:
  /// **'The number was not accepted. Please try again.'**
  String get pairingFailed;

  /// No description provided for @connectFailed.
  ///
  /// In en, this message translates to:
  /// **'The device did not answer. Is it on and near?'**
  String get connectFailed;

  /// No description provided for @notifyChannel.
  ///
  /// In en, this message translates to:
  /// **'New messages'**
  String get notifyChannel;

  /// No description provided for @notifyMore.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, one{1 more new message} other{{n} more new messages}}'**
  String notifyMore(int n);

  /// No description provided for @unread.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, one{1 new message} other{{n} new messages}}'**
  String unread(int n);

  /// No description provided for @noKeyNow.
  ///
  /// In en, this message translates to:
  /// **'You cannot write to this person now: your device does not have their key.'**
  String get noKeyNow;
}

class _L10nDelegate extends LocalizationsDelegate<L10n> {
  const _L10nDelegate();

  @override
  Future<L10n> load(Locale locale) {
    return SynchronousFuture<L10n>(lookupL10n(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'ja'].contains(locale.languageCode);

  @override
  bool shouldReload(_L10nDelegate old) => false;
}

L10n lookupL10n(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return L10nEn();
    case 'ja':
      return L10nJa();
  }

  throw FlutterError(
    'L10n.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
