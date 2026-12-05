import 'package:delivery_man_app/models/StartingSettings/starting_settings_model.dart';
import 'package:flutter_test/flutter_test.dart';

Map<String, dynamic> _body(Object? android, Object? ios,
        {bool isSuccessful = true}) =>
    {
      'isSuccessful': isSuccessful,
      'hasContent': true,
      'code': 200,
      'message': '',
      'detailed_error': null,
      'data': {
        'starting-setting': {
          'android_min_version': android,
          'ios_min_version': ios,
        },
      },
    };

int? _min(Map<String, dynamic> json, {required bool isIOS}) =>
    StartingSettingsModel.fromJson(json).minVersionFor(isIOS: isIOS);

void main() {
  group('StartingSettingsModel.minVersionFor', () {
    test('reads the field of the given platform', () {
      final body = _body(140, 160);
      expect(_min(body, isIOS: false), 140);
      expect(_min(body, isIOS: true), 160);
    });

    test('accepts int, double and numeric String', () {
      for (final raw in <Object>[150, 150.0, '150', ' 150 ']) {
        expect(_min(_body(raw, raw), isIOS: false), 150, reason: 'raw: $raw');
        expect(_min(_body(raw, raw), isIOS: true), 150, reason: 'raw: $raw');
      }
    });

    test('non-numeric String and null -> null', () {
      expect(_min(_body('abc', 'abc'), isIOS: false), isNull);
      expect(_min(_body(null, null), isIOS: true), isNull);
    });

    test('missing data -> null', () {
      expect(_min({'isSuccessful': true}, isIOS: false), isNull);
    });

    test('data that is not a Map -> null', () {
      expect(_min({'isSuccessful': true, 'data': [150]}, isIOS: false),
          isNull);
    });

    test('missing starting-setting -> null', () {
      expect(
          _min({
            'isSuccessful': true,
            'data': {
              'startingSetting': {'android_min_version': 150}
            },
          }, isIOS: false),
          isNull);
    });

    test('isSuccessful false -> null', () {
      expect(_min(_body(150, 150, isSuccessful: false), isIOS: false), isNull);
    });
  });
}
