import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:karida_mesh/proto/meshtastic/apponly.pb.dart';
import 'package:karida_mesh/proto/meshtastic/channel.pb.dart';
import 'package:karida_mesh/proto/meshtastic/config.pb.dart';
import 'package:karida_mesh/radio/device_settings.dart';
import 'package:karida_mesh/radio/frequency_slot.dart';
import 'package:karida_mesh/team/join_plan.dart';
import 'package:karida_mesh/team/team_link.dart';

ChannelSettings team(String name, {int key = 1, int? precision}) =>
    ChannelSettings(
      name: name,
      psk: List.filled(32, key),
      moduleSettings: precision == null
          ? null
          : ModuleSettings(positionPrecision: precision),
    );

Config_LoRaConfig radio({
  ModemPreset preset = ModemPreset.LONG_FAST,
  int slot = 12,
  Config_LoRaConfig_RegionCode region = Config_LoRaConfig_RegionCode.JP,
}) => Config_LoRaConfig(
  region: region,
  usePreset: true,
  modemPreset: preset,
  channelNum: slot,
  hopLimit: 3,
  txEnabled: true,
  txPower: 13,
);

DeviceSettings device(List<ChannelSettings> list, [Config_LoRaConfig? lora]) =>
    DeviceSettings([
      for (final (i, s) in list.indexed)
        Channel(
          index: i,
          role: i == 0 ? Channel_Role.PRIMARY : Channel_Role.SECONDARY,
          settings: s,
        ),
    ], lora ?? radio());

String url(
  List<ChannelSettings> list, {
  Config_LoRaConfig? lora,
  bool add = true,
}) => '${TeamLink(list, lora: lora, replace: !add).toUri()}';

