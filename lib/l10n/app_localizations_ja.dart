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
  String get linkOff => 'デバイスとつながっていません';

  @override
  String get linkConnecting => 'デバイスに接続しています';

  @override
  String get linkReading => 'デバイスの情報を読み込んでいます';

  @override
  String get linkReady => 'デバイスとつながっています';

  @override
  String get linkWaiting => 'デバイスが見つかりません。近づくと自動でつながります';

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
  String get connectedNow => '接続中';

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
}
