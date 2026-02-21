import 'package:congress_api/congress_api.dart';
import 'package:test/test.dart';

void main() {
  group('CongressQueryParams', () {
    test('toMap() returns empty map when all fields are null', () {
      const params = CongressQueryParams();
      expect(params.toMap(), isEmpty);
    });

    test('toMap() includes only non-null fields', () {
      const params = CongressQueryParams(
        limit: 25,
        offset: 0,
        fromDateTime: '2024-01-01T00:00:00Z',
        toDateTime: '2024-12-31T23:59:59Z',
        sort: 'updateDate+desc',
        currentMember: true,
        conference: false,
        y: 2024,
        m: 6,
        d: 15,
      );
      final map = params.toMap();
      expect(map['limit'], '25');
      expect(map['offset'], '0');
      expect(map['fromDateTime'], '2024-01-01T00:00:00Z');
      expect(map['toDateTime'], '2024-12-31T23:59:59Z');
      expect(map['sort'], 'updateDate+desc');
      expect(map['currentMember'], 'true');
      expect(map['conference'], 'false');
      expect(map['y'], '2024');
      expect(map['m'], '6');
      expect(map['d'], '15');
      expect(map.length, 10);
    });

    test('toMap() omits null and includes only set values', () {
      const params = CongressQueryParams(limit: 10, currentMember: false);
      final map = params.toMap();
      expect(map, {'limit': '10', 'currentMember': 'false'});
    });
  });
}
