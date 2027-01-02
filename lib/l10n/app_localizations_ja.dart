// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Japanese (`ja`).
class L10nJa extends L10n {
  L10nJa([String locale = 'ja']) : super(locale);

  @override
  String get tabMessages => 'メッセージ';

  @override
  String get tabTeam => 'チーム';

  @override
  String get tabDevices => 'デバイス';

  @override
  String get linkNone => 'デバイスは未登録です';

  @override
  String get linkOff => '未接続';

  @override
  String get linkConnecting => '接続しています…';

  @override
  String get linkReading => '情報を読み込んでいます…';

  @override
  String get linkReady => '接続済み';

  @override
  String get linkWaiting => '見つかりません。近づくと自動でつながります';

  @override
  String get linkFailed => '接続できませんでした';

  @override
  String battery(int level) {
    return '電池 $level%';
  }

  @override
  String get batteryPlugged => '充電中';

  @override
  String get teamEverybody => 'チーム全員';

  @override
  String get toOnePerson => 'ひとりへ';

  @override
  String get standardChannel => '公開チャンネル';

  @override
  String get standardChannelNote => '近くでMeshtasticを使っている人なら誰でも読めます。';

  @override
  String get quickOk => '了解';

  @override
  String get quickArrived => '着きました';

  @override
  String get quickBreak => '休憩します';

  @override
  String get writeMessage => 'メッセージを書く';

  @override
  String get send => '送信';

  @override
  String get noEmergency => '110番や119番への通報はできません。';

  @override
  String get tooLong => '1回で送れる長さを超えています';

  @override
  String get connectToSend => '送信するには、デバイスとつないでください。';

  @override
  String get notSetUp => 'このデバイスは、まだ送信できる設定になっていません。';

  @override
  String get noMessages => 'メッセージはまだありません';

  @override
  String get personMenu => '報告・ブロック';

  @override
  String get block => 'ブロック';

  @override
  String get blockPerson => 'この人をブロック';

  @override
  String blockAsk(String name) {
    return '$nameをブロックしますか？';
  }

  @override
  String get blockWhat =>
      'この人からのメッセージと通知が表示されなくなります。相手には知らされません。地図には引き続き表示されます。「チーム」タブからいつでも解除できます。';

  @override
  String get blockLimit =>
      'ブロックは、このスマートフォンのアプリの表示だけに働きます。相手が別のデバイスを使うときは、そのデバイスもブロックしてください。ブロックした人もチームには残るので、チームに送ったメッセージは相手のデバイスにも届きます。デバイスで位置を共有していれば、位置も届きます。チームから完全に外したいときは、新しいチームを作り、ほかの人だけを招待してください。';

  @override
  String get blockedTag => 'ブロック中';

  @override
  String get blockedNote => 'この人をブロックしています。相手からのメッセージは表示されません。';

  @override
  String get unblock => 'ブロックを解除';

  @override
  String get blockedPeople => 'ブロックした人';

  @override
  String get nobodyBlocked => 'ブロックしている人はいません。';

  @override
  String get reportMessage => 'このメッセージを報告';

  @override
  String get reportPerson => 'この人を報告';

  @override
  String get reportTitle => 'Karidaに報告';

  @override
  String reportWhat(String address) {
    return 'メールアプリが開き、$address宛ての下書きが表示されます。下書きには、相手の名前、選んだメッセージとその日時、アプリのバージョンが入ります。内容は変更できます。ご自身で送信するまで、何も送られません。';
  }

  @override
  String get reportLimit =>
      'Karidaはメッセージのコピーを持っていないため、メッセージを削除したり、相手をチームから外したりすることはできません。この人のメッセージを見たくないときは、ブロックしてください。';

  @override
  String get reportDanger => '身の危険を感じるときは、警察（110番）に連絡してください。';

  @override
  String get reportWrite => 'メールを書く';

  @override
  String get reportSubject => 'Karida Mesh：報告';

  @override
  String get reportQuestion => 'どのようなことがありましたか？';

  @override
  String reportName(String name) {
    return '相手：$name';
  }

  @override
  String get reportNoName => '名前は不明';

  @override
  String reportText(String text) {
    return 'メッセージ：$text';
  }

  @override
  String reportTime(String time) {
    return '日時：$time';
  }

  @override
  String get noEmailApp => 'メールアプリが見つかりません';

  @override
  String noEmailAppNote(String address) {
    return '次の内容を、パソコンなどから$addressに送ってください。';
  }

  @override
  String get copyText => 'コピー';

  @override
  String get rulesTitle => 'メッセージのルール';

  @override
  String get rulesIntro => 'お互いに気持ちよく使えるよう、次のような内容は送らないでください。';

  @override
  String get ruleThreats => '脅し、嫌がらせ、いじめ、差別';

  @override
  String get ruleSexual => '性的な内容、子どもを傷つける内容';

  @override
  String get ruleIllegal => '法律に反する内容';

  @override
  String get rulePrivate => '本人の同意を得ていない個人情報';

  @override
  String get rulesHelp => 'メッセージの横のボタンから、Karidaへの報告や、相手のブロックができます。';

  @override
  String get rulesAgree => '同意して送信';

  @override
  String get contact => 'お問い合わせ';

  @override
  String get dSending => '送信しています';

  @override
  String get dSent => '送信しました';

  @override
  String get dPassedOn => '仲間のデバイスが中継しました';

  @override
  String get dReceived => '相手のデバイスに届きました';

  @override
  String get dFailedTeam => 'ほかのデバイスから反応がありません';

  @override
  String get dFailedPerson => '相手のデバイスに届いたか確認できません';

  @override
  String get sendAgain => 'もう一度送る';

  @override
  String get people => '受信したデバイス';

  @override
  String get noPeople => 'まだ誰からも受信していません';

  @override
  String get justNow => 'たった今受信';

  @override
  String minutesAgo(int n) {
    return '$n分前に受信';
  }

  @override
  String hoursAgo(int n) {
    return '$n時間前に受信';
  }

  @override
  String daysAgo(int n) {
    return '$n日前に受信';
  }

  @override
  String get neverHeard => '受信時刻は不明';

  @override
  String get noKeyTitle => 'まだ送れません';

  @override
  String noKey(String name) {
    return '$nameの鍵をまだ受け取っていません。このまま送ると、ほかの人にも読めてしまいます。鍵はふつう、しばらくすると自動で届きます。';
  }

  @override
  String get close => '閉じる';

  @override
  String get myDevices => '自分のデバイス';

  @override
  String get addDevice => 'デバイスを追加';

  @override
  String get connect => 'つなぐ';

  @override
  String get disconnect => '切断する';

  @override
  String connectNamed(String name) {
    return '$nameにつなぐ';
  }

  @override
  String get connectedNow => '接続済み';

  @override
  String get batteryName => '電池';

  @override
  String get allDetails => 'すべての情報';

  @override
  String get otherDevice => 'ほかのデバイス';

  @override
  String get model => '機種';