void main() {
  Matcher refused(LinkProblem p) =>
      throwsA(isA<LinkRefused>().having((e) => e.problem, 'problem', p));
  List<String> names(DeviceSettings d) => [for (final s in d.inUse) s.name];

  group('link', () {
    test('there and back', () {
      final l = TeamLink.parse(url([team('山')], lora: radio()));
      expect(l.channels.single.name, '山');
      expect(l.channels.single.psk, List.filled(32, 1));
      expect(l.lora!.channelNum, 12);
      expect(l.replace, isFalse);
      expect(TeamLink.parse(url([team('A')], add: false)).replace, isTrue);
    });

    test('inside a message, padded, and the older form of "add"', () {
      final data = base64Url.encode(
        ChannelSet(settings: [team('A')]).writeToBuffer(),
      );
      final l = TeamLink.parse(
        'Join us:\nhttps://meshtastic.org/e/#$data?add=true thanks',
      );
      expect(l.channels.single.name, 'A');
      expect(l.replace, isFalse);
    });

    test('reads a sample link made by Karida Cloud', () {
      final l = TeamLink.parse(
        'https://meshtastic.org/e/?add=true#CjgIARIgK1jwwHvszYDpwzlmCC32mTNx'
        'JfHEKHsAGgnoB4iCkUkaCUhpa2UgY2hhdCUVzVsHKAEwAQ',
      );
      final s = l.channels.single;
      expect((s.name, s.psk.length, s.id), ('Hike chat', 32, 123456789));
      expect((s.uplinkEnabled, s.downlinkEnabled), (true, true));
      expect((l.replace, l.lora), (false, null));
    });

    test('refuses what is no invitation or damaged', () {
      for (final s in ['', 'hello', 'https://karida.jp/', 'geo:1,2']) {
        expect(
          () => TeamLink.parse(s),
          refused(LinkProblem.notAnInvitation),
          reason: s,
        );
      }
      final whole = url([team('A')]);
      for (final s in [
        whole.substring(0, whole.length - 12),
        'https://meshtastic.org/e/#%%%',
        url([
          ChannelSettings(name: 'A', psk: [1, 2, 3]),
        ]),
        url([team('far too long name')]),
        url(List.generate(9, (i) => team('T$i'))),
      ]) {
        expect(() => TeamLink.parse(s), refused(LinkProblem.damaged));
      }
    });

    test('directly followed by Japanese text or a full stop', () {
      for (final end in ['。', 'です', '.', ')', '>', '」', '\n次']) {
        final l = TeamLink.parse('「${url([team('A')])}$end');
        expect(l.channels.single.psk, List.filled(32, 1), reason: end);
      }
    });

    // The page at our address has the same cases.
    test('a tail from a messenger, and only "add=true" adds', () {
      final data = url([team('A')], add: false).split('#').last;
      for (final (search, tail, replace) in [
        ('', '.', true),
        ('', '#x', true),
        ('', '%E3%80%82', true), // A Japanese full stop.
        ('?add=true', '.', false),
        ('?x=1&ADD=true', '', false),
        ('', '?add=true.', false),
        ('?noadd=true', '', true),
        ('?add=trueish', '', true),
      ]) {
        final l = TeamLink.parse('https://karida.jp/join/$search#$data$tail');
        expect(l.channels.single.name, 'A', reason: '$search$tail');
        expect(l.replace, replace, reason: '$search$tail');
      }
    });

    test('a preset or region from the future is not taken for LongFast', () {
      final c = radio()..clearModemPreset();
      c.mergeFromBuffer([0x10, 99]); // modem_preset = 99
      expect(slotOf(c, 'A'), isNull);
      expect(
        () => TeamLink.parse(url([team('A')], lora: c)),
        refused(LinkProblem.unusualRadio),
      );
      expect(
        JoinPlan(device([team('A')], c), TeamLink([team('N', key: 3)])).problem,
        JoinProblem.unknownRadio,
      );
    });

    test('the known default key is public, also written out', () {
      final known = [
        0xd4, 0xf1, 0xbb, 0x3a, 0x20, 0x29, 0x07, 0x59, //
        0xf0, 0xbc, 0xff, 0xab, 0xcf, 0x4e, 0x69, 0x05,
      ];
      final s = ChannelSettings(name: 'X', psk: known);
      expect(DeviceSettings.isPublic(s), isTrue);
      expect(TeamLink.invite(device([s])), isNull);
      expect(DeviceSettings.isPublic(team('A')), isFalse);
    });

    test('a link with %3D stays an "Add" link', () {
      final data = base64Url.encode(
        ChannelSet(settings: [team('AB')]).writeToBuffer(),
      );
      expect(data, endsWith('='));
      final l = TeamLink.parse(
        'https://meshtastic.org/e/#${data.replaceAll('=', '%3D')}?add=true',
      );
      expect((l.replace, l.channels.single.name), (false, 'AB'));
    });

    test('data that an app has written with "%"', () {
      final whole = url([
        ChannelSettings(name: 'A', psk: List.filled(32, 0xfb)),
      ]);
      final data = whole.split('#').last;
      expect(data, allOf(contains('-'), contains('_')));
      for (final d in [
        data.replaceAll('-', '%2D').replaceAll('_', '%5f'),
        data.replaceAll('-', '%2B').replaceAll('_', '%2f'),
      ]) {
        final l = TeamLink.parse('${TeamLink.karida}#$d');
        expect(l.channels.single.psk, List.filled(32, 0xfb));
      }
    });

    test('does not search a very long text', () {
      expect(
        () => TeamLink.parse('${TeamLink.karida}?' * 20000),
        refused(LinkProblem.notAnInvitation),
      );
    }, timeout: const Timeout(Duration(seconds: 5)));

    test('"Default" means no name, as in the firmware', () {
      expect(TeamLink.parse(url([team('Default')])).channels.single.name, '');
    });

    test('refuses radio settings not checked for Japan', () {
      expect(
        () => TeamLink.parse(
          url([
            team('A'),
          ], lora: radio(region: Config_LoRaConfig_RegionCode.US)),
        ),
        refused(LinkProblem.otherCountry),
      );
      for (final c in [
        radio(preset: ModemPreset.LONG_TURBO),
        radio(slot: 13),
        radio()..usePreset = false,
        radio()..overrideFrequency = 923.9,
      ]) {
        expect(
          () => TeamLink.parse(url([team('A')], lora: c)),
          refused(LinkProblem.unusualRadio),
        );
      }
    });

    test('an error does not contain the key', () {
      try {
        TeamLink.parse('https://meshtastic.org/e/#SECRET');
      } on LinkRefused catch (e) {
        expect('$e', isNot(contains('SECRET')));
      }
      final d = device([team('A')]);
      expect('$d ${TeamLink.invite(d)}', 'DeviceSettings TeamLink');
    });

    test('invites to the team in use only, with its radio settings', () {
      final d = device([team('A', precision: 32), team('B', key: 2)]);
      final l = TeamLink.parse('${TeamLink.invite(d, replace: true)!.toUri()}');
      expect(l.channels.single.name, 'A');
      expect(DeviceSettings.precisionOf(l.channels.single), 32);
      expect((l.lora!.channelNum, l.lora!.txEnabled), (12, true));
      expect(l.lora!.txPower, 0, reason: 'the other device keeps its own');
      expect(l.replace, isTrue);
    });

    test('an automatic slot becomes a number in the invitation', () {
      final d = device([team('A')], radio(slot: 0));
      expect(TeamLink.invite(d)!.lora!.channelNum, slotOf(d.lora, 'A'));
    });

    test('no invitation to a public channel', () {
      expect(
        TeamLink.invite(
          device([
            ChannelSettings(psk: [1]),
          ]),
        ),
        isNull,
      );
    });
  });

  test('automatic slot as in the firmware and in Cloud', () {
    int djb2(String s) =>
        s.codeUnits.fold(5381, (h, b) => (h * 33 + b) & 0xffffffff);
    expect(slotOf(radio(slot: 0), ''), djb2('LongFast') % 12 + 1);
    expect(
      slotOf(radio(slot: 0, preset: ModemPreset.LONG_SLOW), 'A'),
      djb2('A') % 24 + 1,
    );
  });

  group('plan', () {
    test('add: the new team is in use, the others stay', () {
      final p = JoinPlan(
        device([team('A'), team('B', key: 2)]),
        TeamLink([team('N', key: 3)]),
      );
      expect(names(p.after), ['N', 'A', 'B']);
      expect(p.removed, isEmpty);
      expect(p.changesRadio, isFalse);
      expect(p.after.lora.txPower, 13);
    });

    test('replace: the others go away', () {
      final p = JoinPlan(
        device([team('A'), team('B', key: 2)]),
        TeamLink([team('N', key: 3)], replace: true, lora: radio(slot: 3)),
      );
      expect(names(p.after), ['N']);
      expect(p.removed.map((s) => s.name), ['A', 'B']);
      expect(p.changesRadio, isTrue);
      expect(p.after.slot, 3);
      expect(p.after.lora.txPower, 13, reason: 'power is never changed');
    });

    test('remove: the others move up and nothing else changes', () {
      final d = device([
        team('A'),
        team('B', key: 2),
        team('C', key: 3, precision: 10),
      ]);
      final p = JoinPlan.remove(d, team('B', key: 2));
      expect(names(p.after), ['A', 'C']);
      expect(
        [for (final c in p.after.channels.take(3)) c.role],
        [Channel_Role.PRIMARY, Channel_Role.SECONDARY, Channel_Role.DISABLED],
      );
      expect(DeviceSettings.precisionOf(p.after.inUse[1]), 10);
      expect(p.removed.map((s) => s.name), ['B']);
      expect(p.kept.map((s) => s.name), ['A', 'C']);
      expect(p.changesRadio, isFalse);
      expect(p.after.sameRadio(d), isTrue);
      expect(d.inUse, hasLength(3), reason: 'needed for undo');
    });

    test('remove: only this key, and never the team in use', () {
      final d = device([team('A'), team('A', key: 2)]);
      final p = JoinPlan.remove(d, team('A', key: 2));
      expect(p.after.inUse.single.psk, List.filled(32, 1));
      expect(JoinPlan.remove(d, team('A')).changesNothing, isTrue);
      expect(JoinPlan.remove(d, team('X')).changesNothing, isTrue);
    });

    test('a team that is already there keeps its own choices', () {
      final p = JoinPlan(
        device([team('A'), team('B', key: 2, precision: 10)]),
        TeamLink([team('B', key: 2, precision: 32)]),
      );
      expect(names(p.after), ['B', 'A']);
      expect(DeviceSettings.precisionOf(p.team), 10);
      expect(
        JoinPlan(p.after, TeamLink([team('B', key: 2)])).changesNothing,
        isTrue,
      );
    });

    test('tells which team gets the position', () {
      final d = device([team('A', precision: 32)]);
      expect(JoinPlan(d, TeamLink([team('N', key: 3)])).positionTo!.name, 'A');
      final n = TeamLink([team('N', key: 3, precision: 13)]);
      expect(JoinPlan(d, n).positionTo!.name, 'N');
      expect(
        JoinPlan(device([team('A')]), TeamLink([team('N')])).positionTo,
        isNull,
      );
    });

    test('an automatic slot does not jump with the new name', () {
      final d = device([team('A')], radio(slot: 0));
      final p = JoinPlan(d, TeamLink([team('N', key: 3)]));
      expect(p.after.slot, d.slot);
      expect(p.after.lora.channelNum, d.slot);
      expect(p.changesRadio, isFalse);
    });

    test('several channels: tells new ones from the ones that stay', () {
      final p = JoinPlan(
        device([team('A')]),
        TeamLink([team('N', key: 3), team('M', key: 4)]),
      );
      expect(names(p.after), ['N', 'M', 'A']);
      expect(p.added.single.name, 'M');
      expect(p.kept.single.name, 'A');
    });

    test('two teams with the same name are told apart', () {
      final p = JoinPlan(
        device([team('A', precision: 32)]),
        TeamLink([team('A', key: 3)]),
      );
      expect(p.isAmbiguous(p.team) && p.isNew(p.team), isTrue);
      expect(p.isAmbiguous(p.positionTo!), isTrue);
      expect(p.isNew(p.positionTo!), isFalse);
    });

    test('keeps the hop limit, and tells when sending is switched on', () {
      final d = device([team('A')], radio()..txEnabled = false);
      final p = JoinPlan(
        d,
        TeamLink([team('N', key: 3)], lora: radio()..hopLimit = 7),
      );
      expect(p.after.lora.hopLimit, 3);
      expect(p.startsSending, isTrue);
      final fresh = JoinPlan(
        device([team('A')], Config_LoRaConfig()),
        TeamLink([team('N', key: 3)], lora: radio()..hopLimit = 7),
      );
      expect(fresh.after.lora.hopLimit, 7);
    });

    test('a channel without its own key keeps the one it used', () {
      final d = device([team('A'), ChannelSettings(name: 'B')]);
      expect(d.inUse[1].psk, team('A').psk);
      final p = JoinPlan(d, TeamLink([team('N', key: 3)]));
      expect(p.after.inUse[2].psk, team('A').psk);
      expect(JoinPlan(d, TeamLink([team('A')])).changesNothing, isTrue);
      final l = TeamLink([team('N', key: 3), ChannelSettings(name: 'M')]);
      expect(JoinPlan(d, l).after.inUse[1].psk, team('N', key: 3).psk);
    });

    test('a main channel without encryption stays that way', () {
      final d = device([
        ChannelSettings(name: 'Open'),
        ChannelSettings(name: 'B'),
      ]);
      final p = JoinPlan(d, TeamLink([team('N', key: 3)]));
      expect(p.after.inUse[1].psk, DeviceSettings.off);
      expect(p.after.inUse[2].psk, DeviceSettings.off);
      expect(p.kept.map(DeviceSettings.idOf), d.inUse.map(DeviceSettings.idOf));
      expect(TeamLink.invite(d), isNull);
      final again = TeamLink([ChannelSettings(name: 'Open')]);
      expect(JoinPlan(d, again).changesNothing, isTrue);
    });

    test('no exact position to a new public channel', () {
      final open = ChannelSettings(
        name: 'P',
        psk: [1],
        moduleSettings: ModuleSettings(positionPrecision: 32),
      );
      final p = JoinPlan(device([team('A')]), TeamLink([open]));
      expect(DeviceSettings.precisionOf(p.team), 15);
      // Firmware 2.8 lowers it by itself. That is not a failed change.
      final kept = JoinPlan(device([open]), TeamLink([team('N')])).after;
      final lowered = JoinPlan(p.after, TeamLink([team('N')])).after;
      expect(
        DeviceSettings.sameChannel(kept.channels[1], lowered.channels[1]),
        isTrue,
      );
    });

    test('says when it cannot be done', () {
      final n = TeamLink([team('N', key: 99)]);
      final full = device([for (var i = 1; i < 9; i++) team('T$i', key: i)]);
      expect(JoinPlan(full, n).problem, JoinProblem.noPlace);
      final fresh = device([team('A')], Config_LoRaConfig());
      expect(JoinPlan(fresh, n).problem, JoinProblem.noRadio);
      final custom = device([team('A')], radio(slot: 0)..usePreset = false);
      expect(JoinPlan(custom, n).problem, JoinProblem.unknownRadio);
    });
  });
}
