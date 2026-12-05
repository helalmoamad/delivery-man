import 'package:delivery_man_app/shared/version_update/version_update.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('decide', () {
    final cases = <(int, int?, UpdateKind)>[
      (150, null, UpdateKind.none),
      (150, 150, UpdateKind.none),
      (150, 120, UpdateKind.none),
      (150, 151, UpdateKind.optional),
      (150, 199, UpdateKind.optional),
      (55, 76, UpdateKind.optional),
      (150, 200, UpdateKind.mandatory),
      (55, 120, UpdateKind.mandatory),
      (250, 300, UpdateKind.mandatory),
      (100, 301, UpdateKind.mandatory),
      (30, 30, UpdateKind.none),
    ];
    for (final (current, min, expected) in cases) {
      test('current $current, min $min -> $expected', () {
        expect(VersionUpdate.decide(current: current, minVersion: min),
            expected);
      });
    }
  });
}
