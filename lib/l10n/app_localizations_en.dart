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
  String get linkOff => 'not connected';

  @override
  String get linkConnecting => 'connecting';

  @override
  String get linkReading => 'reading its settings';

  @override
  String get linkReady => 'connected';

  @override
  String get linkWaiting => 'out of reach, connects again by itself';

  @override
  String get linkFailed => 'could not connect';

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
  String get personMenu => 'Report or block';

  @override
  String get block => 'Block';

  @override
  String get blockPerson => 'Block this person';

  @override
  String blockAsk(String name) {
    return 'Block $name?';
  }

  @override
  String get blockWhat =>
      'You no longer see messages from this person and get no notifications for them. The person is not told, and stays on your map. You can undo this in the \"Team\" tab.';

  @override
  String get blockLimit =>
      'Blocking works only in this app on your phone. If the person uses another device, you have to block that one too. A blocked person stays in the team: their device still receives what you write to the team, and your position if your device shares it. To leave somebody out for good, create a new team and invite only the others.';

  @override
  String get blockedTag => 'Blocked';

  @override
  String get blockedNote =>
      'You have blocked this person. Their messages are hidden.';

  @override
  String get unblock => 'Unblock';

  @override
  String get blockedPeople => 'Blocked people';

  @override
  String get nobodyBlocked => 'Nobody is blocked.';

  @override
  String get reportMessage => 'Report this message';

  @override
  String get reportPerson => 'Report this person';

  @override
  String get reportTitle => 'Report to Karida';

  @override
  String reportWhat(String address) {
    return 'Your email app opens with a prepared email to $address. It holds the name of the person, the message and its time if you chose one, and the version of the app. You can change it, and it is sent only when you send it yourself.';
  }

  @override
  String get reportLimit =>
      'Karida has no copy of your messages, and cannot delete them or remove anybody from a team. If you do not want to see messages from this person, block them.';

  @override
  String get reportDanger => 'If somebody is in danger, call the police.';

  @override
  String get reportWrite => 'Write email';

  @override
  String get reportSubject => 'Karida Mesh: report';

  @override
  String get reportQuestion => 'What happened?';

  @override
  String reportName(String name) {
    return 'Person: $name';
  }

  @override
  String get reportNoName => 'name not known';

  @override
  String reportText(String text) {
    return 'Message: $text';
  }

  @override
  String reportTime(String time) {
    return 'Time: $time';
  }

  @override
  String get noEmailApp => 'No email app found';

  @override
  String noEmailAppNote(String address) {
    return 'Please send this text to $address, for example from a computer.';
  }

  @override
  String get copyText => 'Copy text';

  @override
  String get rulesTitle => 'Rules for messages';

  @override
  String get rulesIntro =>
      'Please treat each other well. These are not allowed:';

  @override
  String get ruleThreats => 'Threats, harassment, bullying and hate';

  @override
  String get ruleSexual => 'Sexual content, and anything that harms children';

  @override
  String get ruleIllegal => 'Anything against the law';

  @override
  String get rulePrivate =>
      'Private details of other people without their consent';

  @override
  String get rulesHelp =>
      'With the button next to a message you can report it to Karida or block the person.';

  @override
  String get rulesAgree => 'Agree and send';

  @override
  String get contact => 'Contact';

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
  String connectNamed(String name) {
    return 'Connect $name';
  }

  @override
  String get connectedNow => 'Connected';

  @override
  String get batteryName => 'Battery';

  @override
  String get allDetails => 'All details';

  @override
  String get otherDevice => 'Other device';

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

  @override
  String get joinTeam => 'Join a team';

  @override
  String get invite => 'Invite';

  @override
  String get joinHint =>
      'Scan the QR code of the invitation, or paste the link.';

  @override
  String get noCamera =>
      'The camera is not available. You can paste the link instead.';

  @override
  String get cameraRefused =>
      'The app may not use the camera. You can allow it in the settings of your phone, or paste the link.';

  @override
  String get pasteLink => 'Paste link';

  @override
  String get nothingToPaste =>
      'There is no invitation in the clipboard. Copy the link first.';

  @override
  String get notAnInvitation => 'This is not an invitation to a team.';

  @override
  String get linkDamaged => 'This invitation is damaged. Ask for a new one.';

  @override
  String get otherCountry =>
      'This invitation has radio settings for another country. This app only sets up devices for Japan, so nothing was changed.';

  @override
  String get unusualRadio =>
      'This invitation has radio settings this app does not support. Nothing was changed.';

  @override
  String get deviceNeeded => 'Connect your device first.';

  @override
  String joinQuestion(String team) {
    return 'Join \"$team\"?';
  }

  @override
  String useQuestion(String team) {
    return 'Switch to \"$team\"?';
  }

  @override
  String alreadyIn(String team) {
    return 'Your device is already set to \"$team\".';
  }

  @override
  String staysOn(String names) {
    return 'Stays on your device: $names. This app shows and announces only messages of the team in use.';
  }

  @override
  String goesAway(String names) {
    return 'Will be removed from your device: $names. To get back in later, you need a new invitation.';
  }

  @override
  String radioChanges(String radio) {
    return 'The radio setting changes to $radio. You will no longer hear people who use the old setting.';
  }

  @override
  String positionExact(String team) {
    return 'Your exact position is sent to: $team';
  }

  @override
  String positionRough(String team, String distance) {
    return 'Your position is sent to $team, accurate to about $distance.';
  }

  @override
  String get positionNone => 'Your position is not sent to any team.';

  @override
  String toInternet(String names) {
    return 'Members can pass messages and positions on to the internet: $names';
  }

  @override
  String get restartNote =>
      'Your device then restarts. This takes about a minute.';

  @override
  String get join => 'Join';

  @override
  String get useTeam => 'Use';

  @override
  String get cancel => 'Cancel';

  @override
  String get noRadioYet =>
      'Your device has no radio setting yet, and this invitation does not contain one. Ask for an invitation for a new device.';

  @override
  String get noPlace => 'There is no room for another team on your device.';

  @override
  String get unknownRadio =>
      'Your device has unusual radio settings. This app cannot tell what joining would change, so it changes nothing.';

  @override
  String get changing => 'Setting up your device';

  @override
  String get changingNote =>
      'Keep the device near your phone and leave the app open.';

  @override
  String joined(String team) {
    return 'You are in \"$team\"';
  }

  @override
  String get joinedNote => 'The new settings are saved on your device.';

  @override
  String get undone => 'The old settings are back.';

  @override
  String get undoneNote => 'The app has read them back from your device.';

  @override
  String get undo => 'Undo';

  @override
  String get undoNote => 'Undo is possible as long as this page is open.';

  @override
  String get undoRestarts =>
      'Undo restarts your device, which takes about a minute.';

  @override
  String get writeUnchanged =>
      'That did not work. Your device still has the old settings.';

  @override
  String get writeUnsure =>
      'The app could not confirm the change. Keep the device near your phone and try again.';

  @override
  String get tryAgain => 'Try again';

  @override
  String get done => 'Done';

  @override
  String inviteTo(String team) {
    return 'Invitation to \"$team\"';
  }

  @override
  String get inviteWarning =>
      'Whoever has this code can read the messages and positions of the team. Show it only to people you want in the team.';

  @override
  String inviteRadio(String radio) {
    return 'Everybody in the team needs the same radio setting: $radio';
  }

  @override
  String get forNewDevice => 'For a new device';

  @override
  String get forNewDeviceNote =>
      'Also sets the radio setting in the official Meshtastic app. Removes all other teams from the other device.';

  @override
  String get whichApp => 'Which app does the other person use?';

  @override
  String get forKaridaMesh =>
      'Only the official Meshtastic app on the other phone? Then choose \"Meshtastic\".';

  @override
  String get forMeshtastic =>
      'For the official Meshtastic app. This code and link also work in Karida Mesh.';

  @override
  String get invitationWaits =>
      'Once it is connected, this page shows what joining would change. Nothing is changed before you agree.';

  @override
  String get shareLink => 'Send the link';

  @override
  String get cannotInvite =>
      'The public channel needs no invitation: everybody nearby can read it.';

  @override
  String get qrLabel => 'QR code of the invitation';

  @override
  String get otherTeams => 'Other teams on your device';

  @override
  String slotOnly(String preset, int slot) {
    return 'Japan, $preset, slot $slot';
  }

  @override
  String get onlyT1000 =>
      'This app can only change the settings of a SenseCAP T1000-E.';

  @override
  String get removeTeam => 'Remove a team';

  @override
  String removeQuestion(String team) {
    return 'Remove \"$team\"?';
  }

  @override
  String get remove => 'Remove';

  @override
  String removed(String team) {
    return '\"$team\" is removed';
  }

  @override
  String get removedNote =>
      'The app has checked this on your device. If the team is there again after a restart, please remove it once more.';

  @override
  String removeNamed(String team) {
    return 'Remove \"$team\"';
  }

  @override
  String teamInUse(String team) {
    return '\"$team\" is in use now. Switch to another team first.';
  }

  @override
  String get changedElsewhere =>
      'The settings of your device were also changed in another way, so undo and trying again are not possible here.';

  @override
  String teamGone(String team) {
    return '\"$team\" is not on your device any more.';
  }

  @override
  String get messagesStay =>
      'Its messages stay saved on this phone, but the app does not show them.';

  @override
  String addedToo(String names) {
    return 'Also added: $names';
  }

  @override
  String publicToo(String names) {
    return 'Everybody nearby can read the messages of: $names';
  }

  @override
  String get startsSending =>
      'Sending is switched off on your device. It will be switched on.';

  @override
  String noRadioInLink(String radio) {
    return 'This invitation does not say which radio setting the team uses. Your device stays on $radio. If you cannot reach anybody, ask the team for theirs.';
  }

  @override
  String newOne(String name) {
    return '$name (new)';
  }

  @override
  String oldOne(String name) {
    return '$name (already on your device)';
  }

  @override
  String get unnamedTeam => 'Team without a name';

  @override
  String get createTeam => 'Create a team';

  @override
  String get createHint =>
      'Give your new team a name. After that you can invite others with a QR code or a link.';

  @override
  String get teamNameLabel => 'Name of the team';

  @override
  String get teamNameRoom =>
      'Up to 11 letters or numbers. A Japanese character takes the room of 3, so 3 of them fit.';

  @override
  String teamNameUsed(int used, int max) {
    return '$used of $max used';
  }

  @override
  String get teamNameTooLong =>
      'This name is too long. Up to 11 letters or numbers fit, or 3 Japanese characters.';

  @override
  String get teamNameReserved =>
      'The devices use this name for something else. Please choose another one.';

  @override
  String get deviceOtherCountry =>
      'Your device is set to another country. This app only sets up devices for Japan, so nothing was changed.';

  @override
  String get deviceUnusualRadio =>
      'Your device has radio settings this app does not support, so it cannot create a team with them. Nothing was changed.';

  @override
  String get next => 'Next';

  @override
  String createQuestion(String team) {
    return 'Create \"$team\"?';
  }

  @override
  String get create => 'Create';

  @override
  String get newKeyNote =>
      'The team gets its own new key. Only people you invite can read its messages and positions.';

  @override
  String radioStays(String radio) {
    return 'The radio setting stays as it is: $radio';
  }

  @override
  String radioFirst(String radio) {
    return 'Your device has no radio setting yet. It gets this one: $radio';
  }

  @override
  String get switchBack => 'You can switch back at any time, on the team page.';

  @override
  String get createdNote =>
      'The new team is saved on your device and in use now.';

  @override
  String get undoFailed =>
      'That did not work. Your device still has the new settings.';

  @override
  String get writePartly =>
      'Something went wrong on the way, and the change did not arrive completely. Please try again.';

  @override
  String nowInUse(String team) {
    return 'Your device now uses \"$team\".';
  }

  @override
  String nowUnsaved(String team) {
    return 'Your device now uses \"$team\", but may not have saved this. After a restart it can be different.';
  }

  @override
  String get nowUnknown =>
      'The app is not connected to your device now, so it cannot see what is set on it.';

  @override
  String get tabMap => 'Map';

  @override
  String get mapPeople => 'No positions from others yet';

  @override
  String get mapFailed => 'The map cannot be loaded';

  @override
  String get mapType => 'Map type';

  @override
  String get mapKarida => 'Karida map';

  @override
  String get mapPhoto => 'Aerial photo';

  @override
  String get mapGsi => 'GSI map';

  @override
  String get photoNames => 'Names and trails on top';

  @override
  String get photoNamesNote => 'Also shows contour lines';

  @override
  String get view3d => 'Show in 3D';

  @override
  String get view2d => 'Show flat';

  @override
  String get northUp => 'Turn north up';

  @override
  String get mapSources => 'Map sources';

  @override
  String get creditKarida => 'Karida Maps, © OpenStreetMap and others';

  @override
  String get creditPhoto => 'GSI Tiles, © OpenStreetMap and others';

  @override
  String get creditGsi => 'GSI Tiles';

  @override
  String get showOwn => 'Show where I am';

  @override
  String get ownSearching =>
      'Looking for your position. This works best with a clear view of the sky.';

  @override
  String get ownDenied =>
      'The app is not allowed to use your location. You can allow it in the settings of your phone.';

  @override
  String get ownOff =>
      'Location is switched off on your phone. Switch it on to see where you are.';

  @override
  String get openSettings => 'Open settings';

  @override
  String get ageNow => 'just now';

  @override
  String ageMinutes(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n minutes ago',
      one: '1 minute ago',
    );
    return '$_temp0';
  }

  @override
  String ageHours(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n hours ago',
      one: '1 hour ago',
    );
    return '$_temp0';
  }

  @override
  String ageDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n days ago',
      one: '1 day ago',
    );
    return '$_temp0';
  }

  @override
  String shortMinutes(int n) {
    return '$n min ago';
  }

  @override
  String shortHours(int n) {
    return '$n h ago';
  }

  @override
  String placeAge(String age) {
    return 'Position from $age';
  }

  @override
  String get placeNow => 'Position from just now';

  @override
  String get placeNoTime => 'Position, time unknown';

  @override
  String away(String distance, String dir) {
    String _temp0 = intl.Intl.selectLogic(dir, {
      'n': 'north',
      'ne': 'northeast',
      'e': 'east',
      'se': 'southeast',
      's': 'south',
      'sw': 'southwest',
      'w': 'west',
      'other': 'northwest',
    });
    return 'About $distance $_temp0 of you';
  }

  @override
  String get nearYou => 'This position is close to you';

  @override
  String get insideToo => 'You are inside the circle too';

  @override
  String roughPlace(String name) {
    return 'This is a rough position. $name is somewhere inside the circle.';
  }

  @override
  String get lastHeard => 'Last heard';

  @override
  String get neverShort => 'Not yet';

  @override
  String get deviceBattery => 'Device battery';

  @override
  String get sendMessage => 'Send a message';

  @override
  String get offlineMaps => 'Offline maps';

  @override
  String offlineCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n areas saved',
      one: '1 area saved',
      zero: 'For places without a signal',
    );
    return '$_temp0';
  }

  @override
  String get saveMap => 'Save a map';

  @override
  String get areasEmpty =>
      'Save the map of an area at home. Then it works without a signal.';

  @override
  String get chooseArea => 'Choose an area to save';

  @override
  String get chooseAreaHint => 'Move the map to fit your area in the frame.';

  @override
  String get frameSize => 'Frame size';

  @override
  String get areaName => 'Name';

  @override
  String areaDefault(int n) {
    return 'Area $n';
  }

  @override
  String aboutSize(int mb) {
    return 'About $mb MB';
  }

  @override
  String get wifiTip => 'We recommend saving over Wi-Fi.';

  @override
  String get saveArea => 'Save this area';

  @override
  String get saveNeedsNet => 'You need the internet to save a map.';

  @override
  String areaSaving(int mb, int all) {
    return 'Saving, $mb of about $all MB';
  }

  @override
  String get areaQueued => 'Waiting for the other map';

  @override
  String get areaSavingNote => 'You can use other screens while saving.';

  @override
  String get areaNoNet => 'No internet. Saving goes on when it is back.';

  @override
  String get areaTrouble =>
      'Some parts cannot be loaded right now. The app keeps trying.';

  @override
  String get areaFailed =>
      'Saving stopped. Check the free space on your phone, then continue.';

  @override
  String get areaReady => 'Works without a connection';

  @override
  String get areaPartly => 'Not completely saved yet';

  @override
  String areaSaved(int mb, String date) {
    return '$mb MB, saved $date';
  }

  @override
  String areaSize(int mb) {
    return '$mb MB';
  }

  @override
  String get pauseSaving => 'Pause';

  @override
  String get continueSaving => 'Continue saving';

  @override
  String get showOnMap => 'Show on map';

  @override
  String get deleteArea => 'Delete';

  @override
  String deleteAreaAsk(String name) {
    return 'Delete \"$name\"?';
  }

  @override
  String get deleteAreaNote =>
      'This map will no longer work without a connection.';

  @override
  String areasTotal(int mb) {
    return 'Uses about $mb MB on this phone';
  }

  @override
  String get offSaved => 'No internet. Showing your saved map.';

  @override
  String get offOther => 'No internet. The Karida map is saved for this place.';

  @override
  String get offShow => 'Show it';

  @override
  String get offBeyond =>
      'No internet. The map is complete only inside your saved areas.';

  @override
  String get offNone =>
      'No internet. The map shows only what was loaded before.';

  @override
  String get chooseAreaFar => 'Zoom in to the place you want to save.';

  @override
  String get areaMissing =>
      'Not complete. The map server did not give all parts. Please try again later.';

  @override
  String get areaDeleting => 'Deleting…';

  @override
  String get deleteAreaFailed =>
      'This map could not be deleted. Please try again.';

  @override
  String get areasUnknown => 'The app cannot read the saved maps right now.';

  @override
  String get account => 'Account';

  @override
  String get accountNone => 'Not signed in';

  @override
  String get accountAgain => 'Please sign in again';

  @override
  String get accountIntro =>
      'This is the same account as in Karida Cloud. You only need one to see your plans here: everything else in this app works without it.';

  @override
  String get accountNoSync =>
      'If you are signed in, the app loads your plans from Karida Cloud and keeps them on this phone. It does not upload anything: no messages, no positions, no teams.';

  @override
  String get accountEnded =>
      'Your login has ended. You can go on using the app, and your messages and devices are still on this phone.';

  @override
  String get emailLabel => 'Email address';

  @override
  String get codeByEmail =>
      'We send you an email with a 6 digit code. This needs the internet.';

  @override
  String get sendCode => 'Send code';

  @override
  String get noAccountTitle => 'No account found';

  @override
  String noAccountText(String email) {
    return 'There is no account with the address $email. Do you use another one in Karida Cloud, for example the address of your Google login?';
  }

  @override
  String get otherAddress => 'Use another address';

  @override
  String get newAccount => 'Create a new account';

  @override
  String get terms => 'Terms of service';

  @override
  String get privacy => 'Privacy policy';

  @override
  String get agreeTerms =>
      'I agree to the terms of service and the privacy policy';

  @override
  String get createAccount => 'Create account';

  @override
  String codeSent(String email) {
    return 'We sent an email to $email.';
  }

  @override
  String get codeLabel => 'Code from the email';

  @override
  String get codeNote =>
      'The code works once, for 1 hour. Do not open the link in the email: it signs you in on the website, and then the code no longer works.';

  @override
  String get newestCode => 'Only the code in the newest email works.';

  @override
  String get signIn => 'Sign in';

  @override
  String get newCode => 'Send a new code';

  @override
  String newCodeIn(int n) {
    return 'Send a new code in $n s';
  }

  @override
  String get badEmail => 'Please check the email address.';

  @override
  String get wrongCode =>
      'This code is wrong, has expired or was already used. Check the digits, or send a new code.';

  @override
  String get tooManyTries =>
      'Too many attempts. Please wait a few minutes and try again.';

  @override
  String get justSent =>
      'This address got an email less than a minute ago. Enter the code from it, or wait a moment and send a new one.';

  @override
  String get tooManyEmails =>
      'Too many emails were sent. Please try again later.';

  @override
  String get accountOffline =>
      'Karida cannot be reached. Please check your internet connection and try again.';

  @override
  String get accountProblem => 'Something went wrong. Please try again later.';

  @override
  String get signedInAs => 'Signed in as';

  @override
  String get staysSignedIn => 'You stay signed in when there is no internet.';

  @override
  String get setupOpen =>
      'We could not check your account yet. This needs the internet. An account you have just created is deleted if this does not work within 24 hours.';

  @override
  String get setupShort => 'Please check your account';

  @override
  String get staySignedOut => 'Stay signed out';

  @override
  String get setupTerms => 'To complete your account, please accept the terms.';

  @override
  String get acceptTerms => 'Accept';

  @override
  String get signOut => 'Sign out';

  @override
  String get deleteAccount => 'Delete account';

  @override
  String get deleteAccountQuestion => 'Delete your Karida account?';

  @override
  String get deleteAccountWhat =>
      'You delete it on the website of Karida Cloud. This removes the account and everything stored there for good: your devices, their positions, and organizations in which you are the only member, with their devices. Some records are kept, for example of orders. The website lists them. Messages and devices in this app stay on this phone.';

  @override
  String get deleteAccountOpen => 'Open website';

  @override
  String get signOutQuestion => 'Sign out on this phone?';

  @override
  String get signOutNote =>
      'Your messages and devices stay on this phone. To sign in again, you need the internet and a new code.';

  @override
  String get aboutApp => 'About this app';

  @override
  String version(String version) {
    return 'Version $version';
  }

  @override
  String get aboutLicence =>
      'Karida Mesh is free software under the GNU General Public License, version 3 (GPL-3.0). Everybody may use, study, share and change it.';

  @override
  String get sourceCode => 'Source code';

  @override
  String get allLicences => 'All licences';

  @override
  String get allLicencesNote => 'Of this app and of the software it contains';

  @override
  String get aboutMeshtastic =>
      'To talk to the devices, the app uses the message definitions of the Meshtastic project, also under GPL-3.0.';

  @override
  String get messageDefinitions => 'Meshtastic message definitions';

  @override
  String get trademark =>
      'Meshtastic® is a registered trademark of Meshtastic LLC. Meshtastic software components are released under various licenses, see GitHub for details. No warranty is provided - use at your own risk.';

  @override
  String get independent =>
      'Karida Mesh is an independent app and is not affiliated with or endorsed by Meshtastic LLC.';

  @override
  String get records => 'Records';

  @override
  String get setHere => 'Set a waypoint here';

  @override
  String get holdHint => 'Or press and hold the map for another place';

  @override
  String get waypoints => 'Waypoints';

  @override
  String waypointCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count',
      zero: 'None yet',
    );
    return '$_temp0';
  }

  @override
  String get waypointsEmpty =>
      'Set a waypoint to find a place again, for example your car or a trap. Only you see them, unless you send one to your team.';

  @override
  String get addWaypoint => 'Set a waypoint';

  @override
  String get pinHint => 'Move the map until the pin is at the right place.';

  @override
  String get pinFar => 'Zoom in to the place you want to mark.';

  @override
  String get choosePlace => 'Choose the place';

  @override
  String get useMyPlace => 'Use my place';

  @override
  String get useThisPlace => 'Use this place';

  @override
  String get newWaypoint => 'New waypoint';

  @override
  String get editWaypoint => 'Edit waypoint';

  @override
  String get changePlace => 'Change place';

  @override
  String get waypointName => 'Name';

  @override
  String get waypointKind => 'Icon';

  @override
  String get waypointNote => 'Note (optional)';

  @override
  String get onlyThisPhone =>
      'Only you can see it. It is not sent to other people.';

  @override
  String get saveWaypoint => 'Save';

  @override
  String get waypointFailed =>
      'This waypoint could not be saved. Is there free space on the phone?';

  @override
  String get deleteWaypointFailed =>
      'This waypoint could not be deleted. Please try again.';

  @override
  String get deleteWaypointNote => 'This cannot be undone.';

  @override
  String get edit => 'Edit';

  @override
  String get waypointMade => 'Set on';

  @override
  String get whoSees => 'Who can see it';

  @override
  String get onlyMe => 'Only me';

  @override
  String get waypointNotSent =>
      'Saved, but not sent. Please check the connection and the team.';

  @override
  String get maybeNotThere => 'The team may not have received this.';

  @override
  String get sentByOther =>
      'Another of your devices sent this. Connect that one to change it for the team.';

  @override
  String get deleteMineNote =>
      'If you delete it only on your map, you cannot delete it for the team later.';

  @override
  String get stillElsewhere =>
      'Deleted for this team. Another team still has it, or another of your devices sent it too. So it stays on your map.';

  @override
  String endUnheard(String name) {
    return 'Nobody was heard when \"$name\" was deleted. The team may still see it.';
  }

  @override
  String get sendToTeam => 'Send to the team';

  @override
  String get sendToTeamAsk => 'Send it to the team?';

  @override
  String sendsExact(String team) {
    return 'Sends the exact place by radio to everybody in the team \"$team\".';
  }

  @override
  String theTeam(String team) {
    return 'Team \"$team\"';
  }

  @override
  String shortened(String text) {
    return 'A radio message has little room. The team sees: $text';
  }

  @override
  String get anotherTeam => 'Another of your teams';

  @override
  String get waypointSent => 'Status';

  @override
  String get untilTomorrow => 'Tomorrow';

  @override
  String get untilDays => '3 days';

  @override
  String get oldVersion =>
      'The team still sees it as it was before your change.';

  @override
  String get sendWhenConnected =>
      'You can send it to the team when your device is connected.';

  @override
  String get sendNotPublic =>
      'Waypoints cannot be sent on this public channel. Everybody nearby could read the exact place.';

  @override
  String get saveAndSend => 'Save and send to the team';

  @override
  String get changeStays =>
      'The change is not sent. The team still sees it as it was before.';

  @override
  String get deleteForTeam => 'Delete for the whole team';

  @override
  String get deleteOnlyMine => 'Delete only on my map';

  @override
  String get deleteTeamNote =>
      'It may stay on the map of people the radio does not reach.';

  @override
  String get deleteTeamHow =>
      'To delete it for the team as well, connect the device that sent it.';

  @override
  String get deleteTeamFailed =>
      'Not deleted for the team. Please check the connection and the team, and try again.';

  @override
  String get otherTeamKeeps =>
      'Another of your teams still sees it. If you delete it here, you cannot delete it there later.';

  @override
  String get waypointBy => 'Set by';

  @override
  String get waypointUntil => 'Shown until';

  @override
  String get untilToday => 'Today';

  @override
  String get untilNone => 'No end';

  @override
  String get keepForMe => 'Keep for me';

  @override
  String get hideWaypoint => 'Hide';

  @override
  String get waypointOver => 'No longer on the map';

  @override
  String get keptForMe =>
      'Kept. Only you can see this copy, and it does not end.';

  @override
  String get hiddenWaypoint =>
      'Hidden. To see it again, tap it in the messages.';

  @override
  String get kindPlace => 'Place';

  @override
  String get kindMeeting => 'Meeting';

  @override
  String get kindParking => 'Parking';

  @override
  String get kindCamp => 'Camp';

  @override
  String get kindToilet => 'Toilet';

  @override
  String get kindSummit => 'Summit';

  @override
  String get kindView => 'View';

  @override
  String get kindWater => 'Water';

  @override
  String get kindDanger => 'Danger';

  @override
  String get kindHut => 'Hut';

  @override
  String get kindTrap => 'Trap';

  @override
  String get kindAnimal => 'Animal';

  @override
  String ownRough(String distance) {
    return 'Your position can be wrong by about $distance.';
  }

  @override
  String get leaveUnsaved => 'Leave without saving?';

  @override
  String get leaveIt => 'Leave';

  @override
  String get goOn => 'Keep editing';

  @override
  String get errorAskTitle => 'Something went wrong';

  @override
  String get errorAsk =>
      'There was an error in the app. May the app send error reports to Karida, this time and in the future? They help us to fix problems.';

  @override
  String get errorAskYes => 'Send reports';

  @override
  String get errorAskNo => 'Do not send';

  @override
  String get errorReports => 'Send error reports';

  @override
  String get errorReportsNote =>
      'A report holds the kind of error, where in the app and when it happened, the app version, the phone model and the version of its system. Never places, names, messages or keys. Karida receives it through the service Sentry. As with every internet connection, Sentry sees the IP address, but it is not saved with the report. Without internet the report waits on your phone.';

  @override
  String get searchPlace => 'Search for a place';

  @override
  String get searchHint => 'Mountain, hut, station ...';

  @override
  String get searchClear => 'Clear';

  @override
  String get searchAbout =>
      'Mountains, huts, stations, towns and more in Japan, but no addresses. The search needs the internet.';

  @override
  String get searchNothing => 'No place found. Addresses cannot be searched.';

  @override
  String get searchSimilar => 'Nothing has exactly this name. Similar names:';

  @override
  String searchCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count places found',
      one: '1 place found',
    );
    return '$_temp0';
  }

  @override
  String get searchFailed => 'The search did not work. Do you have internet?';

  @override
  String placeKind(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'peak': 'Mountain',
      'pass': 'Pass',
      'ridge': 'Ridge',
      'valley': 'Valley',
      'cape': 'Cape',
      'bay': 'Bay or strait',
      'beach': 'Beach',
      'spring': 'Spring',
      'onsen': 'Hot spring',
      'cave': 'Cave',
      'rock': 'Rock',
      'wetland': 'Wetland',
      'lake': 'Lake or pond',
      'waterfall': 'Waterfall',
      'dam': 'Dam',
      'river': 'River or stream',
      'hut': 'Hut or shelter',
      'camp': 'Campsite',
      'viewpoint': 'Viewpoint',
      'sight': 'Sight',
      'island': 'Island',
      'town': 'Town',
      'hamlet': 'Small place',
      'castle': 'Castle',
      'lighthouse': 'Lighthouse',
      'station': 'Station',
      'ski': 'Ski area',
      'park': 'Nature park',
      'trail': 'Hiking route',
      'cycling': 'Cycle route',
      'other': 'Place',
    });
    return '$_temp0';
  }

  @override
  String get tryDemo => 'Try without a device';

  @override
  String get tryDemoNote =>
      'A demo with made-up people. Nothing is sent by radio.';

  @override
  String get demoLine => 'Demo: nothing sent by radio';

  @override
  String get demoDevice => 'Made-up device';

  @override
  String get endDemo => 'End demo';

  @override
  String get endDemoNote =>
      'Messages and teams of the demo are deleted when you end it or the app closes. Your waypoints and saved map areas stay.';

  @override
  String get demoInvite =>
      'You are in the demo. Do not use this invitation with a real device.';

  @override
  String get demoChange =>
      'In the demo only the made-up device changes. It has nothing to do with real teams, and no position is sent.';

  @override
  String get useDemoInvitation => 'Use the demo invitation';

  @override
  String get recordTrack => 'Record my track';

  @override
  String get tracks => 'Tracks';

  @override
  String get tracksEmpty =>
      'Record the way you walk, for example on a hike. Tracks are not sent to other people.';

  @override
  String get trackPlaceOnly =>
      'Location in the background only while recording';

  @override
  String get trackPlaceOnlyMore => 'From start to finish, not while paused.';

  @override
  String get trackStays => 'Stays on this phone';

  @override
  String get trackStaysMore => 'Not sent by radio or internet.';

  @override
  String get trackBattery => 'Uses more battery';

  @override
  String get trackBatteryMore => 'Take a power bank for a long day.';

  @override
  String get startRecording => 'Start recording';

  @override
  String get trackRunning => 'Recording your track';

  @override
  String get trackPaused => 'Recording paused';

  @override
  String get trackStopped => 'Recording interrupted';

  @override
  String get trackTimeWord => 'Time';

  @override
  String get trackDistance => 'Distance';

  @override
  String get trackPause => 'Pause';

  @override
  String get trackContinue => 'Continue';

  @override
  String get trackFinish => 'Finish';

  @override
  String get trackSaved => 'Track saved';

  @override
  String get trackDone => 'Done';

  @override
  String get trackNothing =>
      'No position was found, so there is no track to keep.';

  @override
  String get trackStoppedTitle => 'The recording was interrupted';

  @override
  String trackStoppedText(String time) {
    return 'Your track until $time is saved. Nothing has been recorded since.';
  }

  @override
  String get continueRecording => 'Continue recording';

  @override
  String get finishHere => 'Finish here';

  @override
  String get paceTitle => 'How exactly?';

  @override
  String get paceDetailed => 'Detailed';

  @override
  String get paceDetailedNote => 'Follows small bends too.';

  @override
  String get paceBalanced => 'Balanced';

  @override
  String get paceBalancedNote => 'Small bends can be missing.';

  @override
  String get paceLong => 'Long battery';

  @override
  String get paceLongNote =>
      'A simpler line, and a distance that is a little too short.';

  @override
  String get paceDevice => 'Same as my device';

  @override
  String get paceDeviceNote => 'Read from your device.';

  @override
  String get paceDeviceRough =>
      'Read from your device. The line will be rough: bends are cut off, and the distance is too short.';

  @override
  String get paceDeviceNone =>
      'Connect your device first, so that the app can read its settings.';

  @override
  String paceDeviceRare(String time) {
    return 'Your device looks for its position, or sends it, less often than every $time. That is not enough for a track.';
  }

  @override
  String paceValues(String time, int metres) {
    return 'Every $time, points at least $metres m apart';
  }

  @override
  String paceRest(String time) {
    return 'While you stand still, the recording rests and looks for your position less often, to save battery. A point is then kept about every $time.';
  }

  @override
  String trackSeconds(int seconds) {
    return '$seconds s';
  }

  @override
  String get trackResting => 'Recording, resting';

  @override
  String get trackRestingNote =>
      'You are standing still, so the recording rests and looks for your position less often. It goes on as before when you move.';

  @override
  String trackRestingLine(String line) {
    return '$line. Resting until you move.';
  }

  @override
  String get trackLocationUse =>
      'Karida Mesh uses your location to record your track, even when the app is closed or not in use.';

  @override
  String get paceDeviceFixed =>
      'Your device sends its position at fixed times, however far you move. That does not fit a track.';

  @override
  String paceDeviceFar(int metres) {
    return 'Your device waits for more than $metres m before it sends a new position. That is too far apart for a track.';
  }

  @override
  String get trackUnseenNote =>
      'The recording rests, and the phone finds no good position at the moment. That is normal in a building. It goes on when you move.';

  @override
  String trackUnseenLine(String line) {
    return '$line. Resting, looking for your position.';
  }

  @override
  String paceHours(int hours) {
    return '$hours h';
  }

  @override
  String get trackOff =>
      'Location is switched off on this phone, so nothing is being recorded.';

  @override
  String get trackSearching => 'Looking for your position';

  @override
  String get trackOffShort => 'Not recording: location is off';

  @override
  String get trackFull =>
      'The track cannot be saved. Is there free space on the phone?';

  @override
  String get trackExact =>
      'A track needs your exact location. In the settings of your phone, please allow the precise location for this app.';

  @override
  String get trackRefused =>
      'The recording could not be started. Please try again.';

  @override
  String get saverTitle => 'Battery saver is on';

  @override
  String get saverText =>
      'With the screen off, your phone may then give no positions, and parts of your track would be missing. You can switch battery saver off in the settings of your phone.';

  @override
  String get startAnyway => 'Start anyway';

  @override
  String trackOf(String day) {
    return 'Track of $day';
  }

  @override
  String trackMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String trackHours(int hours, int minutes) {
    return '$hours h $minutes min';
  }

  @override
  String trackLine(String distance, String time) {
    return '$distance, $time';
  }

  @override
  String trackFromTo(String day, String from, String to) {
    return '$day, $from to $to';
  }

  @override
  String get renameTrack => 'Change name';

  @override
  String get renameFailed =>
      'The name could not be saved. Is there free space on the phone?';

  @override
  String get deleteTrackFailed =>
      'This track could not be deleted. Please try again.';

  @override
  String get shareGpx => 'Share as GPX file';

  @override
  String get shareTrackAsk => 'Share this track?';

  @override
  String get shareTrackNote =>
      'The file contains the exact places and times. Whoever gets it can see when you were where.';

  @override
  String get shareWaypointsAsk => 'Share all waypoints?';

  @override
  String get shareWaypointsNote =>
      'The file contains the exact place, name and note of every waypoint.';

  @override
  String get chooseApp => 'Choose an app';

  @override
  String get shareFailed =>
      'The file could not be made. Is there free space on the phone?';

  @override
  String get backup => 'Save in Karida Cloud';

  @override
  String get backupQuestion => 'Save your waypoints and tracks in Karida Cloud';

  @override
  String get backupNewPhone => 'Still there with a new phone';

  @override
  String get backupOnlyYou => 'Shown only to you';

  @override
  String get backupOnlyYouNote => 'Karida stores the data for you.';

  @override
  String get backupNotSaved => 'Not saved';

  @override
  String get backupNot => 'Positions of others, messages, keys of your teams';

  @override
  String backupCount(int w, int n) {
    String _temp0 = intl.Intl.pluralLogic(
      w,
      locale: localeName,
      other: '$w waypoints',
      one: '1 waypoint',
    );
    String _temp1 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n tracks',
      one: '1 track',
    );
    return '$_temp0, $_temp1';
  }

  @override
  String get backupEmpty => 'What you have saved before comes to this phone';

  @override
  String backupWaypoints(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n waypoints',
      one: '1 waypoint',
    );
    return '$_temp0';
  }

  @override
  String backupTracks(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n tracks',
      one: '1 track',
    );
    return '$_temp0';
  }

  @override
  String get backupWhat => 'What is saved';

  @override
  String get backupWhatMore =>
      'The exact places and times of your waypoints and tracks, with their names and notes';

  @override
  String backupHere(String what) {
    return 'On this phone: $what';
  }

  @override
  String get backupNotNow => 'Not now';

  @override
  String get backupLater => 'You can change this at any time';

  @override
  String get backupOther =>
      'Somebody else was signed in on this phone before. Save only if the waypoints and tracks on it are yours.';

  @override
  String get backupOtherAsk => 'Save what is on this phone in your account?';

  @override
  String get backupOtherYes => 'Save';

  @override
  String get backupOff => 'Off';

  @override
  String get backupDeleted =>
      'Off. What was saved has been deleted in Karida Cloud. Everything on this phone is still here.';

  @override
  String get backupDeleting => 'Deleting…';

  @override
  String get backupChecking => 'Looking for changes…';

  @override
  String backupRunning(int n) {
    return 'Saving… $n left';
  }

  @override
  String backupWaits(int n) {
    return '$n not saved yet';
  }

  @override
  String backupWaitsNet(int n) {
    return '$n not saved yet. The app tries again by itself.';
  }

  @override
  String get backupLoading =>
      'Some tracks from your other phone are still on their way';

  @override
  String get backupSoon => 'Not checked yet';

  @override
  String backupSaved(String when) {
    return 'All saved, $when';
  }

  @override
  String backupRefused(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Karida Cloud could not save $n of them. There may be too many.',
      one: 'Karida Cloud could not save 1 of them. There may be too many.',
    );
    return '$_temp0';
  }

  @override
  String get backupStops =>
      'If you switch it off, this phone stops saving. What is already saved stays.';

  @override
  String get backupDelete => 'Delete what is saved';

  @override
  String get backupDeleteAsk => 'Delete everything saved in Karida Cloud?';

  @override
  String get backupDeleteNote =>
      'This deletes all waypoints and tracks there, also those from your other phones, and switches saving off. What is on your phones stays there. This cannot be undone.';

  @override
  String get backupGone => 'Deleted in Karida Cloud';

  @override
  String get backupDeleteFailed =>
      'It could not be deleted. Saving is off. Please try again with internet.';

  @override
  String get backupAsk => 'Save your waypoints and tracks?';

  @override
  String get backupBefore =>
      'The app loads your plans and keeps them on this phone. You choose whether your waypoints and tracks are saved in Karida Cloud. Messages, teams and positions of others are not.';

  @override
  String get backupSignOut =>
      'Saving in Karida Cloud stops until you sign in again.';

  @override
  String get backupWithAccount =>
      'This also deletes your waypoints and tracks in Karida Cloud. Those on your phones stay.';

  @override
  String get backupIntro =>
      'This is the same account as in Karida Cloud. You need it only to see your plans here and to save in Karida Cloud. Everything else in this app works without it.';

  @override
  String get backupDeletesLater =>
      'It is deleted in Karida Cloud only when you save from this phone again. To be sure, delete it on the website too.';

  @override
  String get trackNotHere =>
      'The way of this track has not arrived on this phone yet.';

  @override
  String get trackPart =>
      'Only a part of this track has arrived on this phone.';

  @override
  String get trackGone => 'This track was deleted on another phone.';

  @override
  String get backupDeletesOther =>
      'Somebody else saved this in their Karida Cloud. It may stay there, and that person can delete it on the website.';

  @override
  String backupPartial(int n, String when) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n tracks are not complete on this phone.',
      one: '1 track is not complete on this phone.',
    );
    return 'Saved, $when. $_temp0';
  }

  @override
  String get backupDeletesToo =>
      'It is also deleted in Karida Cloud and on your other phones.';

  @override
  String get backupTrack => 'Only for you';

  @override
  String get backupTrackMore =>
      'Saved on this phone, and when finished also in Karida Cloud. It is shown only to you.';

  @override
  String get recordsAndPlans => 'Records and plans';

  @override
  String get plans => 'Plans';

  @override
  String get plan => 'Plan';

  @override
  String planNext(String day, String name) {
    return 'Next: $day, $name';
  }

  @override
  String get plansSignIn => 'Sign in to see them here';

  @override
  String get plansComing => 'Coming up';

  @override
  String get plansOther => 'No date, or over';

  @override
  String get planNoDay => 'No date';

  @override
  String planPoints(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n points',
      one: '1 point',
    );
    return '$_temp0';
  }

  @override
  String planLines(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n lines',
      one: '1 line',
    );
    return '$_temp0';
  }

  @override
  String planAreas(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n areas',
      one: '1 area',
    );
    return '$_temp0';
  }

  @override
  String planAnd(String a, String b) {
    return '$a, $b';
  }

  @override
  String planLength(String distance) {
    return 'About $distance';
  }

  @override
  String get planEmpty => 'Nothing is drawn yet';

  @override
  String plansHere(String when) {
    return 'All are on this phone and open without a signal. Last checked: $when';
  }

  @override
  String plansToday(String time) {
    return 'today, $time';
  }

  @override
  String get plansLoading => 'Loading your plans…';

  @override
  String get plansNotLoaded =>
      'Your plans could not be loaded completely. This needs the internet.';

  @override
  String get plansWhere =>
      'You make and change plans in Karida Cloud, best on a big screen.';

  @override
  String get plansNone => 'No plans yet';

  @override
  String get plansIntro => 'Plan at home, look outdoors';

  @override
  String get plansIntroMore =>
      'A plan you draw in Karida Cloud appears on the map of this phone, also without a signal.';

  @override
  String get plansWithout => 'Everything else works without signing in.';

  @override
  String get planShow => 'Show on the map';

  @override
  String get planHere => 'The plan is on this phone';

  @override
  String get planMapHere => 'The map of this area is too';

  @override
  String get planMapMissing => 'The map of this area is not';

  @override
  String get planMapPartly => 'The map of this area is not complete yet';

  @override
  String get planMapWhy =>
      'Without a signal, the map behind the plan stays empty.';

  @override
  String planMapSave(int mb) {
    return 'Save the map (about $mb MB)';
  }

  @override
  String get planMapLarge =>
      'The plan is larger than one saved map. Save its parts one by one.';

  @override
  String get planGone => 'This plan is no longer in Karida Cloud.';

  @override
  String planAsOf(String when) {
    return 'Plan, as of $when';
  }

  @override
  String get planNotSent => 'Not sent yet';

  @override
  String get planSendRest => 'The rest of the plan is not sent.';

  @override
  String get planOldPlace => 'Old place';

  @override
  String planOldPlaceOf(String name) {
    return '$name (old place)';
  }

  @override
  String get planNotHere => 'The plan of this point is not on this phone.';

  @override
  String get planMoved =>
      'The place was changed in the plan. The team still sees the old one.';

  @override
  String get planPointGone =>
      'This point is no longer in the plan. The team still sees it.';

  @override
  String get planSentChanged =>
      'The point was changed in the plan. The team still sees it as it was before.';

  @override
  String get planEndHow =>
      'To delete it for the team, connect the device that sent it.';

  @override
  String get planSignOut =>
      'Your plans are removed from this phone. They stay in Karida Cloud. Maps you have saved stay on this phone.';
}
