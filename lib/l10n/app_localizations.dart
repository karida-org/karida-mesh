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
  /// **'not connected'**
  String get linkOff;

  /// No description provided for @linkConnecting.
  ///
  /// In en, this message translates to:
  /// **'connecting'**
  String get linkConnecting;

  /// No description provided for @linkReading.
  ///
  /// In en, this message translates to:
  /// **'reading its settings'**
  String get linkReading;

  /// No description provided for @linkReady.
  ///
  /// In en, this message translates to:
  /// **'connected'**
  String get linkReady;

  /// No description provided for @linkWaiting.
  ///
  /// In en, this message translates to:
  /// **'out of reach, connects again by itself'**
  String get linkWaiting;

  /// No description provided for @linkFailed.
  ///
  /// In en, this message translates to:
  /// **'could not connect'**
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

  /// No description provided for @personMenu.
  ///
  /// In en, this message translates to:
  /// **'Report or block'**
  String get personMenu;

  /// No description provided for @block.
  ///
  /// In en, this message translates to:
  /// **'Block'**
  String get block;

  /// No description provided for @blockPerson.
  ///
  /// In en, this message translates to:
  /// **'Block this person'**
  String get blockPerson;

  /// No description provided for @blockAsk.
  ///
  /// In en, this message translates to:
  /// **'Block {name}?'**
  String blockAsk(String name);

  /// No description provided for @blockWhat.
  ///
  /// In en, this message translates to:
  /// **'You no longer see messages from this person and get no notifications for them. The person is not told, and stays on your map. You can undo this in the \"Team\" tab.'**
  String get blockWhat;

  /// No description provided for @blockLimit.
  ///
  /// In en, this message translates to:
  /// **'Blocking works only in this app on your phone. If the person uses another device, you have to block that one too. A blocked person stays in the team: their device still receives what you write to the team, and your position if your device shares it. To leave somebody out for good, create a new team and invite only the others.'**
  String get blockLimit;

  /// No description provided for @blockedTag.
  ///
  /// In en, this message translates to:
  /// **'Blocked'**
  String get blockedTag;

  /// No description provided for @blockedNote.
  ///
  /// In en, this message translates to:
  /// **'You have blocked this person. Their messages are hidden.'**
  String get blockedNote;

  /// No description provided for @unblock.
  ///
  /// In en, this message translates to:
  /// **'Unblock'**
  String get unblock;

  /// No description provided for @blockedPeople.
  ///
  /// In en, this message translates to:
  /// **'Blocked people'**
  String get blockedPeople;

  /// No description provided for @nobodyBlocked.
  ///
  /// In en, this message translates to:
  /// **'Nobody is blocked.'**
  String get nobodyBlocked;

  /// No description provided for @reportMessage.
  ///
  /// In en, this message translates to:
  /// **'Report this message'**
  String get reportMessage;

  /// No description provided for @reportPerson.
  ///
  /// In en, this message translates to:
  /// **'Report this person'**
  String get reportPerson;

  /// No description provided for @reportTitle.
  ///
  /// In en, this message translates to:
  /// **'Report to Karida'**
  String get reportTitle;

  /// No description provided for @reportWhat.
  ///
  /// In en, this message translates to:
  /// **'Your email app opens with a prepared email to {address}. It holds the name of the person, the message and its time if you chose one, and the version of the app. You can change it, and it is sent only when you send it yourself.'**
  String reportWhat(String address);

  /// No description provided for @reportLimit.
  ///
  /// In en, this message translates to:
  /// **'Karida has no copy of your messages, and cannot delete them or remove anybody from a team. If you do not want to see messages from this person, block them.'**
  String get reportLimit;

  /// No description provided for @reportDanger.
  ///
  /// In en, this message translates to:
  /// **'If somebody is in danger, call the police.'**
  String get reportDanger;

  /// No description provided for @reportWrite.
  ///
  /// In en, this message translates to:
  /// **'Write email'**
  String get reportWrite;

  /// No description provided for @reportSubject.
  ///
  /// In en, this message translates to:
  /// **'Karida Mesh: report'**
  String get reportSubject;

  /// No description provided for @reportQuestion.
  ///
  /// In en, this message translates to:
  /// **'What happened?'**
  String get reportQuestion;

  /// No description provided for @reportName.
  ///
  /// In en, this message translates to:
  /// **'Person: {name}'**
  String reportName(String name);

  /// No description provided for @reportNoName.
  ///
  /// In en, this message translates to:
  /// **'name not known'**
  String get reportNoName;

  /// No description provided for @reportText.
  ///
  /// In en, this message translates to:
  /// **'Message: {text}'**
  String reportText(String text);

  /// No description provided for @reportTime.
  ///
  /// In en, this message translates to:
  /// **'Time: {time}'**
  String reportTime(String time);

  /// No description provided for @noEmailApp.
  ///
  /// In en, this message translates to:
  /// **'No email app found'**
  String get noEmailApp;

  /// No description provided for @noEmailAppNote.
  ///
  /// In en, this message translates to:
  /// **'Please send this text to {address}, for example from a computer.'**
  String noEmailAppNote(String address);

  /// No description provided for @copyText.
  ///
  /// In en, this message translates to:
  /// **'Copy text'**
  String get copyText;

  /// No description provided for @rulesTitle.
  ///
  /// In en, this message translates to:
  /// **'Rules for messages'**
  String get rulesTitle;

  /// No description provided for @rulesIntro.
  ///
  /// In en, this message translates to:
  /// **'Please treat each other well. These are not allowed:'**
  String get rulesIntro;

  /// No description provided for @ruleThreats.
  ///
  /// In en, this message translates to:
  /// **'Threats, harassment, bullying and hate'**
  String get ruleThreats;

  /// No description provided for @ruleSexual.
  ///
  /// In en, this message translates to:
  /// **'Sexual content, and anything that harms children'**
  String get ruleSexual;

  /// No description provided for @ruleIllegal.
  ///
  /// In en, this message translates to:
  /// **'Anything against the law'**
  String get ruleIllegal;

  /// No description provided for @rulePrivate.
  ///
  /// In en, this message translates to:
  /// **'Private details of other people without their consent'**
  String get rulePrivate;

  /// No description provided for @rulesHelp.
  ///
  /// In en, this message translates to:
  /// **'With the button next to a message you can report it to Karida or block the person.'**
  String get rulesHelp;

  /// No description provided for @rulesAgree.
  ///
  /// In en, this message translates to:
  /// **'Agree and send'**
  String get rulesAgree;

  /// No description provided for @contact.
  ///
  /// In en, this message translates to:
  /// **'Contact'**
  String get contact;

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

  /// No description provided for @connectNamed.
  ///
  /// In en, this message translates to:
  /// **'Connect {name}'**
  String connectNamed(String name);

  /// No description provided for @connectedNow.
  ///
  /// In en, this message translates to:
  /// **'Connected'**
  String get connectedNow;

  /// No description provided for @batteryName.
  ///
  /// In en, this message translates to:
  /// **'Battery'**
  String get batteryName;

  /// No description provided for @allDetails.
  ///
  /// In en, this message translates to:
  /// **'All details'**
  String get allDetails;

  /// No description provided for @otherDevice.
  ///
  /// In en, this message translates to:
  /// **'Other device'**
  String get otherDevice;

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

  /// No description provided for @joinTeam.
  ///
  /// In en, this message translates to:
  /// **'Join a team'**
  String get joinTeam;

  /// No description provided for @invite.
  ///
  /// In en, this message translates to:
  /// **'Invite'**
  String get invite;

  /// No description provided for @joinHint.
  ///
  /// In en, this message translates to:
  /// **'Scan the QR code of the invitation, or paste the link.'**
  String get joinHint;

  /// No description provided for @noCamera.
  ///
  /// In en, this message translates to:
  /// **'The camera is not available. You can paste the link instead.'**
  String get noCamera;

  /// No description provided for @cameraRefused.
  ///
  /// In en, this message translates to:
  /// **'The app may not use the camera. You can allow it in the settings of your phone, or paste the link.'**
  String get cameraRefused;

  /// No description provided for @pasteLink.
  ///
  /// In en, this message translates to:
  /// **'Paste link'**
  String get pasteLink;

  /// No description provided for @nothingToPaste.
  ///
  /// In en, this message translates to:
  /// **'There is no invitation in the clipboard. Copy the link first.'**
  String get nothingToPaste;

  /// No description provided for @notAnInvitation.
  ///
  /// In en, this message translates to:
  /// **'This is not an invitation to a team.'**
  String get notAnInvitation;

  /// No description provided for @linkDamaged.
  ///
  /// In en, this message translates to:
  /// **'This invitation is damaged. Ask for a new one.'**
  String get linkDamaged;

  /// No description provided for @otherCountry.
  ///
  /// In en, this message translates to:
  /// **'This invitation has radio settings for another country. This app only sets up devices for Japan, so nothing was changed.'**
  String get otherCountry;

  /// No description provided for @unusualRadio.
  ///
  /// In en, this message translates to:
  /// **'This invitation has radio settings this app does not support. Nothing was changed.'**
  String get unusualRadio;

  /// No description provided for @deviceNeeded.
  ///
  /// In en, this message translates to:
  /// **'Connect your device first.'**
  String get deviceNeeded;

  /// No description provided for @joinQuestion.
  ///
  /// In en, this message translates to:
  /// **'Join \"{team}\"?'**
  String joinQuestion(String team);

  /// No description provided for @useQuestion.
  ///
  /// In en, this message translates to:
  /// **'Switch to \"{team}\"?'**
  String useQuestion(String team);

  /// No description provided for @alreadyIn.
  ///
  /// In en, this message translates to:
  /// **'Your device is already set to \"{team}\".'**
  String alreadyIn(String team);

  /// No description provided for @staysOn.
  ///
  /// In en, this message translates to:
  /// **'Stays on your device: {names}. This app shows and announces only messages of the team in use.'**
  String staysOn(String names);

  /// No description provided for @goesAway.
  ///
  /// In en, this message translates to:
  /// **'Will be removed from your device: {names}. To get back in later, you need a new invitation.'**
  String goesAway(String names);

  /// No description provided for @radioChanges.
  ///
  /// In en, this message translates to:
  /// **'The radio setting changes to {radio}. You will no longer hear people who use the old setting.'**
  String radioChanges(String radio);

  /// No description provided for @positionExact.
  ///
  /// In en, this message translates to:
  /// **'Your exact position is sent to: {team}'**
  String positionExact(String team);

  /// No description provided for @positionRough.
  ///
  /// In en, this message translates to:
  /// **'Your position is sent to {team}, accurate to about {distance}.'**
  String positionRough(String team, String distance);

  /// No description provided for @positionNone.
  ///
  /// In en, this message translates to:
  /// **'Your position is not sent to any team.'**
  String get positionNone;

  /// No description provided for @toInternet.
  ///
  /// In en, this message translates to:
  /// **'Members can pass messages and positions on to the internet: {names}'**
  String toInternet(String names);

  /// No description provided for @restartNote.
  ///
  /// In en, this message translates to:
  /// **'Your device then restarts. This takes about a minute.'**
  String get restartNote;

  /// No description provided for @join.
  ///
  /// In en, this message translates to:
  /// **'Join'**
  String get join;

  /// No description provided for @useTeam.
  ///
  /// In en, this message translates to:
  /// **'Use'**
  String get useTeam;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @noRadioYet.
  ///
  /// In en, this message translates to:
  /// **'Your device has no radio setting yet, and this invitation does not contain one. Ask for an invitation for a new device.'**
  String get noRadioYet;

  /// No description provided for @noPlace.
  ///
  /// In en, this message translates to:
  /// **'There is no room for another team on your device.'**
  String get noPlace;

  /// No description provided for @unknownRadio.
  ///
  /// In en, this message translates to:
  /// **'Your device has unusual radio settings. This app cannot tell what joining would change, so it changes nothing.'**
  String get unknownRadio;

  /// No description provided for @changing.
  ///
  /// In en, this message translates to:
  /// **'Setting up your device'**
  String get changing;

  /// No description provided for @changingNote.
  ///
  /// In en, this message translates to:
  /// **'Keep the device near your phone and leave the app open.'**
  String get changingNote;

  /// No description provided for @joined.
  ///
  /// In en, this message translates to:
  /// **'You are in \"{team}\"'**
  String joined(String team);

  /// No description provided for @joinedNote.
  ///
  /// In en, this message translates to:
  /// **'The new settings are saved on your device.'**
  String get joinedNote;

  /// No description provided for @undone.
  ///
  /// In en, this message translates to:
  /// **'The old settings are back.'**
  String get undone;

  /// No description provided for @undoneNote.
  ///
  /// In en, this message translates to:
  /// **'The app has read them back from your device.'**
  String get undoneNote;

  /// No description provided for @undo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undo;

  /// No description provided for @undoNote.
  ///
  /// In en, this message translates to:
  /// **'Undo is possible as long as this page is open.'**
  String get undoNote;

  /// No description provided for @undoRestarts.
  ///
  /// In en, this message translates to:
  /// **'Undo restarts your device, which takes about a minute.'**
  String get undoRestarts;

  /// No description provided for @writeUnchanged.
  ///
  /// In en, this message translates to:
  /// **'That did not work. Your device still has the old settings.'**
  String get writeUnchanged;

  /// No description provided for @writeUnsure.
  ///
  /// In en, this message translates to:
  /// **'The app could not confirm the change. Keep the device near your phone and try again.'**
  String get writeUnsure;

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get tryAgain;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @inviteTo.
  ///
  /// In en, this message translates to:
  /// **'Invitation to \"{team}\"'**
  String inviteTo(String team);

  /// No description provided for @inviteWarning.
  ///
  /// In en, this message translates to:
  /// **'Whoever has this code can read the messages and positions of the team. Show it only to people you want in the team.'**
  String get inviteWarning;

  /// No description provided for @inviteRadio.
  ///
  /// In en, this message translates to:
  /// **'Everybody in the team needs the same radio setting: {radio}'**
  String inviteRadio(String radio);

  /// No description provided for @forNewDevice.
  ///
  /// In en, this message translates to:
  /// **'For a new device'**
  String get forNewDevice;

  /// No description provided for @forNewDeviceNote.
  ///
  /// In en, this message translates to:
  /// **'Also sets the radio setting in the official Meshtastic app. Removes all other teams from the other device.'**
  String get forNewDeviceNote;

  /// No description provided for @whichApp.
  ///
  /// In en, this message translates to:
  /// **'Which app does the other person use?'**
  String get whichApp;

  /// No description provided for @forKaridaMesh.
  ///
  /// In en, this message translates to:
  /// **'Only the official Meshtastic app on the other phone? Then choose \"Meshtastic\".'**
  String get forKaridaMesh;

  /// No description provided for @forMeshtastic.
  ///
  /// In en, this message translates to:
  /// **'For the official Meshtastic app. This code and link also work in Karida Mesh.'**
  String get forMeshtastic;

  /// No description provided for @invitationWaits.
  ///
  /// In en, this message translates to:
  /// **'Once it is connected, this page shows what joining would change. Nothing is changed before you agree.'**
  String get invitationWaits;

  /// No description provided for @shareLink.
  ///
  /// In en, this message translates to:
  /// **'Send the link'**
  String get shareLink;

  /// No description provided for @cannotInvite.
  ///
  /// In en, this message translates to:
  /// **'The public channel needs no invitation: everybody nearby can read it.'**
  String get cannotInvite;

  /// No description provided for @qrLabel.
  ///
  /// In en, this message translates to:
  /// **'QR code of the invitation'**
  String get qrLabel;

  /// No description provided for @otherTeams.
  ///
  /// In en, this message translates to:
  /// **'Other teams on your device'**
  String get otherTeams;

  /// No description provided for @slotOnly.
  ///
  /// In en, this message translates to:
  /// **'Japan, {preset}, slot {slot}'**
  String slotOnly(String preset, int slot);

  /// No description provided for @onlyT1000.
  ///
  /// In en, this message translates to:
  /// **'This app can only change the settings of a SenseCAP T1000-E.'**
  String get onlyT1000;

  /// No description provided for @removeTeam.
  ///
  /// In en, this message translates to:
  /// **'Remove a team'**
  String get removeTeam;

  /// No description provided for @removeQuestion.
  ///
  /// In en, this message translates to:
  /// **'Remove \"{team}\"?'**
  String removeQuestion(String team);

  /// No description provided for @remove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get remove;

  /// No description provided for @removed.
  ///
  /// In en, this message translates to:
  /// **'\"{team}\" is removed'**
  String removed(String team);

  /// No description provided for @removedNote.
  ///
  /// In en, this message translates to:
  /// **'The app has checked this on your device. If the team is there again after a restart, please remove it once more.'**
  String get removedNote;

  /// No description provided for @removeNamed.
  ///
  /// In en, this message translates to:
  /// **'Remove \"{team}\"'**
  String removeNamed(String team);

  /// No description provided for @teamInUse.
  ///
  /// In en, this message translates to:
  /// **'\"{team}\" is in use now. Switch to another team first.'**
  String teamInUse(String team);

  /// No description provided for @changedElsewhere.
  ///
  /// In en, this message translates to:
  /// **'The settings of your device were also changed in another way, so undo and trying again are not possible here.'**
  String get changedElsewhere;

  /// No description provided for @teamGone.
  ///
  /// In en, this message translates to:
  /// **'\"{team}\" is not on your device any more.'**
  String teamGone(String team);

  /// No description provided for @messagesStay.
  ///
  /// In en, this message translates to:
  /// **'Its messages stay saved on this phone, but the app does not show them.'**
  String get messagesStay;

  /// No description provided for @addedToo.
  ///
  /// In en, this message translates to:
  /// **'Also added: {names}'**
  String addedToo(String names);

  /// No description provided for @publicToo.
  ///
  /// In en, this message translates to:
  /// **'Everybody nearby can read the messages of: {names}'**
  String publicToo(String names);

  /// No description provided for @startsSending.
  ///
  /// In en, this message translates to:
  /// **'Sending is switched off on your device. It will be switched on.'**
  String get startsSending;

  /// No description provided for @noRadioInLink.
  ///
  /// In en, this message translates to:
  /// **'This invitation does not say which radio setting the team uses. Your device stays on {radio}. If you cannot reach anybody, ask the team for theirs.'**
  String noRadioInLink(String radio);

  /// No description provided for @newOne.
  ///
  /// In en, this message translates to:
  /// **'{name} (new)'**
  String newOne(String name);

  /// No description provided for @oldOne.
  ///
  /// In en, this message translates to:
  /// **'{name} (already on your device)'**
  String oldOne(String name);

  /// No description provided for @unnamedTeam.
  ///
  /// In en, this message translates to:
  /// **'Team without a name'**
  String get unnamedTeam;

  /// No description provided for @createTeam.
  ///
  /// In en, this message translates to:
  /// **'Create a team'**
  String get createTeam;

  /// No description provided for @createHint.
  ///
  /// In en, this message translates to:
  /// **'Give your new team a name. After that you can invite others with a QR code or a link.'**
  String get createHint;

  /// No description provided for @teamNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Name of the team'**
  String get teamNameLabel;

  /// No description provided for @teamNameRoom.
  ///
  /// In en, this message translates to:
  /// **'Up to 11 letters or numbers. A Japanese character takes the room of 3, so 3 of them fit.'**
  String get teamNameRoom;

  /// No description provided for @teamNameUsed.
  ///
  /// In en, this message translates to:
  /// **'{used} of {max} used'**
  String teamNameUsed(int used, int max);

  /// No description provided for @teamNameTooLong.
  ///
  /// In en, this message translates to:
  /// **'This name is too long. Up to 11 letters or numbers fit, or 3 Japanese characters.'**
  String get teamNameTooLong;

  /// No description provided for @teamNameReserved.
  ///
  /// In en, this message translates to:
  /// **'The devices use this name for something else. Please choose another one.'**
  String get teamNameReserved;

  /// No description provided for @deviceOtherCountry.
  ///
  /// In en, this message translates to:
  /// **'Your device is set to another country. This app only sets up devices for Japan, so nothing was changed.'**
  String get deviceOtherCountry;

  /// No description provided for @deviceUnusualRadio.
  ///
  /// In en, this message translates to:
  /// **'Your device has radio settings this app does not support, so it cannot create a team with them. Nothing was changed.'**
  String get deviceUnusualRadio;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @createQuestion.
  ///
  /// In en, this message translates to:
  /// **'Create \"{team}\"?'**
  String createQuestion(String team);

  /// No description provided for @create.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get create;

  /// No description provided for @newKeyNote.
  ///
  /// In en, this message translates to:
  /// **'The team gets its own new key. Only people you invite can read its messages and positions.'**
  String get newKeyNote;

  /// No description provided for @radioStays.
  ///
  /// In en, this message translates to:
  /// **'The radio setting stays as it is: {radio}'**
  String radioStays(String radio);

  /// No description provided for @radioFirst.
  ///
  /// In en, this message translates to:
  /// **'Your device has no radio setting yet. It gets this one: {radio}'**
  String radioFirst(String radio);

  /// No description provided for @switchBack.
  ///
  /// In en, this message translates to:
  /// **'You can switch back at any time, on the team page.'**
  String get switchBack;

  /// No description provided for @createdNote.
  ///
  /// In en, this message translates to:
  /// **'The new team is saved on your device and in use now.'**
  String get createdNote;

  /// No description provided for @undoFailed.
  ///
  /// In en, this message translates to:
  /// **'That did not work. Your device still has the new settings.'**
  String get undoFailed;

  /// No description provided for @writePartly.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong on the way, and the change did not arrive completely. Please try again.'**
  String get writePartly;

  /// No description provided for @nowInUse.
  ///
  /// In en, this message translates to:
  /// **'Your device now uses \"{team}\".'**
  String nowInUse(String team);

  /// No description provided for @nowUnsaved.
  ///
  /// In en, this message translates to:
  /// **'Your device now uses \"{team}\", but may not have saved this. After a restart it can be different.'**
  String nowUnsaved(String team);

  /// No description provided for @nowUnknown.
  ///
  /// In en, this message translates to:
  /// **'The app is not connected to your device now, so it cannot see what is set on it.'**
  String get nowUnknown;

  /// No description provided for @tabMap.
  ///
  /// In en, this message translates to:
  /// **'Map'**
  String get tabMap;

  /// No description provided for @mapPeople.
  ///
  /// In en, this message translates to:
  /// **'No positions from others yet'**
  String get mapPeople;

  /// No description provided for @mapFailed.
  ///
  /// In en, this message translates to:
  /// **'The map cannot be loaded'**
  String get mapFailed;

  /// No description provided for @mapType.
  ///
  /// In en, this message translates to:
  /// **'Map type'**
  String get mapType;

  /// No description provided for @mapKarida.
  ///
  /// In en, this message translates to:
  /// **'Karida map'**
  String get mapKarida;

  /// No description provided for @mapPhoto.
  ///
  /// In en, this message translates to:
  /// **'Aerial photo'**
  String get mapPhoto;

  /// No description provided for @mapGsi.
  ///
  /// In en, this message translates to:
  /// **'GSI map'**
  String get mapGsi;

  /// No description provided for @photoNames.
  ///
  /// In en, this message translates to:
  /// **'Names and trails on top'**
  String get photoNames;

  /// No description provided for @photoNamesNote.
  ///
  /// In en, this message translates to:
  /// **'Also shows contour lines'**
  String get photoNamesNote;

  /// No description provided for @view3d.
  ///
  /// In en, this message translates to:
  /// **'Show in 3D'**
  String get view3d;

  /// No description provided for @view2d.
  ///
  /// In en, this message translates to:
  /// **'Show flat'**
  String get view2d;

  /// No description provided for @northUp.
  ///
  /// In en, this message translates to:
  /// **'Turn north up'**
  String get northUp;

  /// No description provided for @mapSources.
  ///
  /// In en, this message translates to:
  /// **'Map sources'**
  String get mapSources;

  /// No description provided for @creditKarida.
  ///
  /// In en, this message translates to:
  /// **'Karida Maps, © OpenStreetMap and others'**
  String get creditKarida;

  /// No description provided for @creditPhoto.
  ///
  /// In en, this message translates to:
  /// **'GSI Tiles, © OpenStreetMap and others'**
  String get creditPhoto;

  /// No description provided for @creditGsi.
  ///
  /// In en, this message translates to:
  /// **'GSI Tiles'**
  String get creditGsi;

  /// No description provided for @showOwn.
  ///
  /// In en, this message translates to:
  /// **'Show where I am'**
  String get showOwn;

  /// No description provided for @ownSearching.
  ///
  /// In en, this message translates to:
  /// **'Looking for your position. This works best with a clear view of the sky.'**
  String get ownSearching;

  /// No description provided for @ownDenied.
  ///
  /// In en, this message translates to:
  /// **'The app is not allowed to use your location. You can allow it in the settings of your phone.'**
  String get ownDenied;

  /// No description provided for @ownOff.
  ///
  /// In en, this message translates to:
  /// **'Location is switched off on your phone. Switch it on to see where you are.'**
  String get ownOff;

  /// No description provided for @openSettings.
  ///
  /// In en, this message translates to:
  /// **'Open settings'**
  String get openSettings;

  /// No description provided for @ageNow.
  ///
  /// In en, this message translates to:
  /// **'just now'**
  String get ageNow;

  /// No description provided for @ageMinutes.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, one{1 minute ago} other{{n} minutes ago}}'**
  String ageMinutes(int n);

  /// No description provided for @ageHours.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, one{1 hour ago} other{{n} hours ago}}'**
  String ageHours(int n);

  /// No description provided for @ageDays.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, one{1 day ago} other{{n} days ago}}'**
  String ageDays(int n);

  /// No description provided for @shortMinutes.
  ///
  /// In en, this message translates to:
  /// **'{n} min ago'**
  String shortMinutes(int n);

  /// No description provided for @shortHours.
  ///
  /// In en, this message translates to:
  /// **'{n} h ago'**
  String shortHours(int n);

  /// No description provided for @placeAge.
  ///
  /// In en, this message translates to:
  /// **'Position from {age}'**
  String placeAge(String age);

  /// No description provided for @placeNow.
  ///
  /// In en, this message translates to:
  /// **'Position from just now'**
  String get placeNow;

  /// No description provided for @placeNoTime.
  ///
  /// In en, this message translates to:
  /// **'Position, time unknown'**
  String get placeNoTime;

  /// No description provided for @away.
  ///
  /// In en, this message translates to:
  /// **'About {distance} {dir, select, n{north} ne{northeast} e{east} se{southeast} s{south} sw{southwest} w{west} other{northwest}} of you'**
  String away(String distance, String dir);

  /// No description provided for @nearYou.
  ///
  /// In en, this message translates to:
  /// **'This position is close to you'**
  String get nearYou;

  /// No description provided for @insideToo.
  ///
  /// In en, this message translates to:
  /// **'You are inside the circle too'**
  String get insideToo;

  /// No description provided for @roughPlace.
  ///
  /// In en, this message translates to:
  /// **'This is a rough position. {name} is somewhere inside the circle.'**
  String roughPlace(String name);

  /// No description provided for @lastHeard.
  ///
  /// In en, this message translates to:
  /// **'Last heard'**
  String get lastHeard;

  /// No description provided for @neverShort.
  ///
  /// In en, this message translates to:
  /// **'Not yet'**
  String get neverShort;

  /// No description provided for @deviceBattery.
  ///
  /// In en, this message translates to:
  /// **'Device battery'**
  String get deviceBattery;

  /// No description provided for @sendMessage.
  ///
  /// In en, this message translates to:
  /// **'Send a message'**
  String get sendMessage;

  /// No description provided for @offlineMaps.
  ///
  /// In en, this message translates to:
  /// **'Offline maps'**
  String get offlineMaps;

  /// No description provided for @offlineCount.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =0{For places without a signal} one{1 area saved} other{{n} areas saved}}'**
  String offlineCount(int n);

  /// No description provided for @saveMap.
  ///
  /// In en, this message translates to:
  /// **'Save a map'**
  String get saveMap;

  /// No description provided for @areasEmpty.
  ///
  /// In en, this message translates to:
  /// **'Save the map of an area at home. Then it works without a signal.'**
  String get areasEmpty;

  /// No description provided for @chooseArea.
  ///
  /// In en, this message translates to:
  /// **'Choose an area to save'**
  String get chooseArea;

  /// No description provided for @chooseAreaHint.
  ///
  /// In en, this message translates to:
  /// **'Move the map to fit your area in the frame.'**
  String get chooseAreaHint;

  /// No description provided for @frameSize.
  ///
  /// In en, this message translates to:
  /// **'Frame size'**
  String get frameSize;

  /// No description provided for @areaName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get areaName;

  /// No description provided for @areaDefault.
  ///
  /// In en, this message translates to:
  /// **'Area {n}'**
  String areaDefault(int n);

  /// No description provided for @aboutSize.
  ///
  /// In en, this message translates to:
  /// **'About {mb} MB'**
  String aboutSize(int mb);

  /// No description provided for @wifiTip.
  ///
  /// In en, this message translates to:
  /// **'We recommend saving over Wi-Fi.'**
  String get wifiTip;

  /// No description provided for @saveArea.
  ///
  /// In en, this message translates to:
  /// **'Save this area'**
  String get saveArea;

  /// No description provided for @saveNeedsNet.
  ///
  /// In en, this message translates to:
  /// **'You need the internet to save a map.'**
  String get saveNeedsNet;

  /// No description provided for @areaSaving.
  ///
  /// In en, this message translates to:
  /// **'Saving, {mb} of about {all} MB'**
  String areaSaving(int mb, int all);

  /// No description provided for @areaQueued.
  ///
  /// In en, this message translates to:
  /// **'Waiting for the other map'**
  String get areaQueued;

  /// No description provided for @areaSavingNote.
  ///
  /// In en, this message translates to:
  /// **'You can use other screens while saving.'**
  String get areaSavingNote;

  /// No description provided for @areaNoNet.
  ///
  /// In en, this message translates to:
  /// **'No internet. Saving goes on when it is back.'**
  String get areaNoNet;

  /// No description provided for @areaTrouble.
  ///
  /// In en, this message translates to:
  /// **'Some parts cannot be loaded right now. The app keeps trying.'**
  String get areaTrouble;

  /// No description provided for @areaFailed.
  ///
  /// In en, this message translates to:
  /// **'Saving stopped. Check the free space on your phone, then continue.'**
  String get areaFailed;

  /// No description provided for @areaReady.
  ///
  /// In en, this message translates to:
  /// **'Works without a connection'**
  String get areaReady;

  /// No description provided for @areaPartly.
  ///
  /// In en, this message translates to:
  /// **'Not completely saved yet'**
  String get areaPartly;

  /// No description provided for @areaSaved.
  ///
  /// In en, this message translates to:
  /// **'{mb} MB, saved {date}'**
  String areaSaved(int mb, String date);

  /// No description provided for @areaSize.
  ///
  /// In en, this message translates to:
  /// **'{mb} MB'**
  String areaSize(int mb);

  /// No description provided for @pauseSaving.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get pauseSaving;

  /// No description provided for @continueSaving.
  ///
  /// In en, this message translates to:
  /// **'Continue saving'**
  String get continueSaving;

  /// No description provided for @showOnMap.
  ///
  /// In en, this message translates to:
  /// **'Show on map'**
  String get showOnMap;

  /// No description provided for @deleteArea.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get deleteArea;

  /// No description provided for @deleteAreaAsk.
  ///
  /// In en, this message translates to:
  /// **'Delete \"{name}\"?'**
  String deleteAreaAsk(String name);

  /// No description provided for @deleteAreaNote.
  ///
  /// In en, this message translates to:
  /// **'This map will no longer work without a connection.'**
  String get deleteAreaNote;

  /// No description provided for @areasTotal.
  ///
  /// In en, this message translates to:
  /// **'Uses about {mb} MB on this phone'**
  String areasTotal(int mb);

  /// No description provided for @offSaved.
  ///
  /// In en, this message translates to:
  /// **'No internet. Showing your saved map.'**
  String get offSaved;

  /// No description provided for @offOther.
  ///
  /// In en, this message translates to:
  /// **'No internet. The Karida map is saved for this place.'**
  String get offOther;

  /// No description provided for @offShow.
  ///
  /// In en, this message translates to:
  /// **'Show it'**
  String get offShow;

  /// No description provided for @offBeyond.
  ///
  /// In en, this message translates to:
  /// **'No internet. The map is complete only inside your saved areas.'**
  String get offBeyond;

  /// No description provided for @offNone.
  ///
  /// In en, this message translates to:
  /// **'No internet. The map shows only what was loaded before.'**
  String get offNone;

  /// No description provided for @chooseAreaFar.
  ///
  /// In en, this message translates to:
  /// **'Zoom in to the place you want to save.'**
  String get chooseAreaFar;

  /// No description provided for @areaMissing.
  ///
  /// In en, this message translates to:
  /// **'Not complete. The map server did not give all parts. Please try again later.'**
  String get areaMissing;

  /// No description provided for @areaDeleting.
  ///
  /// In en, this message translates to:
  /// **'Deleting…'**
  String get areaDeleting;

  /// No description provided for @deleteAreaFailed.
  ///
  /// In en, this message translates to:
  /// **'This map could not be deleted. Please try again.'**
  String get deleteAreaFailed;

  /// No description provided for @areasUnknown.
  ///
  /// In en, this message translates to:
  /// **'The app cannot read the saved maps right now.'**
  String get areasUnknown;

  /// No description provided for @account.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get account;

  /// No description provided for @accountNone.
  ///
  /// In en, this message translates to:
  /// **'Not signed in'**
  String get accountNone;

  /// No description provided for @accountAgain.
  ///
  /// In en, this message translates to:
  /// **'Please sign in again'**
  String get accountAgain;

  /// No description provided for @accountIntro.
  ///
  /// In en, this message translates to:
  /// **'This is the same account as in Karida Cloud. You only need one to see your plans here: everything else in this app works without it.'**
  String get accountIntro;

  /// No description provided for @accountNoSync.
  ///
  /// In en, this message translates to:
  /// **'If you are signed in, the app loads your plans from Karida Cloud and keeps them on this phone. It does not upload anything: no messages, no positions, no teams.'**
  String get accountNoSync;

  /// No description provided for @accountEnded.
  ///
  /// In en, this message translates to:
  /// **'Your login has ended. You can go on using the app, and your messages and devices are still on this phone.'**
  String get accountEnded;

  /// No description provided for @emailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email address'**
  String get emailLabel;

  /// No description provided for @codeByEmail.
  ///
  /// In en, this message translates to:
  /// **'We send you an email with a 6 digit code. This needs the internet.'**
  String get codeByEmail;

  /// No description provided for @sendCode.
  ///
  /// In en, this message translates to:
  /// **'Send code'**
  String get sendCode;

  /// No description provided for @noAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'No account found'**
  String get noAccountTitle;

  /// No description provided for @noAccountText.
  ///
  /// In en, this message translates to:
  /// **'There is no account with the address {email}. Do you use another one in Karida Cloud, for example the address of your Google login?'**
  String noAccountText(String email);

  /// No description provided for @otherAddress.
  ///
  /// In en, this message translates to:
  /// **'Use another address'**
  String get otherAddress;

  /// No description provided for @newAccount.
  ///
  /// In en, this message translates to:
  /// **'Create a new account'**
  String get newAccount;

  /// No description provided for @terms.
  ///
  /// In en, this message translates to:
  /// **'Terms of service'**
  String get terms;

  /// No description provided for @privacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
  String get privacy;

  /// No description provided for @agreeTerms.
  ///
  /// In en, this message translates to:
  /// **'I agree to the terms of service and the privacy policy'**
  String get agreeTerms;

  /// No description provided for @createAccount.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get createAccount;

  /// No description provided for @codeSent.
  ///
  /// In en, this message translates to:
  /// **'We sent an email to {email}.'**
  String codeSent(String email);

  /// No description provided for @codeLabel.
  ///
  /// In en, this message translates to:
  /// **'Code from the email'**
  String get codeLabel;

  /// No description provided for @codeNote.
  ///
  /// In en, this message translates to:
  /// **'The code works once, for 1 hour. Do not open the link in the email: it signs you in on the website, and then the code no longer works.'**
  String get codeNote;

  /// No description provided for @newestCode.
  ///
  /// In en, this message translates to:
  /// **'Only the code in the newest email works.'**
  String get newestCode;

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signIn;

  /// No description provided for @newCode.
  ///
  /// In en, this message translates to:
  /// **'Send a new code'**
  String get newCode;

  /// No description provided for @newCodeIn.
  ///
  /// In en, this message translates to:
  /// **'Send a new code in {n} s'**
  String newCodeIn(int n);

  /// No description provided for @badEmail.
  ///
  /// In en, this message translates to:
  /// **'Please check the email address.'**
  String get badEmail;

  /// No description provided for @wrongCode.
  ///
  /// In en, this message translates to:
  /// **'This code is wrong, has expired or was already used. Check the digits, or send a new code.'**
  String get wrongCode;

  /// No description provided for @tooManyTries.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Please wait a few minutes and try again.'**
  String get tooManyTries;

  /// No description provided for @justSent.
  ///
  /// In en, this message translates to:
  /// **'This address got an email less than a minute ago. Enter the code from it, or wait a moment and send a new one.'**
  String get justSent;

  /// No description provided for @tooManyEmails.
  ///
  /// In en, this message translates to:
  /// **'Too many emails were sent. Please try again later.'**
  String get tooManyEmails;

  /// No description provided for @accountOffline.
  ///
  /// In en, this message translates to:
  /// **'Karida cannot be reached. Please check your internet connection and try again.'**
  String get accountOffline;

  /// No description provided for @accountProblem.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again later.'**
  String get accountProblem;

  /// No description provided for @signedInAs.
  ///
  /// In en, this message translates to:
  /// **'Signed in as'**
  String get signedInAs;

  /// No description provided for @staysSignedIn.
  ///
  /// In en, this message translates to:
  /// **'You stay signed in when there is no internet.'**
  String get staysSignedIn;

  /// No description provided for @setupOpen.
  ///
  /// In en, this message translates to:
  /// **'We could not check your account yet. This needs the internet. An account you have just created is deleted if this does not work within 24 hours.'**
  String get setupOpen;

  /// No description provided for @setupShort.
  ///
  /// In en, this message translates to:
  /// **'Please check your account'**
  String get setupShort;

  /// No description provided for @staySignedOut.
  ///
  /// In en, this message translates to:
  /// **'Stay signed out'**
  String get staySignedOut;

  /// No description provided for @setupTerms.
  ///
  /// In en, this message translates to:
  /// **'To complete your account, please accept the terms.'**
  String get setupTerms;

  /// No description provided for @acceptTerms.
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get acceptTerms;

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOut;

  /// No description provided for @deleteAccount.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get deleteAccount;

  /// No description provided for @deleteAccountQuestion.
  ///
  /// In en, this message translates to:
  /// **'Delete your Karida account?'**
  String get deleteAccountQuestion;

  /// No description provided for @deleteAccountWhat.
  ///
  /// In en, this message translates to:
  /// **'You delete it on the website of Karida Cloud. This removes the account and everything stored there for good: your devices, their positions, and organizations in which you are the only member, with their devices. Some records are kept, for example of orders. The website lists them. Messages and devices in this app stay on this phone.'**
  String get deleteAccountWhat;

  /// No description provided for @deleteAccountOpen.
  ///
  /// In en, this message translates to:
  /// **'Open website'**
  String get deleteAccountOpen;

  /// No description provided for @signOutQuestion.
  ///
  /// In en, this message translates to:
  /// **'Sign out on this phone?'**
  String get signOutQuestion;

  /// No description provided for @signOutNote.
  ///
  /// In en, this message translates to:
  /// **'Your messages and devices stay on this phone. To sign in again, you need the internet and a new code.'**
  String get signOutNote;

  /// No description provided for @aboutApp.
  ///
  /// In en, this message translates to:
  /// **'About this app'**
  String get aboutApp;

  /// No description provided for @version.
  ///
  /// In en, this message translates to:
  /// **'Version {version}'**
  String version(String version);

  /// No description provided for @aboutLicence.
  ///
  /// In en, this message translates to:
  /// **'Karida Mesh is free software under the GNU General Public License, version 3 (GPL-3.0). Everybody may use, study, share and change it.'**
  String get aboutLicence;

  /// No description provided for @sourceCode.
  ///
  /// In en, this message translates to:
  /// **'Source code'**
  String get sourceCode;

  /// No description provided for @allLicences.
  ///
  /// In en, this message translates to:
  /// **'All licences'**
  String get allLicences;

  /// No description provided for @allLicencesNote.
  ///
  /// In en, this message translates to:
  /// **'Of this app and of the software it contains'**
  String get allLicencesNote;

  /// No description provided for @aboutMeshtastic.
  ///
  /// In en, this message translates to:
  /// **'To talk to the devices, the app uses the message definitions of the Meshtastic project, also under GPL-3.0.'**
  String get aboutMeshtastic;

  /// No description provided for @messageDefinitions.
  ///
  /// In en, this message translates to:
  /// **'Meshtastic message definitions'**
  String get messageDefinitions;

  /// No description provided for @trademark.
  ///
  /// In en, this message translates to:
  /// **'Meshtastic® is a registered trademark of Meshtastic LLC. Meshtastic software components are released under various licenses, see GitHub for details. No warranty is provided - use at your own risk.'**
  String get trademark;

  /// No description provided for @independent.
  ///
  /// In en, this message translates to:
  /// **'Karida Mesh is an independent app and is not affiliated with or endorsed by Meshtastic LLC.'**
  String get independent;

  /// No description provided for @records.
  ///
  /// In en, this message translates to:
  /// **'Records'**
  String get records;

  /// No description provided for @setHere.
  ///
  /// In en, this message translates to:
  /// **'Set a waypoint here'**
  String get setHere;

  /// No description provided for @holdHint.
  ///
  /// In en, this message translates to:
  /// **'Or press and hold the map for another place'**
  String get holdHint;

  /// No description provided for @waypoints.
  ///
  /// In en, this message translates to:
  /// **'Waypoints'**
  String get waypoints;

  /// No description provided for @waypointCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{None yet} other{{count}}}'**
  String waypointCount(int count);

  /// No description provided for @waypointsEmpty.
  ///
  /// In en, this message translates to:
  /// **'Set a waypoint to find a place again, for example your car or a trap. Only you see them, unless you send one to your team.'**
  String get waypointsEmpty;

  /// No description provided for @addWaypoint.
  ///
  /// In en, this message translates to:
  /// **'Set a waypoint'**
  String get addWaypoint;

  /// No description provided for @pinHint.
  ///
  /// In en, this message translates to:
  /// **'Move the map until the pin is at the right place.'**
  String get pinHint;

  /// No description provided for @pinFar.
  ///
  /// In en, this message translates to:
  /// **'Zoom in to the place you want to mark.'**
  String get pinFar;

  /// No description provided for @choosePlace.
  ///
  /// In en, this message translates to:
  /// **'Choose the place'**
  String get choosePlace;

  /// No description provided for @useMyPlace.
  ///
  /// In en, this message translates to:
  /// **'Use my place'**
  String get useMyPlace;

  /// No description provided for @useThisPlace.
  ///
  /// In en, this message translates to:
  /// **'Use this place'**
  String get useThisPlace;

  /// No description provided for @newWaypoint.
  ///
  /// In en, this message translates to:
  /// **'New waypoint'**
  String get newWaypoint;

  /// No description provided for @editWaypoint.
  ///
  /// In en, this message translates to:
  /// **'Edit waypoint'**
  String get editWaypoint;

  /// No description provided for @changePlace.
  ///
  /// In en, this message translates to:
  /// **'Change place'**
  String get changePlace;

  /// No description provided for @waypointName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get waypointName;

  /// No description provided for @waypointKind.
  ///
  /// In en, this message translates to:
  /// **'Icon'**
  String get waypointKind;

  /// No description provided for @waypointNote.
  ///
  /// In en, this message translates to:
  /// **'Note (optional)'**
  String get waypointNote;

  /// No description provided for @onlyThisPhone.
  ///
  /// In en, this message translates to:
  /// **'Only you can see it. It is not sent to other people.'**
  String get onlyThisPhone;

  /// No description provided for @saveWaypoint.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get saveWaypoint;

  /// No description provided for @waypointFailed.
  ///
  /// In en, this message translates to:
  /// **'This waypoint could not be saved. Is there free space on the phone?'**
  String get waypointFailed;

  /// No description provided for @deleteWaypointFailed.
  ///
  /// In en, this message translates to:
  /// **'This waypoint could not be deleted. Please try again.'**
  String get deleteWaypointFailed;

  /// No description provided for @deleteWaypointNote.
  ///
  /// In en, this message translates to:
  /// **'This cannot be undone.'**
  String get deleteWaypointNote;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @waypointMade.
  ///
  /// In en, this message translates to:
  /// **'Set on'**
  String get waypointMade;

  /// No description provided for @whoSees.
  ///
  /// In en, this message translates to:
  /// **'Who can see it'**
  String get whoSees;

  /// No description provided for @onlyMe.
  ///
  /// In en, this message translates to:
  /// **'Only me'**
  String get onlyMe;

  /// No description provided for @waypointNotSent.
  ///
  /// In en, this message translates to:
  /// **'Saved, but not sent. Please check the connection and the team.'**
  String get waypointNotSent;

  /// No description provided for @maybeNotThere.
  ///
  /// In en, this message translates to:
  /// **'The team may not have received this.'**
  String get maybeNotThere;

  /// No description provided for @sentByOther.
  ///
  /// In en, this message translates to:
  /// **'Another of your devices sent this. Connect that one to change it for the team.'**
  String get sentByOther;

  /// No description provided for @deleteMineNote.
  ///
  /// In en, this message translates to:
  /// **'If you delete it only on your map, you cannot delete it for the team later.'**
  String get deleteMineNote;

  /// No description provided for @stillElsewhere.
  ///
  /// In en, this message translates to:
  /// **'Deleted for this team. Another team still has it, or another of your devices sent it too. So it stays on your map.'**
  String get stillElsewhere;

  /// No description provided for @endUnheard.
  ///
  /// In en, this message translates to:
  /// **'Nobody was heard when \"{name}\" was deleted. The team may still see it.'**
  String endUnheard(String name);

  /// No description provided for @sendToTeam.
  ///
  /// In en, this message translates to:
  /// **'Send to the team'**
  String get sendToTeam;

  /// No description provided for @sendToTeamAsk.
  ///
  /// In en, this message translates to:
  /// **'Send it to the team?'**
  String get sendToTeamAsk;

  /// No description provided for @sendsExact.
  ///
  /// In en, this message translates to:
  /// **'Sends the exact place by radio to everybody in the team \"{team}\".'**
  String sendsExact(String team);

  /// No description provided for @theTeam.
  ///
  /// In en, this message translates to:
  /// **'Team \"{team}\"'**
  String theTeam(String team);

  /// No description provided for @shortened.
  ///
  /// In en, this message translates to:
  /// **'A radio message has little room. The team sees: {text}'**
  String shortened(String text);

  /// No description provided for @anotherTeam.
  ///
  /// In en, this message translates to:
  /// **'Another of your teams'**
  String get anotherTeam;

  /// No description provided for @waypointSent.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get waypointSent;

  /// No description provided for @untilTomorrow.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow'**
  String get untilTomorrow;

  /// No description provided for @untilDays.
  ///
  /// In en, this message translates to:
  /// **'3 days'**
  String get untilDays;

  /// No description provided for @oldVersion.
  ///
  /// In en, this message translates to:
  /// **'The team still sees it as it was before your change.'**
  String get oldVersion;

  /// No description provided for @sendWhenConnected.
  ///
  /// In en, this message translates to:
  /// **'You can send it to the team when your device is connected.'**
  String get sendWhenConnected;

  /// No description provided for @sendNotPublic.
  ///
  /// In en, this message translates to:
  /// **'Waypoints cannot be sent on this public channel. Everybody nearby could read the exact place.'**
  String get sendNotPublic;

  /// No description provided for @saveAndSend.
  ///
  /// In en, this message translates to:
  /// **'Save and send to the team'**
  String get saveAndSend;

  /// No description provided for @changeStays.
  ///
  /// In en, this message translates to:
  /// **'The change is not sent. The team still sees it as it was before.'**
  String get changeStays;

  /// No description provided for @deleteForTeam.
  ///
  /// In en, this message translates to:
  /// **'Delete for the whole team'**
  String get deleteForTeam;

  /// No description provided for @deleteOnlyMine.
  ///
  /// In en, this message translates to:
  /// **'Delete only on my map'**
  String get deleteOnlyMine;

  /// No description provided for @deleteTeamNote.
  ///
  /// In en, this message translates to:
  /// **'It may stay on the map of people the radio does not reach.'**
  String get deleteTeamNote;

  /// No description provided for @deleteTeamHow.
  ///
  /// In en, this message translates to:
  /// **'To delete it for the team as well, connect the device that sent it.'**
  String get deleteTeamHow;

  /// No description provided for @deleteTeamFailed.
  ///
  /// In en, this message translates to:
  /// **'Not deleted for the team. Please check the connection and the team, and try again.'**
  String get deleteTeamFailed;

  /// No description provided for @otherTeamKeeps.
  ///
  /// In en, this message translates to:
  /// **'Another of your teams still sees it. If you delete it here, you cannot delete it there later.'**
  String get otherTeamKeeps;

  /// No description provided for @waypointBy.
  ///
  /// In en, this message translates to:
  /// **'Set by'**
  String get waypointBy;

  /// No description provided for @waypointUntil.
  ///
  /// In en, this message translates to:
  /// **'Shown until'**
  String get waypointUntil;

  /// No description provided for @untilToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get untilToday;

  /// No description provided for @untilNone.
  ///
  /// In en, this message translates to:
  /// **'No end'**
  String get untilNone;

  /// No description provided for @keepForMe.
  ///
  /// In en, this message translates to:
  /// **'Keep for me'**
  String get keepForMe;

  /// No description provided for @hideWaypoint.
  ///
  /// In en, this message translates to:
  /// **'Hide'**
  String get hideWaypoint;

  /// No description provided for @waypointOver.
  ///
  /// In en, this message translates to:
  /// **'No longer on the map'**
  String get waypointOver;

  /// No description provided for @keptForMe.
  ///
  /// In en, this message translates to:
  /// **'Kept. Only you can see this copy, and it does not end.'**
  String get keptForMe;

  /// No description provided for @hiddenWaypoint.
  ///
  /// In en, this message translates to:
  /// **'Hidden. To see it again, tap it in the messages.'**
  String get hiddenWaypoint;

  /// No description provided for @kindPlace.
  ///
  /// In en, this message translates to:
  /// **'Place'**
  String get kindPlace;

  /// No description provided for @kindMeeting.
  ///
  /// In en, this message translates to:
  /// **'Meeting'**
  String get kindMeeting;

  /// No description provided for @kindParking.
  ///
  /// In en, this message translates to:
  /// **'Parking'**
  String get kindParking;

  /// No description provided for @kindCamp.
  ///
  /// In en, this message translates to:
  /// **'Camp'**
  String get kindCamp;

  /// No description provided for @kindToilet.
  ///
  /// In en, this message translates to:
  /// **'Toilet'**
  String get kindToilet;

  /// No description provided for @kindSummit.
  ///
  /// In en, this message translates to:
  /// **'Summit'**
  String get kindSummit;

  /// No description provided for @kindView.
  ///
  /// In en, this message translates to:
  /// **'View'**
  String get kindView;

  /// No description provided for @kindWater.
  ///
  /// In en, this message translates to:
  /// **'Water'**
  String get kindWater;

  /// No description provided for @kindDanger.
  ///
  /// In en, this message translates to:
  /// **'Danger'**
  String get kindDanger;

  /// No description provided for @kindHut.
  ///
  /// In en, this message translates to:
  /// **'Hut'**
  String get kindHut;

  /// No description provided for @kindTrap.
  ///
  /// In en, this message translates to:
  /// **'Trap'**
  String get kindTrap;

  /// No description provided for @kindAnimal.
  ///
  /// In en, this message translates to:
  /// **'Animal'**
  String get kindAnimal;

  /// No description provided for @ownRough.
  ///
  /// In en, this message translates to:
  /// **'Your position can be wrong by about {distance}.'**
  String ownRough(String distance);

  /// No description provided for @leaveUnsaved.
  ///
  /// In en, this message translates to:
  /// **'Leave without saving?'**
  String get leaveUnsaved;

  /// No description provided for @leaveIt.
  ///
  /// In en, this message translates to:
  /// **'Leave'**
  String get leaveIt;

  /// No description provided for @goOn.
  ///
  /// In en, this message translates to:
  /// **'Keep editing'**
  String get goOn;

  /// No description provided for @errorAskTitle.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get errorAskTitle;

  /// No description provided for @errorAsk.
  ///
  /// In en, this message translates to:
  /// **'There was an error in the app. May the app send error reports to Karida, this time and in the future? They help us to fix problems.'**
  String get errorAsk;

  /// No description provided for @errorAskYes.
  ///
  /// In en, this message translates to:
  /// **'Send reports'**
  String get errorAskYes;

  /// No description provided for @errorAskNo.
  ///
  /// In en, this message translates to:
  /// **'Do not send'**
  String get errorAskNo;

  /// No description provided for @errorReports.
  ///
  /// In en, this message translates to:
  /// **'Send error reports'**
  String get errorReports;

  /// No description provided for @errorReportsNote.
  ///
  /// In en, this message translates to:
  /// **'A report holds the kind of error, where in the app and when it happened, the app version, the phone model and the version of its system. Never places, names, messages or keys. Karida receives it through the service Sentry. As with every internet connection, Sentry sees the IP address, but it is not saved with the report. Without internet the report waits on your phone.'**
  String get errorReportsNote;

  /// No description provided for @searchPlace.
  ///
  /// In en, this message translates to:
  /// **'Search for a place'**
  String get searchPlace;

  /// No description provided for @searchHint.
  ///
  /// In en, this message translates to:
  /// **'Mountain, hut, station ...'**
  String get searchHint;

  /// No description provided for @searchClear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get searchClear;

  /// No description provided for @searchAbout.
  ///
  /// In en, this message translates to:
  /// **'Mountains, huts, stations, towns and more in Japan, but no addresses. The search needs the internet.'**
  String get searchAbout;

  /// No description provided for @searchNothing.
  ///
  /// In en, this message translates to:
  /// **'No place found. Addresses cannot be searched.'**
  String get searchNothing;

  /// No description provided for @searchSimilar.
  ///
  /// In en, this message translates to:
  /// **'Nothing has exactly this name. Similar names:'**
  String get searchSimilar;

  /// No description provided for @searchCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 place found} other{{count} places found}}'**
  String searchCount(int count);

  /// No description provided for @searchFailed.
  ///
  /// In en, this message translates to:
  /// **'The search did not work. Do you have internet?'**
  String get searchFailed;

  /// No description provided for @placeKind.
  ///
  /// In en, this message translates to:
  /// **'{kind, select, peak{Mountain} pass{Pass} ridge{Ridge} valley{Valley} cape{Cape} bay{Bay or strait} beach{Beach} spring{Spring} onsen{Hot spring} cave{Cave} rock{Rock} wetland{Wetland} lake{Lake or pond} waterfall{Waterfall} dam{Dam} river{River or stream} hut{Hut or shelter} camp{Campsite} viewpoint{Viewpoint} sight{Sight} island{Island} town{Town} hamlet{Small place} castle{Castle} lighthouse{Lighthouse} station{Station} ski{Ski area} park{Nature park} trail{Hiking route} cycling{Cycle route} other{Place}}'**
  String placeKind(String kind);

  /// No description provided for @tryDemo.
  ///
  /// In en, this message translates to:
  /// **'Try without a device'**
  String get tryDemo;

  /// No description provided for @tryDemoNote.
  ///
  /// In en, this message translates to:
  /// **'A demo with made-up people. Nothing is sent by radio.'**
  String get tryDemoNote;

  /// No description provided for @demoLine.
  ///
  /// In en, this message translates to:
  /// **'Demo: nothing sent by radio'**
  String get demoLine;

  /// No description provided for @demoDevice.
  ///
  /// In en, this message translates to:
  /// **'Made-up device'**
  String get demoDevice;

  /// No description provided for @endDemo.
  ///
  /// In en, this message translates to:
  /// **'End demo'**
  String get endDemo;

  /// No description provided for @endDemoNote.
  ///
  /// In en, this message translates to:
  /// **'Messages and teams of the demo are deleted when you end it or the app closes. Your waypoints and saved map areas stay.'**
  String get endDemoNote;

  /// No description provided for @demoInvite.
  ///
  /// In en, this message translates to:
  /// **'You are in the demo. Do not use this invitation with a real device.'**
  String get demoInvite;

  /// No description provided for @demoChange.
  ///
  /// In en, this message translates to:
  /// **'In the demo only the made-up device changes. It has nothing to do with real teams, and no position is sent.'**
  String get demoChange;

  /// No description provided for @useDemoInvitation.
  ///
  /// In en, this message translates to:
  /// **'Use the demo invitation'**
  String get useDemoInvitation;

  /// No description provided for @recordTrack.
  ///
  /// In en, this message translates to:
  /// **'Record my track'**
  String get recordTrack;

  /// No description provided for @tracks.
  ///
  /// In en, this message translates to:
  /// **'Tracks'**
  String get tracks;

  /// No description provided for @tracksEmpty.
  ///
  /// In en, this message translates to:
  /// **'Record the way you walk, for example on a hike. Tracks are not sent to other people.'**
  String get tracksEmpty;

  /// No description provided for @trackPlaceOnly.
  ///
  /// In en, this message translates to:
  /// **'Location in the background only while recording'**
  String get trackPlaceOnly;

  /// No description provided for @trackPlaceOnlyMore.
  ///
  /// In en, this message translates to:
  /// **'From start to finish, not while paused.'**
  String get trackPlaceOnlyMore;

  /// No description provided for @trackStays.
  ///
  /// In en, this message translates to:
  /// **'Stays on this phone'**
  String get trackStays;

  /// No description provided for @trackStaysMore.
  ///
  /// In en, this message translates to:
  /// **'Not sent by radio or internet.'**
  String get trackStaysMore;

  /// No description provided for @trackBattery.
  ///
  /// In en, this message translates to:
  /// **'Uses more battery'**
  String get trackBattery;

  /// No description provided for @trackBatteryMore.
  ///
  /// In en, this message translates to:
  /// **'Take a power bank for a long day.'**
  String get trackBatteryMore;

  /// No description provided for @startRecording.
  ///
  /// In en, this message translates to:
  /// **'Start recording'**
  String get startRecording;

  /// No description provided for @trackRunning.
  ///
  /// In en, this message translates to:
  /// **'Recording your track'**
  String get trackRunning;

  /// No description provided for @trackPaused.
  ///
  /// In en, this message translates to:
  /// **'Recording paused'**
  String get trackPaused;

  /// No description provided for @trackStopped.
  ///
  /// In en, this message translates to:
  /// **'Recording interrupted'**
  String get trackStopped;

  /// No description provided for @trackTimeWord.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get trackTimeWord;

  /// No description provided for @trackDistance.
  ///
  /// In en, this message translates to:
  /// **'Distance'**
  String get trackDistance;

  /// No description provided for @trackPause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get trackPause;

  /// No description provided for @trackContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get trackContinue;

  /// No description provided for @trackFinish.
  ///
  /// In en, this message translates to:
  /// **'Finish'**
  String get trackFinish;

  /// No description provided for @trackSaved.
  ///
  /// In en, this message translates to:
  /// **'Track saved'**
  String get trackSaved;

  /// No description provided for @trackDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get trackDone;

  /// No description provided for @trackNothing.
  ///
  /// In en, this message translates to:
  /// **'No position was found, so there is no track to keep.'**
  String get trackNothing;

  /// No description provided for @trackStoppedTitle.
  ///
  /// In en, this message translates to:
  /// **'The recording was interrupted'**
  String get trackStoppedTitle;

  /// No description provided for @trackStoppedText.
  ///
  /// In en, this message translates to:
  /// **'Your track until {time} is saved. Nothing has been recorded since.'**
  String trackStoppedText(String time);

  /// No description provided for @continueRecording.
  ///
  /// In en, this message translates to:
  /// **'Continue recording'**
  String get continueRecording;

  /// No description provided for @finishHere.
  ///
  /// In en, this message translates to:
  /// **'Finish here'**
  String get finishHere;

  /// No description provided for @paceTitle.
  ///
  /// In en, this message translates to:
  /// **'How exactly?'**
  String get paceTitle;

  /// No description provided for @paceDetailed.
  ///
  /// In en, this message translates to:
  /// **'Detailed'**
  String get paceDetailed;

  /// No description provided for @paceDetailedNote.
  ///
  /// In en, this message translates to:
  /// **'Follows small bends too.'**
  String get paceDetailedNote;

  /// No description provided for @paceBalanced.
  ///
  /// In en, this message translates to:
  /// **'Balanced'**
  String get paceBalanced;

  /// No description provided for @paceBalancedNote.
  ///
  /// In en, this message translates to:
  /// **'Small bends can be missing.'**
  String get paceBalancedNote;

  /// No description provided for @paceLong.
  ///
  /// In en, this message translates to:
  /// **'Long battery'**
  String get paceLong;

  /// No description provided for @paceLongNote.
  ///
  /// In en, this message translates to:
  /// **'A simpler line, and a distance that is a little too short.'**
  String get paceLongNote;

  /// No description provided for @paceDevice.
  ///
  /// In en, this message translates to:
  /// **'Same as my device'**
  String get paceDevice;

  /// No description provided for @paceDeviceNote.
  ///
  /// In en, this message translates to:
  /// **'Read from your device.'**
  String get paceDeviceNote;

  /// No description provided for @paceDeviceRough.
  ///
  /// In en, this message translates to:
  /// **'Read from your device. The line will be rough: bends are cut off, and the distance is too short.'**
  String get paceDeviceRough;

  /// No description provided for @paceDeviceNone.
  ///
  /// In en, this message translates to:
  /// **'Connect your device first, so that the app can read its settings.'**
  String get paceDeviceNone;

  /// No description provided for @paceDeviceRare.
  ///
  /// In en, this message translates to:
  /// **'Your device looks for its position, or sends it, less often than every {time}. That is not enough for a track.'**
  String paceDeviceRare(String time);

  /// No description provided for @paceValues.
  ///
  /// In en, this message translates to:
  /// **'Every {time}, points at least {metres} m apart'**
  String paceValues(String time, int metres);

  /// No description provided for @paceRest.
  ///
  /// In en, this message translates to:
  /// **'While you stand still, the recording rests and looks for your position less often, to save battery. A point is then kept about every {time}.'**
  String paceRest(String time);

  /// No description provided for @trackSeconds.
  ///
  /// In en, this message translates to:
  /// **'{seconds} s'**
  String trackSeconds(int seconds);

  /// No description provided for @trackResting.
  ///
  /// In en, this message translates to:
  /// **'Recording, resting'**
  String get trackResting;

  /// No description provided for @trackRestingNote.
  ///
  /// In en, this message translates to:
  /// **'You are standing still, so the recording rests and looks for your position less often. It goes on as before when you move.'**
  String get trackRestingNote;

  /// No description provided for @trackRestingLine.
  ///
  /// In en, this message translates to:
  /// **'{line}. Resting until you move.'**
  String trackRestingLine(String line);

  /// No description provided for @trackLocationUse.
  ///
  /// In en, this message translates to:
  /// **'Karida Mesh uses your location to record your track, even when the app is closed or not in use.'**
  String get trackLocationUse;

  /// No description provided for @paceDeviceFixed.
  ///
  /// In en, this message translates to:
  /// **'Your device sends its position at fixed times, however far you move. That does not fit a track.'**
  String get paceDeviceFixed;

  /// No description provided for @paceDeviceFar.
  ///
  /// In en, this message translates to:
  /// **'Your device waits for more than {metres} m before it sends a new position. That is too far apart for a track.'**
  String paceDeviceFar(int metres);

  /// No description provided for @trackUnseenNote.
  ///
  /// In en, this message translates to:
  /// **'The recording rests, and the phone finds no good position at the moment. That is normal in a building. It goes on when you move.'**
  String get trackUnseenNote;

  /// No description provided for @trackUnseenLine.
  ///
  /// In en, this message translates to:
  /// **'{line}. Resting, looking for your position.'**
  String trackUnseenLine(String line);

  /// No description provided for @paceHours.
  ///
  /// In en, this message translates to:
  /// **'{hours} h'**
  String paceHours(int hours);

  /// No description provided for @trackOff.
  ///
  /// In en, this message translates to:
  /// **'Location is switched off on this phone, so nothing is being recorded.'**
  String get trackOff;

  /// No description provided for @trackSearching.
  ///
  /// In en, this message translates to:
  /// **'Looking for your position'**
  String get trackSearching;

  /// No description provided for @trackOffShort.
  ///
  /// In en, this message translates to:
  /// **'Not recording: location is off'**
  String get trackOffShort;

  /// No description provided for @trackFull.
  ///
  /// In en, this message translates to:
  /// **'The track cannot be saved. Is there free space on the phone?'**
  String get trackFull;

  /// No description provided for @trackExact.
  ///
  /// In en, this message translates to:
  /// **'A track needs your exact location. In the settings of your phone, please allow the precise location for this app.'**
  String get trackExact;

  /// No description provided for @trackRefused.
  ///
  /// In en, this message translates to:
  /// **'The recording could not be started. Please try again.'**
  String get trackRefused;

  /// No description provided for @saverTitle.
  ///
  /// In en, this message translates to:
  /// **'Battery saver is on'**
  String get saverTitle;

  /// No description provided for @saverText.
  ///
  /// In en, this message translates to:
  /// **'With the screen off, your phone may then give no positions, and parts of your track would be missing. You can switch battery saver off in the settings of your phone.'**
  String get saverText;

  /// No description provided for @startAnyway.
  ///
  /// In en, this message translates to:
  /// **'Start anyway'**
  String get startAnyway;

  /// No description provided for @trackOf.
  ///
  /// In en, this message translates to:
  /// **'Track of {day}'**
  String trackOf(String day);

  /// No description provided for @trackMinutes.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min'**
  String trackMinutes(int minutes);

  /// No description provided for @trackHours.
  ///
  /// In en, this message translates to:
  /// **'{hours} h {minutes} min'**
  String trackHours(int hours, int minutes);

  /// No description provided for @trackLine.
  ///
  /// In en, this message translates to:
  /// **'{distance}, {time}'**
  String trackLine(String distance, String time);

  /// No description provided for @trackFromTo.
  ///
  /// In en, this message translates to:
  /// **'{day}, {from} to {to}'**
  String trackFromTo(String day, String from, String to);

  /// No description provided for @renameTrack.
  ///
  /// In en, this message translates to:
  /// **'Change name'**
  String get renameTrack;

  /// No description provided for @renameFailed.
  ///
  /// In en, this message translates to:
  /// **'The name could not be saved. Is there free space on the phone?'**
  String get renameFailed;

  /// No description provided for @deleteTrackFailed.
  ///
  /// In en, this message translates to:
  /// **'This track could not be deleted. Please try again.'**
  String get deleteTrackFailed;

  /// No description provided for @shareGpx.
  ///
  /// In en, this message translates to:
  /// **'Share as GPX file'**
  String get shareGpx;

  /// No description provided for @shareTrackAsk.
  ///
  /// In en, this message translates to:
  /// **'Share this track?'**
  String get shareTrackAsk;

  /// No description provided for @shareTrackNote.
  ///
  /// In en, this message translates to:
  /// **'The file contains the exact places and times. Whoever gets it can see when you were where.'**
  String get shareTrackNote;

  /// No description provided for @shareWaypointsAsk.
  ///
  /// In en, this message translates to:
  /// **'Share all waypoints?'**
  String get shareWaypointsAsk;

  /// No description provided for @shareWaypointsNote.
  ///
  /// In en, this message translates to:
  /// **'The file contains the exact place, name and note of every waypoint.'**
  String get shareWaypointsNote;

  /// No description provided for @chooseApp.
  ///
  /// In en, this message translates to:
  /// **'Choose an app'**
  String get chooseApp;

  /// No description provided for @shareFailed.
  ///
  /// In en, this message translates to:
  /// **'The file could not be made. Is there free space on the phone?'**
  String get shareFailed;

  /// No description provided for @backup.
  ///
  /// In en, this message translates to:
  /// **'Save in Karida Cloud'**
  String get backup;

  /// No description provided for @backupQuestion.
  ///
  /// In en, this message translates to:
  /// **'Save your waypoints and tracks in Karida Cloud'**
  String get backupQuestion;

  /// No description provided for @backupNewPhone.
  ///
  /// In en, this message translates to:
  /// **'Still there with a new phone'**
  String get backupNewPhone;

  /// No description provided for @backupOnlyYou.
  ///
  /// In en, this message translates to:
  /// **'Shown only to you'**
  String get backupOnlyYou;

  /// No description provided for @backupOnlyYouNote.
  ///
  /// In en, this message translates to:
  /// **'Karida stores the data for you.'**
  String get backupOnlyYouNote;

  /// No description provided for @backupNotSaved.
  ///
  /// In en, this message translates to:
  /// **'Not saved'**
  String get backupNotSaved;

  /// No description provided for @backupNot.
  ///
  /// In en, this message translates to:
  /// **'Positions of others, messages, keys of your teams'**
  String get backupNot;

  /// No description provided for @backupCount.
  ///
  /// In en, this message translates to:
  /// **'{w, plural, one{1 waypoint} other{{w} waypoints}}, {n, plural, one{1 track} other{{n} tracks}}'**
  String backupCount(int w, int n);

  /// No description provided for @backupEmpty.
  ///
  /// In en, this message translates to:
  /// **'What you have saved before comes to this phone'**
  String get backupEmpty;

  /// No description provided for @backupWaypoints.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, one{1 waypoint} other{{n} waypoints}}'**
  String backupWaypoints(int n);

  /// No description provided for @backupTracks.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, one{1 track} other{{n} tracks}}'**
  String backupTracks(int n);

  /// No description provided for @backupWhat.
  ///
  /// In en, this message translates to:
  /// **'What is saved'**
  String get backupWhat;

  /// No description provided for @backupWhatMore.
  ///
  /// In en, this message translates to:
  /// **'The exact places and times of your waypoints and tracks, with their names and notes'**
  String get backupWhatMore;

  /// No description provided for @backupHere.
  ///
  /// In en, this message translates to:
  /// **'On this phone: {what}'**
  String backupHere(String what);

  /// No description provided for @backupNotNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get backupNotNow;

  /// No description provided for @backupLater.
  ///
  /// In en, this message translates to:
  /// **'You can change this at any time'**
  String get backupLater;

  /// No description provided for @backupOther.
  ///
  /// In en, this message translates to:
  /// **'Somebody else was signed in on this phone before. Save only if the waypoints and tracks on it are yours.'**
  String get backupOther;

  /// No description provided for @backupOtherAsk.
  ///
  /// In en, this message translates to:
  /// **'Save what is on this phone in your account?'**
  String get backupOtherAsk;

  /// No description provided for @backupOtherYes.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get backupOtherYes;

  /// No description provided for @backupOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get backupOff;

  /// No description provided for @backupDeleted.
  ///
  /// In en, this message translates to:
  /// **'Off. What was saved has been deleted in Karida Cloud. Everything on this phone is still here.'**
  String get backupDeleted;

  /// No description provided for @backupDeleting.
  ///
  /// In en, this message translates to:
  /// **'Deleting…'**
  String get backupDeleting;

  /// No description provided for @backupChecking.
  ///
  /// In en, this message translates to:
  /// **'Looking for changes…'**
  String get backupChecking;

  /// No description provided for @backupRunning.
  ///
  /// In en, this message translates to:
  /// **'Saving… {n} left'**
  String backupRunning(int n);

  /// No description provided for @backupWaits.
  ///
  /// In en, this message translates to:
  /// **'{n} not saved yet'**
  String backupWaits(int n);

  /// No description provided for @backupWaitsNet.
  ///
  /// In en, this message translates to:
  /// **'{n} not saved yet. The app tries again by itself.'**
  String backupWaitsNet(int n);

  /// No description provided for @backupLoading.
  ///
  /// In en, this message translates to:
  /// **'Some tracks from your other phone are still on their way'**
  String get backupLoading;

  /// No description provided for @backupSoon.
  ///
  /// In en, this message translates to:
  /// **'Not checked yet'**
  String get backupSoon;

  /// No description provided for @backupSaved.
  ///
  /// In en, this message translates to:
  /// **'All saved, {when}'**
  String backupSaved(String when);

  /// No description provided for @backupRefused.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, one{Karida Cloud could not save 1 of them. There may be too many.} other{Karida Cloud could not save {n} of them. There may be too many.}}'**
  String backupRefused(int n);

  /// No description provided for @backupStops.
  ///
  /// In en, this message translates to:
  /// **'If you switch it off, this phone stops saving. What is already saved stays.'**
  String get backupStops;

  /// No description provided for @backupDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete what is saved'**
  String get backupDelete;

  /// No description provided for @backupDeleteAsk.
  ///
  /// In en, this message translates to:
  /// **'Delete everything saved in Karida Cloud?'**
  String get backupDeleteAsk;

  /// No description provided for @backupDeleteNote.
  ///
  /// In en, this message translates to:
  /// **'This deletes all waypoints and tracks there, also those from your other phones, and switches saving off. What is on your phones stays there. This cannot be undone.'**
  String get backupDeleteNote;

  /// No description provided for @backupGone.
  ///
  /// In en, this message translates to:
  /// **'Deleted in Karida Cloud'**
  String get backupGone;

  /// No description provided for @backupDeleteFailed.
  ///
  /// In en, this message translates to:
  /// **'It could not be deleted. Saving is off. Please try again with internet.'**
  String get backupDeleteFailed;

  /// No description provided for @backupAsk.
  ///
  /// In en, this message translates to:
  /// **'Save your waypoints and tracks?'**
  String get backupAsk;

  /// No description provided for @backupBefore.
  ///
  /// In en, this message translates to:
  /// **'The app loads your plans and keeps them on this phone. You choose whether your waypoints and tracks are saved in Karida Cloud. Messages, teams and positions of others are not.'**
  String get backupBefore;

  /// No description provided for @backupSignOut.
  ///
  /// In en, this message translates to:
  /// **'Saving in Karida Cloud stops until you sign in again.'**
  String get backupSignOut;

  /// No description provided for @backupWithAccount.
  ///
  /// In en, this message translates to:
  /// **'This also deletes your waypoints and tracks in Karida Cloud. Those on your phones stay.'**
  String get backupWithAccount;

  /// No description provided for @backupIntro.
  ///
  /// In en, this message translates to:
  /// **'This is the same account as in Karida Cloud. You need it only to see your plans here and to save in Karida Cloud. Everything else in this app works without it.'**
  String get backupIntro;

  /// No description provided for @backupDeletesLater.
  ///
  /// In en, this message translates to:
  /// **'It is deleted in Karida Cloud only when you save from this phone again. To be sure, delete it on the website too.'**
  String get backupDeletesLater;

  /// No description provided for @trackNotHere.
  ///
  /// In en, this message translates to:
  /// **'The way of this track has not arrived on this phone yet.'**
  String get trackNotHere;

  /// No description provided for @trackPart.
  ///
  /// In en, this message translates to:
  /// **'Only a part of this track has arrived on this phone.'**
  String get trackPart;

  /// No description provided for @trackGone.
  ///
  /// In en, this message translates to:
  /// **'This track was deleted on another phone.'**
  String get trackGone;

  /// No description provided for @backupDeletesOther.
  ///
  /// In en, this message translates to:
  /// **'Somebody else saved this in their Karida Cloud. It may stay there, and that person can delete it on the website.'**
  String get backupDeletesOther;

  /// No description provided for @backupPartial.
  ///
  /// In en, this message translates to:
  /// **'Saved, {when}. {n, plural, one{1 track is not complete on this phone.} other{{n} tracks are not complete on this phone.}}'**
  String backupPartial(int n, String when);

  /// No description provided for @backupDeletesToo.
  ///
  /// In en, this message translates to:
  /// **'It is also deleted in Karida Cloud and on your other phones.'**
  String get backupDeletesToo;

  /// No description provided for @backupTrack.
  ///
  /// In en, this message translates to:
  /// **'Only for you'**
  String get backupTrack;

  /// No description provided for @backupTrackMore.
  ///
  /// In en, this message translates to:
  /// **'Saved on this phone, and when finished also in Karida Cloud. It is shown only to you.'**
  String get backupTrackMore;

  /// No description provided for @recordsAndPlans.
  ///
  /// In en, this message translates to:
  /// **'Records and plans'**
  String get recordsAndPlans;

  /// No description provided for @plans.
  ///
  /// In en, this message translates to:
  /// **'Plans'**
  String get plans;

  /// No description provided for @plan.
  ///
  /// In en, this message translates to:
  /// **'Plan'**
  String get plan;

  /// No description provided for @planNext.
  ///
  /// In en, this message translates to:
  /// **'Next: {day}, {name}'**
  String planNext(String day, String name);

  /// No description provided for @plansSignIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in to see them here'**
  String get plansSignIn;

  /// No description provided for @plansComing.
  ///
  /// In en, this message translates to:
  /// **'Coming up'**
  String get plansComing;

  /// No description provided for @plansOther.
  ///
  /// In en, this message translates to:
  /// **'No date, or over'**
  String get plansOther;

  /// No description provided for @planNoDay.
  ///
  /// In en, this message translates to:
  /// **'No date'**
  String get planNoDay;

  /// No description provided for @planPoints.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, one{1 point} other{{n} points}}'**
  String planPoints(int n);

  /// No description provided for @planLines.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, one{1 line} other{{n} lines}}'**
  String planLines(int n);

  /// No description provided for @planAreas.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, one{1 area} other{{n} areas}}'**
  String planAreas(int n);

  /// No description provided for @planAnd.
  ///
  /// In en, this message translates to:
  /// **'{a}, {b}'**
  String planAnd(String a, String b);

  /// No description provided for @planLength.
  ///
  /// In en, this message translates to:
  /// **'About {distance}'**
  String planLength(String distance);

  /// No description provided for @planEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing is drawn yet'**
  String get planEmpty;

  /// No description provided for @plansHere.
  ///
  /// In en, this message translates to:
  /// **'All are on this phone and open without a signal. Last checked: {when}'**
  String plansHere(String when);

  /// No description provided for @plansToday.
  ///
  /// In en, this message translates to:
  /// **'today, {time}'**
  String plansToday(String time);

  /// No description provided for @plansLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading your plans…'**
  String get plansLoading;

  /// No description provided for @plansNotLoaded.
  ///
  /// In en, this message translates to:
  /// **'Your plans could not be loaded completely. This needs the internet.'**
  String get plansNotLoaded;

  /// No description provided for @plansWhere.
  ///
  /// In en, this message translates to:
  /// **'You make and change plans in Karida Cloud, best on a big screen.'**
  String get plansWhere;

  /// No description provided for @plansNone.
  ///
  /// In en, this message translates to:
  /// **'No plans yet'**
  String get plansNone;

  /// No description provided for @plansIntro.
  ///
  /// In en, this message translates to:
  /// **'Plan at home, look outdoors'**
  String get plansIntro;

  /// No description provided for @plansIntroMore.
  ///
  /// In en, this message translates to:
  /// **'A plan you draw in Karida Cloud appears on the map of this phone, also without a signal.'**
  String get plansIntroMore;

  /// No description provided for @plansWithout.
  ///
  /// In en, this message translates to:
  /// **'Everything else works without signing in.'**
  String get plansWithout;

  /// No description provided for @planShow.
  ///
  /// In en, this message translates to:
  /// **'Show on the map'**
  String get planShow;

  /// No description provided for @planHere.
  ///
  /// In en, this message translates to:
  /// **'The plan is on this phone'**
  String get planHere;

  /// No description provided for @planMapHere.
  ///
  /// In en, this message translates to:
  /// **'The map of this area is too'**
  String get planMapHere;

  /// No description provided for @planMapMissing.
  ///
  /// In en, this message translates to:
  /// **'The map of this area is not'**
  String get planMapMissing;

  /// No description provided for @planMapPartly.
  ///
  /// In en, this message translates to:
  /// **'The map of this area is not complete yet'**
  String get planMapPartly;

  /// No description provided for @planMapWhy.
  ///
  /// In en, this message translates to:
  /// **'Without a signal, the map behind the plan stays empty.'**
  String get planMapWhy;

  /// No description provided for @planMapSave.
  ///
  /// In en, this message translates to:
  /// **'Save the map (about {mb} MB)'**
  String planMapSave(int mb);

  /// No description provided for @planMapLarge.
  ///
  /// In en, this message translates to:
  /// **'The plan is larger than one saved map. Save its parts one by one.'**
  String get planMapLarge;

  /// No description provided for @planGone.
  ///
  /// In en, this message translates to:
  /// **'This plan is no longer in Karida Cloud.'**
  String get planGone;

  /// No description provided for @planAsOf.
  ///
  /// In en, this message translates to:
  /// **'Plan, as of {when}'**
  String planAsOf(String when);

  /// No description provided for @planNotSent.
  ///
  /// In en, this message translates to:
  /// **'Not sent yet'**
  String get planNotSent;

  /// No description provided for @planSendRest.
  ///
  /// In en, this message translates to:
  /// **'The rest of the plan is not sent.'**
  String get planSendRest;

  /// No description provided for @planOldPlace.
  ///
  /// In en, this message translates to:
  /// **'Old place'**
  String get planOldPlace;

  /// No description provided for @planOldPlaceOf.
  ///
  /// In en, this message translates to:
  /// **'{name} (old place)'**
  String planOldPlaceOf(String name);

  /// No description provided for @planNotHere.
  ///
  /// In en, this message translates to:
  /// **'The plan of this point is not on this phone.'**
  String get planNotHere;

  /// No description provided for @planMoved.
  ///
  /// In en, this message translates to:
  /// **'The place was changed in the plan. The team still sees the old one.'**
  String get planMoved;

  /// No description provided for @planPointGone.
  ///
  /// In en, this message translates to:
  /// **'This point is no longer in the plan. The team still sees it.'**
  String get planPointGone;

  /// No description provided for @planSentChanged.
  ///
  /// In en, this message translates to:
  /// **'The point was changed in the plan. The team still sees it as it was before.'**
  String get planSentChanged;

  /// No description provided for @planEndHow.
  ///
  /// In en, this message translates to:
  /// **'To delete it for the team, connect the device that sent it.'**
  String get planEndHow;

  /// No description provided for @planSignOut.
  ///
  /// In en, this message translates to:
  /// **'Your plans are removed from this phone. They stay in Karida Cloud. Maps you have saved stay on this phone.'**
  String get planSignOut;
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
