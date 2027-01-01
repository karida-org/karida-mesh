import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:karida_mesh/app/map/geo.dart';
import 'package:karida_mesh/app/map/plans/plan_area.dart';
import 'package:karida_mesh/app/map/saved_areas.dart';
import 'package:karida_mesh/app/plans/plan_text.dart';
import 'package:karida_mesh/app/plans/plans_controller.dart';
import 'package:karida_mesh/data/mesh_store.dart';
import 'package:karida_mesh/data/plan.dart';
import 'package:karida_mesh/data/waypoint.dart';
import 'package:karida_mesh/log/app_log.dart';

import 'plan_cloud.dart';
import 'simple_areas.dart';

void main() {
  final binding = TestWidgetsFlutterBinding.ensureInitialized();

  Future<void> settle() async {
    for (var i = 0; i < 50; i++) {
      await Future<void>.delayed(Duration.zero);
    }
  }

  Plan plan(List<Object?> entries) => Plan.of({
    'id': 'p',
    'name': 'P',
    'note': '',
    'planned_on': '2027-01-16',
    'revision': 1,
    'content': {'type': 'FeatureCollection', 'features': entries},
  });

  test('reads what Karida Cloud saves and leaves out the rest', () {
    final p = plan([
      PlanCloud.point('1', 35.1, 139.2, name: ' Car ', symbol: 'parking'),
      PlanCloud.point('2', 35.2, 139.3, symbol: 'summit'),
      PlanCloud.point('3', 35.2, 139.3, symbol: 'from a newer version'),
      PlanCloud.point('3', 1, 1), // Twice the same number.
      PlanCloud.point('4', 91, 139),
      PlanCloud.line('5', [(35, 139), (35.01, 139)]),
      PlanCloud.line('6', [(35, 139)]),
      {
        'type': 'Feature',
        'id': '7',
        'geometry': {
          'type': 'Polygon',
          'coordinates': [
            [
              [139, 35],
              [139.1, 35],
              [139, 35.1],
              [139, 35],
            ],
          ],
        },
        'properties': null,
      },
      {
        'id': '8',
        'geometry': {
          'type': 'Circle',
          'coordinates': [1, 1],
        },
      },
      null,
      'text',
    ]);
    expect(
      [for (final x in p.points) (x.id, x.lat, x.lon, x.name, x.kind)],
      [
        ('1', 35.1, 139.2, 'Car', WaypointKind.car),
        ('2', 35.2, 139.3, '', WaypointKind.summit),
        ('3', 35.2, 139.3, '', WaypointKind.place),
      ],
    );
    expect(
      [for (final s in p.shapes) (s.closed, s.color, s.way.length)],
      [(false, PlanColor.blue, 2), (true, PlanColor.pink, 4)],
    );
    expect(p.metres, closeTo(1112, 2)); // Not the edge of the area.
    expect(p.date, DateTime(2027, 1, 16));
    expect('$p', 'Plan');
  });

  group('kept on the phone', () {
    late MeshStore store;
    late PlanCloud cloud;
    late Login login;
    late PlansController plans;
    late Directory folder;
    setUp(() {
      folder = Directory.systemTemp.createTempSync();
      store = MeshStore('${folder.path}/mesh.db');
      cloud = PlanCloud()
        ..draw('1', 'Ridge', day: '2027-01-16')
        ..draw('2', 'Valley', day: '2027-01-10')
        ..draw('3', 'Old', day: '2026-12-01')
        ..draw('4', 'Older', day: '2026-11-01')
        ..draw('5', 'Some day')
        ..draw('6', 'Today', day: '2027-01-02');
      login = Login();
      binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    });
    tearDown(() => folder.deleteSync(recursive: true));

    PlansController make() => plans = plansOf(
      store,
      cloud,
      login,
      log: AppLog(File('${folder.path}/log.jsonl')),
      clock: () => DateTime(2027, 1, 2, 6, 40),
    );

    Future<void> begin() async {
      make().begin();
      await settle();
    }

    void end() {
      plans.dispose();
      store.close();
    }

    test('in the order in which they are needed', () async {
      await begin();
      expect(plans.coming.map((p) => p.name), ['Today', 'Valley', 'Ridge']);
      expect(plans.others.map((p) => p.name), ['Some day', 'Old', 'Older']);
      expect(plans.checked, DateTime(2027, 1, 2, 6, 40));
      final r = cloud.requests.first;
      expect(r.headers['Authorization'], 'Bearer token');
      // With this header the server would answer for somebody else.
      expect(r.headers.keys, isNot(contains('x-effective-uid')));
      end();
    });

    test('open without internet, also after a restart', () async {
      await begin();
      plans.dispose();
      store.close();
      store = MeshStore('${folder.path}/mesh.db');
      cloud.offline = true;
      await begin();
      expect(plans.coming, hasLength(3));
      expect(plans.failed, isTrue);
      expect(plans.checked, isNotNull);
      end();
      final log = File('${folder.path}/log.jsonl').readAsStringSync();
      expect(log, contains('plans_loaded'));
      for (final secret in ['Ridge', 'token', 'cloud.test', '2027-01-16']) {
        expect(log, isNot(contains(secret)));
      }
    });

    test('only what has changed is loaded again', () async {
      await begin();
      final same = plans.find('2');
      cloud
        ..requests.clear()
        ..draw('1', 'Ridge, later', day: '2027-01-17')
        ..rows.remove('3');
      plans.refresh();
      await settle();
      expect(cloud.requests, hasLength(2));
      expect(cloud.requests.last.url.queryParameters['id'], 'in.(1)');
      expect(plans.find('1')!.name, 'Ridge, later');
      expect(plans.find('3'), isNull);
      expect(identical(plans.find('2'), same), isTrue);
      end();
    });

    test('deleted while it was loading', () async {
      cloud.between = () => cloud.rows.remove('1');
      await begin();
      expect(plans.find('1'), isNull);
      expect(plans.failed, isFalse);
      end();
    });

    test('a strange answer deletes nothing', () async {
      await begin();
      for (final answer in [
        http.Response('<html>Wi-Fi</html>', 200),
        http.Response('{}', 200),
        http.Response('[{"id": 1}]', 200),
        http.Response('{"message": "JWT expired"}', 401),
        http.Response('', 503),
      ]) {
        cloud.instead = () => answer;
        plans.refresh();
        await settle();
        expect(plans.failed, isTrue);
        expect(plans.coming, hasLength(3));
      }
      cloud.instead = null;
      plans.refresh();
      await settle();
      expect(plans.failed, isFalse);
      end();
    });

    test('go with the person, but not when the login only ended', () async {
      await begin();
      login.become(null);
      await settle();
      expect(plans.coming, hasLength(3));
      login.become('a');
      await settle();
      login.become(null, out: true);
      expect(plans.coming, isEmpty);
      expect(plans.isKept, isFalse);
      expect(store.plans.revisions, isEmpty);
      end();
    });

    test('somebody else whose account is not complete yet', () async {
      await begin();
      login.become(null);
      expect(plans.isKept, isTrue);
      login.become('b', ready: false);
      expect(plans.isKept, isFalse);
      expect(store.plans.revisions, isEmpty);
      end();
    });

    test('somebody else signs in while the plans come', () async {
      cloud.instead = () {
        if (cloud.requests.length == 2) {
          cloud.rows.remove('1');
          login.become('b');
        }
        return null;
      };
      await begin();
      expect(store.plans.account, 'b');
      expect(plans.find('1'), isNull);
      expect(plans.coming, hasLength(2));
      end();
    });

    test('nobody gets the plans of somebody else', () async {
      await begin();
      cloud.rows.clear();
      login.become('b');
      expect(plans.coming, isEmpty);
      await settle();
      expect(plans.isKept, isTrue);
      expect([...plans.coming, ...plans.others], isEmpty);
      end();
    });

    for (final (part, requests) in [('list', 1), ('plans', 2)]) {
      test('signed out while the $part came', () async {
        cloud.instead = () {
          if (cloud.requests.length == requests) login.become(null, out: true);
          return null;
        };
        await begin();
        expect(cloud.requests, hasLength(requests));
        expect(store.plans.revisions, isEmpty);
        expect(store.plans.account, isNull);
        expect(plans.isKept, isFalse);
        end();
      });
    }

    test('a point keeps its number', () async {
      cloud.draw('1', 'Ridge', entries: [PlanCloud.point('x', 35, 139)]);
      await begin();
      final p = plans.find('1')!;
      expect(plans.waypoint(p, p.points.single).id, 0);
      final n = plans.toSend(p, p.points.single)!.id;
      expect(n, lessThan(0));
      expect(plans.toSend(p, p.points.single)!.id, n);
      expect(plans.waypoint(p, p.points.single).id, n);
      expect(plans.origin(n)!.$2!.id, 'x');
      cloud.draw('1', 'Ridge');
      plans.refresh();
      await settle();
      expect(plans.origin(n)!.$2, isNull);
      end();
    });
  });

  test('the map for a plan', () async {
    const a = Spot(35.4, 139.1), b = Spot(35.46, 139.16);
    final area = PlanArea(const [a, b]);
    expect(area.km, 9); // 6.7 km and the margin.
    expect(PlanArea(const [a]).km, 5);
    expect(PlanArea(const [a, Spot(35.7, 139.1)]).isLarge, isTrue);
    for (final s in [a, b]) {
      expect(inSquare(s, area.centre, area.km * 1000), isTrue);
    }

    final store = SimpleAreas();
    final areas = SavedAreas(store);
    expect(area.find(areas), isNull);
    areas.save(area.plan('Ridge'), language: 'en');
    await settle();
    expect(area.find(areas)!.ready, isFalse);
    await store.arrives(1);
    await settle();
    await store.arrives(1);
    await settle();
    expect(area.find(areas)!.ready, isTrue);
    expect(area.isSaved(areas), isTrue);

    // Two maps next to each other, with and without a hole between them.
    const far = Spot(35.6, 139.1);
    final long = plan([
      PlanCloud.line('1', [(a.lat, a.lon), (far.lat, far.lon)]),
    ]);
    final wide = PlanArea(long.closeSpots);
    expect(wide.isLarge, isTrue);
    expect(long.closeSpots, hasLength(46)); // Every 500 m.
    expect(identical(long.closeSpots, long.closeSpots), isTrue);
    final country = plan([
      PlanCloud.line('1', [(26, 127), (45, 142), (26, 127), (45, 142)]),
    ]);
    expect(country.closeSpots.length, lessThan(5100));
    expect(wide.find(areas), isNull);
    Future<void> save(double lat, double km) async {
      areas.save(
        AreaPlan(
          key: '$lat',
          name: '',
          centre: Spot(lat, 139.1),
          km: km,
          made: DateTime(2027),
        ),
        language: 'en',
      );
      for (var i = 0; i < 2; i++) {
        await settle();
        await store.arrives(1);
      }
      await settle();
    }

    await save(far.lat, 5);
    expect(wide.isSaved(areas), isFalse);
    await save(35.52, 20);
    expect(wide.isSaved(areas), isTrue);
    areas.dispose();
  });
}
