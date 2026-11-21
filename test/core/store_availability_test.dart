import 'package:flutter_test/flutter_test.dart';
import 'package:ssm_merchant/core/entities/store_availability.dart';
import 'package:ssm_merchant/core/error/exceptions.dart';
import 'package:ssm_merchant/core/models/store_availability_model.dart';

Map<String, dynamic> object({String mode = 'schedule', dynamic modes}) =>
    <String, dynamic>{
      'mode': mode,
      'is_accepting_orders': 1,
      'ignores_working_hours': false,
      'has_working_hours': '1',
      'within_working_hours': true,
      'timezone': 'Asia/Riyadh',
      'local_time': '2026-11-21 14:05',
      if (modes != null) 'modes': modes,
    };

void main() {
  group('AvailabilityMode.fromApi', () {
    test('reads the three modes, case-insensitively', () {
      expect(AvailabilityMode.fromApi('open'), AvailabilityMode.open);
      expect(AvailabilityMode.fromApi(' CLOSED '), AvailabilityMode.closed);
      expect(AvailabilityMode.fromApi('schedule'), AvailabilityMode.schedule);
    });

    test('anything else is unknown', () {
      expect(AvailabilityMode.fromApi('always'), AvailabilityMode.unknown);
      expect(AvailabilityMode.fromApi(null), AvailabilityMode.unknown);
    });
  });

  group('StoreAvailabilityModel', () {
    test('reads every field of the availability object', () {
      final StoreAvailability a = StoreAvailabilityModel.fromJson(object());

      expect(a.mode, AvailabilityMode.schedule);
      expect(a.isAcceptingOrders, isTrue);
      expect(a.ignoresWorkingHours, isFalse);
      expect(a.hasWorkingHours, isTrue);
      expect(a.withinWorkingHours, isTrue);
      expect(a.timezone, 'Asia/Riyadh');
      expect(a.localTime, '2026-11-21 14:05');
    });

    test('without a modes list, offers every mode', () {
      expect(
        StoreAvailabilityModel.fromJson(object()).modes,
        AvailabilityMode.selectable,
      );
    });

    test('reads modes as strings or objects, in display order', () {
      final StoreAvailability strings = StoreAvailabilityModel.fromJson(
        object(modes: <String>['closed', 'open']),
      );
      final StoreAvailability maps = StoreAvailabilityModel.fromJson(
        object(
          modes: <Map<String, dynamic>>[
            <String, dynamic>{'mode': 'schedule', 'label': 'x'},
            <String, dynamic>{'value': 'open'},
            <String, dynamic>{'key': 'nonsense'},
          ],
        ),
      );

      expect(strings.modes, <AvailabilityMode>[
        AvailabilityMode.open,
        AvailabilityMode.closed,
      ]);
      expect(maps.modes, <AvailabilityMode>[
        AvailabilityMode.open,
        AvailabilityMode.schedule,
      ]);
    });

    // The same parser serves all three endpoints that carry the object.
    for (final (String endpoint, Map<String, dynamic> response)
        in <(String, Map<String, dynamic>)>[
          ('/vendor/availability', <String, dynamic>{'availability': object()}),
          (
            '/vendor/update-active-status',
            <String, dynamic>{
              'message': 'ok',
              'active': true,
              'availability': object(mode: 'open'),
            },
          ),
          (
            '/vendor/working-hours',
            <String, dynamic>{
              'days': <dynamic>[],
              'timezone': 'Asia/Riyadh',
              'availability': object(),
            },
          ),
        ]) {
      test('fromResponse unwraps the $endpoint response', () {
        expect(
          StoreAvailabilityModel.fromResponse(response).timezone,
          'Asia/Riyadh',
        );
      });
    }

    test('fromResponse throws when availability is missing', () {
      expect(
        () => StoreAvailabilityModel.fromResponse(<String, dynamic>{
          'active': true,
        }),
        throwsA(isA<ServerException>()),
      );
    });

    test('tryFromResponse is null when availability is missing', () {
      expect(StoreAvailabilityModel.tryFromResponse('oops'), isNull);
    });
  });

  group('StoreAvailability.expecting', () {
    const StoreAvailability base = StoreAvailability(
      mode: AvailabilityMode.closed,
      isAcceptingOrders: false,
      withinWorkingHours: true,
    );

    test('open accepts orders and ignores the hours', () {
      final StoreAvailability next = base.expecting(AvailabilityMode.open);

      expect(next.isAcceptingOrders, isTrue);
      expect(next.ignoresWorkingHours, isTrue);
    });

    test('closed accepts nothing', () {
      expect(
        base
            .expecting(AvailabilityMode.open)
            .expecting(AvailabilityMode.closed)
            .isAcceptingOrders,
        isFalse,
      );
    });

    test('schedule follows whether it is within the hours', () {
      final StoreAvailability inside = base.expecting(
        AvailabilityMode.schedule,
      );
      const StoreAvailability outsideBase = StoreAvailability(
        mode: AvailabilityMode.open,
        isAcceptingOrders: true,
      );

      expect(inside.isAcceptingOrders, isTrue);
      expect(inside.ignoresWorkingHours, isFalse);
      expect(
        outsideBase.expecting(AvailabilityMode.schedule).isAcceptingOrders,
        isFalse,
      );
    });
  });
}