  @override
  String get firmware => 'ファームウェア';

  @override
  String get region => '地域';

  @override
  String get radio => '無線の設定';

  @override
  String get regionJp => '日本';

  @override
  String slot(String preset, int slot) {
    return '$preset・スロット$slot';
  }

  @override
  String get noDevicesTitle => 'デバイスをつなぎましょう';

  @override
  String get noDevices => 'T1000-Eの電源を入れて、スマートフォンの近くに置いてください。';

  @override
  String get findDevice => 'デバイスを探す';

  @override
  String get found => '見つかったデバイス';

  @override
  String get searching => '探しています';

  @override
  String get veryNear => 'すぐ近く';

  @override
  String get near => '近く';

  @override
  String get far => '少し離れています';

  @override
  String get pinHelp => '番号を聞かれたら、次の6桁を入力します（変更した場合はその番号）。';

  @override
  String get otherApp => '見つからないときは、ほかのアプリとの接続を切ってください。デバイスが同時につながるアプリは1つだけです。';

  @override
  String get btProblem => 'Bluetoothがオフか、このアプリに許可されていません。スマートフォンの設定を確認してください。';

  @override
  String get pairingFailed => '番号を確認できませんでした。もう一度お試しください。';

  @override
  String get connectFailed => 'デバイスから応答がありません。電源が入っていて、近くにあるか確認してください。';

  @override
  String get notifyChannel => '新着メッセージ';

  @override
  String notifyMore(int n) {
    return 'ほかに新着$n件';
  }

  @override
  String unread(int n) {
    return '新着$n件';
  }

  @override
  String get noKeyNow => 'この人の鍵がデバイスにないため、いまは送れません。';

  @override
  String get joinTeam => 'チームに参加';

  @override
  String get invite => '招待する';

  @override
  String get joinHint => '招待のQRコードを読み取るか、リンクを貼り付けてください。';

  @override
  String get noCamera => 'カメラを使えません。代わりにリンクを貼り付けてください。';

  @override
  String get cameraRefused =>
      'カメラの使用が許可されていません。スマートフォンの設定で許可するか、リンクを貼り付けてください。';

  @override
  String get pasteLink => 'リンクを貼り付ける';

  @override
  String get nothingToPaste => '招待のリンクが見つかりません。先にリンクをコピーしてください。';

  @override
  String get notAnInvitation => 'これはチームへの招待ではありません。';

  @override
  String get linkDamaged => 'この招待は正しく読み取れません。もう一度送ってもらってください。';

  @override
  String get otherCountry =>
      'この招待には、外国向けの無線設定が入っています。このアプリで設定できるのは日本向けだけなので、何も変更していません。';

  @override
  String get unusualRadio => 'この招待の無線設定には、このアプリが対応していません。何も変更していません。';

  @override
  String get deviceNeeded => '先にデバイスとつないでください。';

  @override
  String joinQuestion(String team) {
    return '「$team」に参加しますか？';
  }

  @override
  String useQuestion(String team) {
    return '「$team」に切り替えますか？';
  }

  @override
  String alreadyIn(String team) {
    return 'デバイスはすでに「$team」になっています。';
  }

  @override
  String staysOn(String names) {
    return 'デバイスに残るチーム：$names。このアプリに表示・通知されるのは、使用中のチームのメッセージだけです。';
  }

  @override
  String goesAway(String names) {
    return 'デバイスから削除されるチーム：$names。もう一度参加するには、新しい招待が必要です。';
  }

  @override
  String radioChanges(String radio) {
    return '無線の設定が「$radio」に変わります。前の設定を使っている人とは、つながらなくなります。';
  }

  @override
  String positionExact(String team) {
    return '正確な位置を送る相手：$team';
  }

  @override
  String positionRough(String team, String distance) {
    return '位置を送る相手：$team（精度は約$distance）';
  }

  @override
  String get positionNone => '位置はどのチームにも送られません。';

  @override
  String toInternet(String names) {
    return 'メンバーがメッセージや位置をインターネットに中継できるチーム：$names';
  }

  @override
  String get restartNote => 'このあとデバイスが再起動します。1分ほどかかります。';

  @override
  String get join => '参加する';

  @override
  String get useTeam => '使う';

  @override
  String get cancel => 'キャンセル';

  @override
  String get noRadioYet =>
      'このデバイスにはまだ無線の設定がなく、この招待にも入っていません。「新しいデバイス用」の招待を送ってもらってください。';

  @override
  String get noPlace => 'デバイスに、これ以上チームを追加できません。';

  @override
  String get unknownRadio => 'デバイスの無線設定が特殊なため、参加すると何が変わるかを確認できません。何も変更していません。';

  @override
  String get changing => 'デバイスを設定しています';

  @override
  String get changingNote => 'デバイスをスマートフォンの近くに置き、アプリを開いたままにしてください。';

  @override
  String joined(String team) {
    return '「$team」に参加しました';
  }

  @override
  String get joinedNote => '新しい設定がデバイスに保存されました。';

  @override
  String get undone => '元の設定に戻しました。';

  @override
  String get undoneNote => 'デバイスの設定を読み取って確認しました。';

  @override
  String get undo => '元に戻す';

  @override
  String get undoNote => 'このページを開いている間は、元に戻せます。';

  @override
  String get undoRestarts => '元に戻すときはデバイスが再起動し、1分ほどかかります。';

  @override
  String get writeUnchanged => '設定できませんでした。デバイスは元の設定のままです。';

  @override
  String get writeUnsure => '設定できたかどうかを確認できませんでした。デバイスを近くに置いて、もう一度お試しください。';

  @override
  String get tryAgain => 'もう一度試す';

  @override
  String get done => '完了';

  @override
  String inviteTo(String team) {
    return '「$team」への招待';
  }

  @override
  String get inviteWarning =>
      'このコードを持っている人は、チームのメッセージと位置を見ることができます。チームに入れたい人にだけ見せてください。';

  @override
  String inviteRadio(String radio) {
    return 'チーム全員が同じ無線設定にする必要があります：$radio';
  }

  @override
  String get forNewDevice => '新しいデバイス用';

  @override
  String get forNewDeviceNote =>
      '公式のMeshtasticアプリでも無線設定が反映されます。相手のデバイスにあるほかのチームは、すべて削除されます。';

  @override
  String get whichApp => '相手が使うアプリ';

  @override
  String get forKaridaMesh =>
      '相手のスマートフォンに公式のMeshtasticアプリしか入っていないときは、「Meshtastic」を選んでください。';

  @override
  String get forMeshtastic =>
      '公式のMeshtasticアプリ用のQRコードとリンクです。Karida Meshでも使えます。';

  @override
  String get invitationWaits =>
      'デバイスとつながると、参加したときに変わる内容がここに表示されます。確認して参加するまで、何も変更されません。';

  @override
  String get shareLink => 'リンクを送る';

  @override
  String get cannotInvite => '公開チャンネルに招待は必要ありません。近くの人なら誰でも読めます。';

  @override
  String get qrLabel => '招待のQRコード';

  @override
  String get otherTeams => 'デバイスにあるほかのチーム';

  @override
  String slotOnly(String preset, int slot) {
    return '日本・$preset・スロット$slot';
  }

  @override
  String get onlyT1000 => 'このアプリで設定を変更できるのは、SenseCAP T1000-Eだけです。';

  @override
  String get removeTeam => 'チームを削除';

  @override
  String removeQuestion(String team) {
    return '「$team」を削除しますか？';
  }

  @override
  String get remove => '削除';

  @override
  String removed(String team) {
    return '「$team」を削除しました';
  }

  @override
  String get removedNote =>
      'デバイスの設定を読み取って確認しました。デバイスの再起動後にこのチームがまた表示されるときは、もう一度削除してください。';

  @override
  String removeNamed(String team) {
    return '「$team」を削除';
  }

  @override
  String teamInUse(String team) {
    return '「$team」は使用中です。先にほかのチームに切り替えてください。';
  }

  @override
  String get changedElsewhere =>
      'デバイスの設定が別の方法でも変更されたため、ここでは元に戻したり、もう一度試したりできません。';

  @override
  String teamGone(String team) {
    return '「$team」はデバイスにはもうありません。';
  }

  @override
  String get messagesStay => 'これまでのメッセージはこのスマートフォンに残りますが、アプリには表示されません。';

  @override
  String addedToo(String names) {
    return '一緒に追加されるチーム：$names';
  }

  @override
  String publicToo(String names) {
    return '近くの人なら誰でもメッセージを読めるチーム：$names';
  }

  @override
  String get startsSending => 'デバイスの送信が現在オフになっています。参加すると、オンに変わります。';

  @override
  String noRadioInLink(String radio) {
    return 'この招待には、チームの無線設定が入っていません。デバイスの設定は「$radio」のままです。誰ともつながらないときは、チームの無線設定を確認してください。';
  }

  @override
  String newOne(String name) {
    return '$name（新しいチーム）';
  }

  @override
  String oldOne(String name) {
    return '$name（デバイスにあるチーム）';
  }

  @override
  String get unnamedTeam => '名前のないチーム';

  @override
  String get createTeam => 'チームを作る';

  @override
  String get createHint => '新しいチームに名前を付けてください。そのあと、QRコードやリンクで仲間を招待できます。';

  @override
  String get teamNameLabel => 'チームの名前';

  @override
  String get teamNameRoom => '全角は3文字まで、半角の英数字は11文字までです。全角1文字は、半角3文字分になります。';

  @override
  String teamNameUsed(int used, int max) {
    return '$max文字分のうち$used文字分を使用';
  }

  @override
  String get teamNameTooLong => '名前が長すぎます。全角は3文字まで、半角の英数字は11文字までです。';

  @override
  String get teamNameReserved => 'この名前は、デバイスが別の用途に使っています。ほかの名前にしてください。';

  @override
  String get deviceOtherCountry =>
      'デバイスが外国向けの設定になっています。このアプリで設定できるのは日本向けだけなので、何も変更していません。';

  @override
  String get deviceUnusualRadio =>
      'デバイスの無線設定にこのアプリが対応していないため、チームを作れません。何も変更していません。';

  @override
  String get next => '次へ';

  @override
  String createQuestion(String team) {
    return '「$team」を作りますか？';
  }

  @override
  String get create => '作る';

  @override
  String get newKeyNote => 'このチーム専用の新しい鍵を作ります。メッセージと位置を見られるのは、招待した人だけです。';

  @override
  String radioStays(String radio) {
    return '無線の設定は変わりません：$radio';
  }

  @override
  String radioFirst(String radio) {
    return 'デバイスにはまだ無線の設定がありません。次の設定にします：$radio';
  }

  @override
  String get switchBack => 'チームの画面から、いつでも元のチームに切り替えられます。';

  @override
  String get createdNote => '新しいチームをデバイスに保存しました。いま、このチームを使用中です。';

  @override
  String get undoFailed => '元に戻せませんでした。デバイスは新しい設定のままです。';

  @override
  String get writePartly => '設定の途中で失敗し、変更の一部がデバイスに届きませんでした。もう一度お試しください。';

  @override
  String nowInUse(String team) {
    return 'デバイスは現在「$team」を使用しています。';
  }

  @override
  String nowUnsaved(String team) {
    return 'デバイスは現在「$team」を使用していますが、保存されていない可能性があります。再起動すると変わることがあります。';
  }

  @override
  String get nowUnknown => '現在デバイスとつながっていないため、設定の状態を確認できません。';

  @override
  String get tabMap => '地図';

  @override
  String get mapPeople => 'ほかの人の位置はまだ届いていません';

  @override
  String get mapFailed => '地図を読み込めません';

  @override
  String get mapType => '地図の種類';

  @override
  String get mapKarida => 'Karidaの地図';

  @override
  String get mapPhoto => '航空写真';

  @override
  String get mapGsi => '地理院の地図';

  @override
  String get photoNames => '名前と登山道を重ねる';

  @override
  String get photoNamesNote => '等高線も表示します';

  @override
  String get view3d => '立体で表示';

  @override
  String get view2d => '平面で表示';

  @override
  String get northUp => '北を上にする';

  @override
  String get mapSources => '地図の出典';

  @override
  String get creditKarida => 'Karida Maps・© OpenStreetMap ほか';

  @override
  String get creditPhoto => '地理院タイル・© OpenStreetMap ほか';

  @override
  String get creditGsi => '地理院タイル';

  @override
  String get showOwn => '現在地を表示';

  @override
  String get ownSearching => '現在地を調べています。空がよく見える場所だと、早く見つかります。';

  @override
  String get ownDenied => '位置情報の使用が許可されていません。スマートフォンの設定で許可できます。';

  @override
  String get ownOff => 'スマートフォンの位置情報がオフになっています。オンにすると、現在地を表示できます。';

  @override
  String get openSettings => '設定を開く';

  @override
  String get ageNow => 'たった今';

  @override
  String ageMinutes(int n) {
    return '$n分前';
  }

  @override
  String ageHours(int n) {
    return '$n時間前';
  }

  @override
  String ageDays(int n) {
    return '$n日前';
  }

  @override
  String shortMinutes(int n) {
    return '$n分前';
  }

  @override
  String shortHours(int n) {
    return '$n時間前';
  }

  @override
  String placeAge(String age) {
    return '$ageの位置';
  }

  @override
  String get placeNow => 'たった今の位置';

  @override
  String get placeNoTime => '時刻のわからない位置';

  @override
  String away(String distance, String dir) {
    String _temp0 = intl.Intl.selectLogic(dir, {
      'n': '北',
      'ne': '北東',
      'e': '東',
      'se': '南東',
      's': '南',
      'sw': '南西',
      'w': '西',
      'other': '北西',
    });
    return 'ここから$_temp0へ約$distance';
  }

  @override
  String get nearYou => 'ここからすぐ近くの位置です';

  @override
  String get insideToo => 'あなたもこの円の中にいます';

  @override
  String roughPlace(String name) {
    return '大まかな位置です。円の中のどこかにいます。';
  }

  @override
  String get lastHeard => '最後の受信';

  @override
  String get neverShort => 'まだありません';

  @override
  String get deviceBattery => 'デバイスの電池';

  @override
  String get sendMessage => 'メッセージを送る';

  @override
  String get offlineMaps => 'オフライン地図';

  @override
  String offlineCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$nか所を保存済み',
      zero: '圏外で使う地図を保存できます',
    );
    return '$_temp0';
  }

  @override
  String get saveMap => '地図を保存する';

  @override
  String get areasEmpty => '出かける前に地図を保存しておくと、圏外でも使えます。';

  @override
  String get chooseArea => '保存する範囲を選ぶ';

  @override
  String get chooseAreaHint => '地図を動かして、保存したい場所を枠に合わせてください。';

  @override
  String get frameSize => '枠の大きさ';

  @override
  String get areaName => '名前';

  @override
  String areaDefault(int n) {
    return 'エリア$n';
  }

  @override
  String aboutSize(int mb) {
    return '約${mb}MB';
  }

  @override
  String get wifiTip => 'Wi-Fiでの保存をおすすめします。';

  @override
  String get saveArea => 'この範囲を保存';

  @override
  String get saveNeedsNet => '地図の保存にはインターネット接続が必要です。';

  @override
  String areaSaving(int mb, int all) {
    return '保存中 ${mb}MB / 約${all}MB';
  }

  @override
  String get areaQueued => 'ほかの地図の保存が終わるのを待っています';

  @override
  String get areaSavingNote => '保存中もほかの画面を使えます。';

  @override
  String get areaNoNet => 'インターネットにつながっていません。つながると保存を再開します。';

  @override
  String get areaTrouble => '一部を読み込めません。自動でやり直しています。';

  @override
  String get areaFailed => '保存が止まりました。スマホの空き容量を確認してから続けてください。';

  @override
  String get areaReady => '圏外でも使えます';

  @override
  String get areaPartly => 'まだ保存が終わっていません';

  @override
  String areaSaved(int mb, String date) {
    return '${mb}MB、$dateに保存';
  }

  @override
  String areaSize(int mb) {
    return '${mb}MB';
  }

  @override
  String get pauseSaving => '一時停止';

  @override
  String get continueSaving => '保存を続ける';

  @override
  String get showOnMap => '地図で見る';

  @override
  String get deleteArea => '削除';

  @override
  String deleteAreaAsk(String name) {
    return '「$name」を削除しますか？';
  }

  @override
  String get deleteAreaNote => 'この地図は圏外で使えなくなります。';

  @override
  String areasTotal(int mb) {
    return 'このスマホで約${mb}MBを使用中';
  }

  @override
  String get offSaved => '圏外です。保存した地図を表示しています。';

  @override
  String get offOther => '圏外です。この場所は「Karidaの地図」を保存してあります。';

  @override
  String get offShow => '表示する';

  @override
  String get offBeyond => '圏外です。保存した範囲の外は表示できないことがあります。';

  @override
  String get offNone => '圏外です。前に読み込んだ地図だけを表示しています。';

  @override
  String get chooseAreaFar => '保存したい場所まで地図を拡大してください。';

  @override
  String get areaMissing => '一部を保存できませんでした。時間をおいて、もう一度お試しください。';

  @override
  String get areaDeleting => '削除しています…';

  @override
  String get deleteAreaFailed => '地図を削除できませんでした。もう一度お試しください。';

  @override
  String get areasUnknown => '保存した地図を読み込めません。';

  @override
  String get account => 'アカウント';

  @override
  String get accountNone => 'ログインしていません';

  @override
  String get accountAgain => 'もう一度ログインしてください';

  @override
  String get accountIntro =>
      'Karida Cloudと同じアカウントです。必要なのは、計画をこのアプリで見るときだけです。ほかの機能は、アカウントがなくても使えます。';

  @override
  String get accountNoSync =>
      'ログインすると、Karida Cloudの計画を読み込み、このスマートフォンに保存します。メッセージや位置、チームの情報をKarida Cloudに送ることはありません。';

  @override
  String get accountEnded =>
      'ログインが無効になりました。アプリはこのまま使えます。メッセージやデバイスの情報も、スマートフォンに残っています。';

  @override
  String get emailLabel => 'メールアドレス';

  @override
  String get codeByEmail => '6桁のコードをメールで送ります。インターネット接続が必要です。';

  @override
  String get sendCode => 'コードを送信';

  @override
  String get noAccountTitle => 'アカウントが見つかりません';

  @override
  String noAccountText(String email) {
    return '$emailで登録されたアカウントはありません。Karida Cloudで別のメールアドレス（Googleログインのアドレスなど）を使っていませんか？';
  }

  @override
  String get otherAddress => '別のメールアドレスを使う';

  @override
  String get newAccount => '新しいアカウントを作成';

  @override
  String get terms => '利用規約';

  @override
  String get privacy => 'プライバシーポリシー';

  @override
  String get agreeTerms => '利用規約とプライバシーポリシーに同意します';

  @override
  String get createAccount => 'アカウントを作成';

  @override
  String codeSent(String email) {
    return '$emailにメールを送りました。';
  }

  @override
  String get codeLabel => 'メールに記載のコード';

  @override
  String get codeNote =>
      'コードの有効期限は1時間で、使えるのは1回だけです。メール内のリンクは開かないでください。リンクを開くとウェブサイトへのログインに使われ、コードは無効になります。';

  @override
  String get newestCode => '使えるのは、最新のメールに記載されたコードだけです。';

  @override
  String get signIn => 'ログイン';

  @override
  String get newCode => '新しいコードを送信';

  @override
  String newCodeIn(int n) {
    return '新しいコードは$n秒後に送信できます';
  }

  @override
  String get badEmail => 'メールアドレスを確認してください。';

  @override
  String get wrongCode =>
      'コードが間違っているか、期限が切れているか、すでに使われています。数字を確認するか、新しいコードを送信してください。';

  @override
  String get tooManyTries => '試行回数が上限に達しました。数分待ってから、もう一度お試しください。';

  @override
  String get justSent =>
      'このアドレスには、先ほどメールを送信しました。そのメールのコードを入力するか、少し待ってから新しいコードを送信してください。';

  @override
  String get tooManyEmails => 'メールの送信回数が上限に達しました。しばらくしてから、もう一度お試しください。';

  @override
  String get accountOffline => 'Karidaに接続できません。インターネット接続を確認して、もう一度お試しください。';

  @override
  String get accountProblem => 'エラーが発生しました。しばらくしてから、もう一度お試しください。';

  @override
  String get signedInAs => 'ログイン中のアカウント';

  @override
  String get staysSignedIn => 'インターネットにつながらないときも、ログインしたままです。';

  @override
  String get setupOpen =>
      'アカウントの状態をまだ確認できていません。確認には、インターネット接続が必要です。新しく作成したアカウントは、24時間以内に確認できないと削除されます。';

  @override
  String get setupShort => 'アカウントを確認してください';

  @override
  String get staySignedOut => 'ログアウトしたままにする';

  @override
  String get setupTerms => 'アカウントの登録を完了するには、利用規約への同意が必要です。';

  @override
  String get acceptTerms => '同意する';

  @override
  String get signOut => 'ログアウト';

  @override
  String get deleteAccount => 'アカウントを削除';

  @override
  String get deleteAccountQuestion => 'Karidaアカウントを削除しますか？';

  @override
  String get deleteAccountWhat =>
      '削除はKarida Cloudのウェブサイトで行います。アカウントと、Karida Cloudに保存したデータ（デバイス、位置情報、メンバーがあなただけの組織とそのデバイスなど）がすべて完全に削除され、元に戻せません。注文の記録など、一部の情報は残ります。詳しくはウェブサイトをご覧ください。このアプリのメッセージやデバイスの情報は、スマートフォンに残ります。';

  @override
  String get deleteAccountOpen => 'ウェブサイトを開く';

  @override
  String get signOutQuestion => 'このスマートフォンからログアウトしますか？';

  @override
  String get signOutNote =>
      'メッセージやデバイスの情報は、スマートフォンに残ります。もう一度ログインするには、インターネット接続と新しいコードが必要です。';

  @override
  String get aboutApp => 'このアプリについて';

  @override
  String version(String version) {
    return 'バージョン $version';
  }

  @override
  String get aboutLicence =>
      'Karida Meshは、GNU General Public License バージョン3（GPL-3.0）で公開している自由ソフトウェアです。誰でも自由に使い、中身を調べ、改変し、配布できます。';

  @override
  String get sourceCode => 'ソースコード';

  @override
  String get allLicences => 'ライセンス一覧';

  @override
  String get allLicencesNote => 'このアプリと、使用しているソフトウェアのライセンス';

  @override
  String get aboutMeshtastic =>
      'デバイスとの通信には、Meshtasticプロジェクトが公開しているメッセージ定義を使っています。こちらのライセンスもGPL-3.0です。';

  @override
  String get messageDefinitions => 'Meshtasticのメッセージ定義';

  @override
  String get trademark =>
      'Meshtastic®は、Meshtastic LLCの登録商標です。Meshtasticの各ソフトウェアは、それぞれ異なるライセンスで公開されています。詳しくはGitHubをご覧ください。動作の保証はありません。ご自身の責任でお使いください。';

  @override
  String get independent =>
      'Karida Meshは独自に開発したアプリです。Meshtastic LLCとの提携関係はなく、同社の承認を受けたものでもありません。';

  @override
  String get records => '記録';

  @override
  String get setHere => 'ここに目印を付ける';

  @override
  String get holdHint => '地図を長押しすると、別の場所にも付けられます';

  @override
  String get waypoints => '目印';

  @override
  String waypointCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count件',
      zero: 'まだありません',
    );
    return '$_temp0';
  }

  @override
  String get waypointsEmpty =>
      '車を止めた場所やわななど、また来たい場所に目印を付けられます。目印は自分だけに見え、必要なものだけをチームに送れます。';

  @override
  String get addWaypoint => '目印を付ける';

  @override
  String get pinHint => '地図を動かして、ピンを目印の場所に合わせてください。';

  @override
  String get pinFar => '目印を付けたい場所まで地図を拡大してください。';

  @override
  String get choosePlace => '場所を選ぶ';

  @override
  String get useMyPlace => '現在地にする';

  @override
  String get useThisPlace => 'ここにする';

  @override
  String get newWaypoint => '新しい目印';

  @override
  String get editWaypoint => '目印を編集';

  @override
  String get changePlace => '場所を変更';

  @override
  String get waypointName => '名前';

  @override
  String get waypointKind => 'マーク';

  @override
  String get waypointNote => 'メモ（なくてもかまいません）';

  @override
  String get onlyThisPhone => '見ることができるのは自分だけです。ほかの人には送りません。';

  @override
  String get saveWaypoint => '保存';

  @override
  String get waypointFailed => '目印を保存できませんでした。スマートフォンの空き容量を確認してください。';

  @override
  String get deleteWaypointFailed => '目印を削除できませんでした。もう一度お試しください。';

  @override
  String get deleteWaypointNote => '削除すると元に戻せません。';

  @override
  String get edit => '編集';

  @override
  String get waypointMade => '付けた日時';

  @override
  String get whoSees => '見ることができる人';

  @override
  String get onlyMe => '自分だけ';

  @override
  String get waypointNotSent => '保存しましたが、送信していません。接続とチームを確認してください。';

  @override
  String get maybeNotThere => 'チームに届いていない可能性があります。';

  @override
  String get sentByOther =>
      'この目印は、自分の別のデバイスから送信しました。チームの地図の目印を変更するには、そのデバイスとつないでください。';

  @override
  String get deleteMineNote => '自分の地図からだけ削除すると、あとでチームの地図から削除できなくなります。';

  @override
  String get stillElsewhere =>
      'このチームの地図から削除しました。別のチームに送ったものや、別のデバイスから送ったものが残っているため、自分の地図には残します。';

  @override
  String endUnheard(String name) {
    return '「$name」の削除に、ほかのデバイスから反応がありませんでした。チームの地図に残っている可能性があります。';
  }

  @override
  String get sendToTeam => 'チームに送る';

  @override
  String get sendToTeamAsk => 'チームに送りますか？';

  @override
  String sendsExact(String team) {
    return 'チーム「$team」の全員に、正確な位置を無線で送ります。';
  }

  @override
  String theTeam(String team) {
    return 'チーム「$team」';
  }

  @override
  String shortened(String text) {
    return '無線で送れる長さには限りがあります。チームには次のように届きます：$text';
  }

  @override
  String get anotherTeam => '別のチーム';

  @override
  String get waypointSent => '送信状況';

  @override
  String get untilTomorrow => '明日';

  @override
  String get untilDays => '3日間';

  @override
  String get oldVersion => 'チームには、変更前の目印が表示されています。';

  @override
  String get sendWhenConnected => 'デバイスとつながると、チームに送れます。';

  @override
  String get sendNotPublic => '公開チャンネルでは目印を送れません。近くの誰もが正確な位置を読めるためです。';

  @override
  String get saveAndSend => '保存してチームに送る';

  @override
  String get changeStays => '変更は送信しません。チームには、変更前の目印が表示されたままになります。';

  @override
  String get deleteForTeam => 'チーム全員の地図から削除';

  @override
  String get deleteOnlyMine => '自分の地図からだけ削除';

  @override
  String get deleteTeamNote => '無線が届かなかった人の地図には、残ることがあります。';

  @override
  String get deleteTeamHow => 'チームの地図からも削除するには、送信したデバイスとつないでください。';

  @override
  String get deleteTeamFailed => 'チームの地図から削除できませんでした。接続とチームを確認して、もう一度お試しください。';

  @override
  String get otherTeamKeeps =>
      '別のチームの地図には残ります。ここで削除すると、あとでそのチームの地図から削除できなくなります。';

  @override
  String get waypointBy => '付けた人';

  @override
  String get waypointUntil => '表示期限';

  @override
  String get untilToday => '今日';

  @override
  String get untilNone => '期限なし';

  @override
  String get keepForMe => '自分用に残す';

  @override
  String get hideWaypoint => '地図に表示しない';

  @override
  String get waypointOver => 'この目印は表示期間が終わったか、削除されました';

  @override
  String get keptForMe => '自分用に残しました。ほかの人には見えず、期限もありません。';

  @override
  String get hiddenWaypoint => 'この地図では非表示にしました。もう一度見るときは、メッセージから開いてください。';

  @override
  String get kindPlace => '場所';

  @override
  String get kindMeeting => '集合';

  @override
  String get kindParking => '駐車場';

  @override
  String get kindCamp => 'キャンプ';

  @override
  String get kindToilet => 'トイレ';

  @override
  String get kindSummit => '山頂';

  @override
  String get kindView => '展望';

  @override
  String get kindWater => '水場';

  @override
  String get kindDanger => '危険';

  @override
  String get kindHut => '小屋';

  @override
  String get kindTrap => 'わな';

  @override
  String get kindAnimal => '動物';

  @override
  String ownRough(String distance) {
    return '現在地は約$distanceずれている可能性があります。';
  }

  @override
  String get leaveUnsaved => '保存せずに戻りますか？';

  @override
  String get leaveIt => '保存しない';

  @override
  String get goOn => '編集を続ける';

  @override
  String get errorAskTitle => 'エラーが発生しました';

  @override
  String get errorAsk =>
      'アプリでエラーが発生しました。今回と今後のエラーレポートをKaridaに送信してもよろしいですか？不具合の修正に役立てます。';

  @override
  String get errorAskYes => '送信する';

  @override
  String get errorAskNo => '送信しない';

  @override
  String get errorReports => 'エラーレポートを送信';

  @override
  String get errorReportsNote =>
      'レポートに含まれるのは、エラーの種類、アプリ内の発生箇所、発生日時、アプリのバージョン、スマートフォンの機種とOSのバージョンなどです。位置情報、名前、メッセージ、暗号キーは含まれません。レポートは、Sentryというサービスを通じてKaridaに届きます。通信の仕組み上、SentryにはIPアドレスが伝わりますが、レポートと一緒に保存されることはありません。圏外のときはスマートフォンに保存し、あとで送信します。';

  @override
  String get searchPlace => '場所を検索';

  @override
  String get searchHint => '山、小屋、駅などの名前';

  @override
  String get searchClear => '消去';

  @override
  String get searchAbout =>
      '日本の山、小屋、駅、市町村などを名前で探せます。住所では検索できません。検索にはインターネット接続が必要です。';

  @override
  String get searchNothing => '見つかりませんでした。住所では検索できません。';

  @override
  String get searchSimilar => '一致する場所は見つかりませんでした。名前が似ている場所：';

  @override
  String searchCount(int count) {
    return '$count件見つかりました';
  }

  @override
  String get searchFailed => '検索できませんでした。インターネット接続を確認してください。';

  @override
  String placeKind(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'peak': '山',
      'pass': '峠',
      'ridge': '尾根',
      'valley': '谷',
      'cape': '岬',
      'bay': '湾・海峡',
      'beach': '浜',
      'spring': '湧水',
      'onsen': '温泉',
      'cave': '洞窟',
      'rock': '岩',
      'wetland': '湿原',
      'lake': '湖・池',
      'waterfall': '滝',
      'dam': 'ダム',
      'river': '川・沢',
      'hut': '山小屋・避難小屋',
      'camp': 'キャンプ場',
      'viewpoint': '展望地',
      'sight': '名所',
      'island': '島',
      'town': '都市・町村',
      'hamlet': '集落・地名',
      'castle': '城・城跡',
      'lighthouse': '灯台',
      'station': '駅',
      'ski': 'スキー場',
      'park': '自然公園',
      'trail': 'ハイキングコース',
      'cycling': 'サイクリングルート',
      'other': '場所',
    });
    return '$_temp0';
  }

  @override
  String get tryDemo => 'デバイスなしで試す';

  @override
  String get tryDemoNote => '架空の仲間が登場するデモです。無線での送信は行いません。';

  @override
  String get demoLine => 'デモ中：無線では何も送信されません';

  @override
  String get demoDevice => '架空のデバイス';

  @override
  String get endDemo => 'デモを終了';

  @override
  String get endDemoNote =>
      'デモを終了するかアプリを閉じると、デモのメッセージとチームは消えます。付けた目印と保存した地図は残ります。';

  @override
  String get demoInvite => 'デモ中です。この招待は実際のデバイスでは使わないでください。';

  @override
  String get demoChange => 'デモで変わるのは架空のデバイスだけです。実際のチームには影響せず、位置も送信されません。';

  @override
  String get useDemoInvitation => 'デモ用の招待を使う';

  @override
  String get recordTrack => '軌跡を記録する';

  @override
  String get tracks => '軌跡';

  @override
  String get tracksEmpty => '山歩きなどで歩いた道を記録できます。軌跡はほかの人には送りません。';

  @override
  String get trackPlaceOnly => 'バックグラウンドで位置情報を使うのは記録中だけ';

  @override
  String get trackPlaceOnlyMore => '開始から終了まで。一時停止中は使いません。';

  @override
  String get trackStays => 'このスマートフォンに保存';

  @override
  String get trackStaysMore => '無線でもインターネットでも送りません。';

  @override
  String get trackBattery => '電池の減りが早くなります';

  @override
  String get trackBatteryMore => '長い一日には予備の電源があると安心です。';

  @override
  String get startRecording => '記録を始める';

  @override
  String get trackRunning => '軌跡を記録中';

  @override
  String get trackPaused => '記録を一時停止中';

  @override
  String get trackStopped => '記録が途中で止まっています';

  @override
  String get trackTimeWord => '時間';

  @override
  String get trackDistance => '距離';

  @override
  String get trackPause => '一時停止';

  @override
  String get trackContinue => '再開';

  @override
  String get trackFinish => '終了';

  @override
  String get trackSaved => '軌跡を保存しました';

  @override
  String get trackDone => '完了';

  @override
  String get trackNothing => '現在地がわからなかったため、保存する軌跡はありません。';

  @override
  String get trackStoppedTitle => '記録が途中で止まりました';

  @override
  String trackStoppedText(String time) {
    return '$timeまでの軌跡は保存されています。そのあとの記録はありません。';
  }

  @override
  String get continueRecording => '記録を続ける';

  @override
  String get finishHere => 'ここで終了';

  @override
  String get paceTitle => '記録の細かさ';

  @override
  String get paceDetailed => 'くわしく';

  @override
  String get paceDetailedNote => '細かい曲がり道まで残ります。';

  @override
  String get paceBalanced => '標準';

  @override
  String get paceBalancedNote => '小さな曲がり道は省かれることがあります。';

  @override
  String get paceLong => '電池を長持ち';

  @override
  String get paceLongNote => '線は大まかになり、距離は実際より少し短く出ます。';

  @override
  String get paceDevice => 'デバイスと同じ';

  @override
  String get paceDeviceNote => 'デバイスから読み取った設定を使います。';

  @override
  String get paceDeviceRough =>
      'デバイスから読み取った設定を使います。曲がり道が省かれて線は粗くなり、距離も実際より短く出ます。';

  @override
  String get paceDeviceNone => 'デバイスとつなぐと、その設定で記録できます。';

  @override
  String paceDeviceRare(String time) {
    return 'デバイスが位置を調べる間隔、または送る間隔が$timeより長いため、軌跡の記録には足りません。';
  }

  @override
  String paceValues(String time, int metres) {
    return '$timeごとに測位、$metres m以上進むと1点';
  }

  @override
  String paceRest(String time) {
    return '立ち止まっている間は、電池の節約のため、測位の回数を減らして待機します。その間は、約$timeに1点を記録します。';
  }

  @override
  String trackSeconds(int seconds) {
    return '$seconds秒';
  }

  @override
  String get trackResting => '軌跡を記録中（待機中）';

  @override
  String get trackRestingNote => '立ち止まっているため、測位の回数を減らして待機しています。動き出すと元に戻ります。';

  @override
  String trackRestingLine(String line) {
    return '$line（動き出すまで待機中）';
  }

  @override
  String get trackLocationUse =>
      'Karida Meshは、軌跡を記録するために位置情報を使います。記録中は、アプリを閉じているときや使っていないときも位置情報を使います。';

  @override
  String get paceDeviceFixed =>
      'デバイスは、移動した距離に関係なく、決まった時間ごとに位置を送る設定になっています。軌跡の記録には使えません。';

  @override
  String paceDeviceFar(int metres) {
    return 'デバイスは、$metres mを超えて移動するまで次の位置を送らない設定になっています。間隔が広すぎるため、軌跡の記録には使えません。';
  }

  @override
  String get trackUnseenNote =>
      '記録は待機中ですが、今は正確な現在地がわかりません。建物の中ではよくあることです。動き出すと元に戻ります。';

  @override
  String trackUnseenLine(String line) {
    return '$line（待機中・現在地を探しています）';
  }

  @override
  String paceHours(int hours) {
    return '$hours時間';
  }

  @override
  String get trackOff => 'スマートフォンの位置情報がオフになっているため、記録できていません。';

  @override
  String get trackSearching => '現在地を探しています';

  @override
  String get trackOffShort => '位置情報がオフのため記録できていません';

  @override
  String get trackFull => '軌跡を保存できません。スマートフォンの空き容量を確認してください。';

  @override
  String get trackExact =>
      '軌跡の記録には、正確な位置情報が必要です。スマートフォンの設定で、このアプリに正確な位置情報の使用を許可してください。';

  @override
  String get trackRefused => '記録を始められませんでした。もう一度お試しください。';

  @override
  String get saverTitle => 'バッテリーセーバーがオンです';

  @override
  String get saverText =>
      '画面を消している間に位置を取得できず、軌跡が途切れることがあります。バッテリーセーバーは、スマートフォンの設定でオフにできます。';

  @override
  String get startAnyway => 'このまま始める';

  @override
  String trackOf(String day) {
    return '$dayの軌跡';
  }

  @override
  String trackMinutes(int minutes) {
    return '$minutes分';
  }

  @override
  String trackHours(int hours, int minutes) {
    return '$hours時間$minutes分';
  }

  @override
  String trackLine(String distance, String time) {
    return '$distance・$time';
  }

  @override
  String trackFromTo(String day, String from, String to) {
    return '$day $fromから$to';
  }

  @override
  String get renameTrack => '名前を変更';

  @override
  String get renameFailed => '名前を保存できませんでした。スマートフォンの空き容量を確認してください。';

  @override
  String get deleteTrackFailed => '軌跡を削除できませんでした。もう一度お試しください。';

  @override
  String get shareGpx => 'GPXファイルを共有';

  @override
  String get shareTrackAsk => 'この軌跡を共有しますか？';

  @override
  String get shareTrackNote =>
      'ファイルには正確な場所と時刻が入っています。受け取った人は、あなたがいつどこにいたかを見ることができます。';

  @override
  String get shareWaypointsAsk => 'すべての目印を共有しますか？';

  @override
  String get shareWaypointsNote => 'ファイルには、すべての目印の正確な場所と名前、メモが入っています。';

  @override
  String get chooseApp => 'アプリを選ぶ';

  @override
  String get shareFailed => 'ファイルを作れませんでした。スマートフォンの空き容量を確認してください。';

  @override
  String get backup => 'Karida Cloudに保存';

  @override
  String get backupQuestion => '目印と軌跡を\nKarida Cloudに保存';

  @override
  String get backupNewPhone => '機種変更しても残ります';

  @override
  String get backupOnlyYou => '見られるのは、あなただけです';

  @override
  String get backupOnlyYouNote => 'データはKaridaが保管します。';

  @override
  String get backupNotSaved => '保存しないもの';

  @override
  String get backupNot => 'ほかの人の位置、メッセージ、チームの鍵';

  @override
  String backupCount(int w, int n) {
    return '目印$w件、軌跡$n件';
  }

  @override
  String get backupEmpty => '保存済みのデータがあれば、このスマートフォンに取り込みます';

  @override
  String backupWaypoints(int n) {
    return '目印 $n件';
  }

  @override
  String backupTracks(int n) {
    return '軌跡 $n件';
  }

  @override
  String get backupWhat => '保存するもの';

  @override
  String get backupWhatMore => '目印と軌跡の正確な場所と日時、名前、メモ';

  @override
  String backupHere(String what) {
    return 'このスマートフォン：$what';
  }

  @override
  String get backupNotNow => '今はしない';

  @override
  String get backupLater => 'いつでも変えられます';

  @override
  String get backupOther =>
      'このスマートフォンでは、以前に別の人がログインしていました。保存するのは、目印と軌跡があなたのものである場合だけにしてください。';

  @override
  String get backupOtherAsk => 'このスマートフォンのデータを、あなたのアカウントに保存しますか？';

  @override
  String get backupOtherYes => '保存する';

  @override
  String get backupOff => 'オフ';

  @override
  String get backupDeleted =>
      'オフ。Karida Cloudに保存したデータは削除されました。このスマートフォンのデータは残っています。';

  @override
  String get backupDeleting => '削除しています…';

  @override
  String get backupChecking => '変更を確認しています…';

  @override
  String backupRunning(int n) {
    return '保存しています…（残り$n件）';
  }

  @override
  String backupWaits(int n) {
    return '未保存 $n件';
  }

  @override
  String backupWaitsNet(int n) {
    return '未保存 $n件。自動でもう一度試します。';
  }

  @override
  String get backupLoading => '別のスマートフォンの軌跡を、まだ受信しきれていません';

  @override
  String get backupSoon => 'まだ確認できていません';

  @override
  String backupSaved(String when) {
    return 'すべて保存済み・$when';
  }

  @override
  String backupRefused(int n) {
    return '$n件を保存できませんでした。件数が上限を超えている可能性があります。';
  }

  @override
  String get backupStops => 'オフにすると、このスマートフォンからの保存が止まります。保存済みのデータはそのまま残ります。';

  @override
  String get backupDelete => '保存したデータを削除';

  @override
  String get backupDeleteAsk => 'Karida Cloudに保存したデータをすべて削除しますか？';

  @override
  String get backupDeleteNote =>
      'Karida Cloudの目印と軌跡を、ほかのスマートフォンから保存した分も含めてすべて削除し、保存をオフにします。スマートフォンのデータは残ります。削除すると元に戻せません。';

  @override
  String get backupGone => 'Karida Cloudから削除しました';

  @override
  String get backupDeleteFailed =>
      '削除できませんでした。保存はオフになっています。インターネットにつないで、もう一度お試しください。';

  @override
  String get backupAsk => '目印と軌跡を保存しますか？';

  @override
  String get backupBefore =>
      'Karida Cloudの計画を読み込み、このスマートフォンに保存します。目印と軌跡をKarida Cloudに保存するかどうかは、自分で選べます。メッセージやチームの情報、ほかの人の位置は保存しません。';

  @override
  String get backupSignOut => 'もう一度ログインするまで、Karida Cloudへの保存は止まります。';

  @override
  String get backupWithAccount =>
      'Karida Cloudに保存した目印と軌跡も削除されます。スマートフォンの目印と軌跡は残ります。';

  @override
  String get backupIntro =>
      'Karida Cloudと同じアカウントです。必要なのは、計画を見るときと、Karida Cloudに保存するときだけです。ほかの機能は、アカウントがなくても使えます。';

  @override
  String get backupDeletesLater =>
      'Karida Cloudからは、次にこのスマートフォンから保存するときに削除されます。確実に削除するには、ウェブサイトでも削除してください。';

  @override
  String get trackNotHere => 'この軌跡のルートは、まだこのスマートフォンに届いていません。';

  @override
  String get trackPart => 'この軌跡は、まだ一部しかこのスマートフォンに届いていません。';

  @override
  String get trackGone => 'この軌跡は、別のスマートフォンで削除されました。';

  @override
  String get backupDeletesOther =>
      '別の人が、自分のKarida Cloudに保存しています。そこには残ることがあります。その人は、ウェブサイトで削除できます。';

  @override
  String backupPartial(int n, String when) {
    return '保存済み・$when。軌跡$n件は、このスマートフォンに一部しかありません。';
  }

  @override
  String get backupDeletesToo => 'Karida Cloudと、ほかのスマートフォンからも削除されます。';

  @override
  String get backupTrack => '自分だけの記録';

  @override
  String get backupTrackMore =>
      'このスマートフォンに保存し、終了後にKarida Cloudにも保存します。見られるのは、あなただけです。';

  @override
  String get recordsAndPlans => '記録と計画';

  @override
  String get plans => '計画';

  @override
  String get plan => '計画';

  @override
  String planNext(String day, String name) {
    return '次は$day「$name」';
  }

  @override
  String get plansSignIn => 'ログインすると見られます';

  @override
  String get plansComing => 'これから';

  @override
  String get plansOther => '日付なし・終わった計画';

  @override
  String get planNoDay => '日付なし';

  @override
  String planPoints(int n) {
    return '目印$n件';
  }

  @override
  String planLines(int n) {
    return '線$n本';
  }

  @override
  String planAreas(int n) {
    return '範囲$nつ';
  }

  @override
  String planAnd(String a, String b) {
    return '$a・$b';
  }

  @override
  String planLength(String distance) {
    return '約$distance';
  }

  @override
  String get planEmpty => 'まだ何も描かれていません';

  @override
  String plansHere(String when) {
    return 'すべてこのスマートフォンに保存済みで、圏外でも開けます。最後の確認：$when';
  }

  @override
  String plansToday(String time) {
    return '今日 $time';
  }

  @override
  String get plansLoading => '計画を読み込んでいます…';

  @override
  String get plansNotLoaded => '計画をすべては読み込めませんでした。インターネット接続を確認してください。';

  @override
  String get plansWhere => '計画の作成と変更は、Karida Cloudで行います。パソコンなどの大きな画面が便利です。';

  @override
  String get plansNone => '計画はまだありません';

  @override
  String get plansIntro => '家で計画、山で確認';

  @override
  String get plansIntroMore =>
      'Karida Cloudで描いた計画を、このスマートフォンの地図で見られます。圏外でも使えます。';

  @override
  String get plansWithout => 'ほかの機能は、ログインしなくても使えます。';

  @override
  String get planShow => '地図に表示';

  @override
  String get planHere => '計画は保存済み';

  @override
  String get planMapHere => 'この場所の地図も保存済み';

  @override
  String get planMapMissing => 'この場所の地図は未保存';

  @override
  String get planMapPartly => 'この場所の地図は、まだ保存が終わっていません';

  @override
  String get planMapWhy => '圏外では、背景の地図が表示されません。';

  @override
  String planMapSave(int mb) {
    return '地図を保存（約$mb MB）';
  }

  @override
  String get planMapLarge => '計画の範囲が、一度に保存できる広さを超えています。何回かに分けて保存してください。';

  @override
  String get planGone => 'この計画は、Karida Cloudから削除されました。';

  @override
  String planAsOf(String when) {
    return '計画・$when の内容';
  }

  @override
  String get planNotSent => 'まだ送っていません';

  @override
  String get planSendRest => '計画のほかの部分は送りません。';

  @override
  String get planOldPlace => '前の位置';

  @override
  String planOldPlaceOf(String name) {
    return '$name（前の位置）';
  }

  @override
  String get planNotHere => 'この目印の計画は、このスマートフォンにありません。';

  @override
  String get planMoved => '計画で場所が変わりました。チームには前の位置が表示されています。';

  @override
  String get planPointGone => 'この目印は計画から削除されました。チームの地図には残っています。';

  @override
  String get planSentChanged => '計画で目印が変わりました。チームには変更前の目印が表示されています。';

  @override
  String get planEndHow => 'チームの地図から削除するには、送信したデバイスとつないでください。';

  @override
  String get planSignOut =>
      '計画はこのスマートフォンから削除されますが、Karida Cloudには残ります。保存した地図は、このスマートフォンに残ります。';
}
