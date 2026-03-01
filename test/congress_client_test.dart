import 'package:congress_api/congress_api.dart';
import 'package:test/test.dart';

import 'fake_http_client.dart';

void main() {
  group('CongressApiClient', () {
    test('get() builds correct URI with api_key and format=json', () async {
      final fake = FakeHttpClient(responseBody: '{"bills":[]}');
      final client = CongressApiClient('test-key', client: fake);

      await client.get('bill');

      expect(fake.lastRequestedUri, isNotNull);
      expect(fake.lastRequestedUri!.path, contains('v3/bill'));
      expect(fake.lastRequestedUri!.queryParameters['api_key'], 'test-key');
      expect(fake.lastRequestedUri!.queryParameters['format'], 'json');
    });

    test('get() uses custom baseUrl and normalizes trailing slash', () async {
      final fake = FakeHttpClient(responseBody: '{}');
      final client = CongressApiClient(
        'key',
        baseUrl: 'https://custom.example.com/',
        client: fake,
      );

      await client.get('congress');

      expect(
        fake.lastRequestedUri!.toString(),
        startsWith('https://custom.example.com/v3/congress'),
      );
    });

    test('get() with CongressQueryParams merges params into query', () async {
      final fake = FakeHttpClient(responseBody: '{}');
      final client = CongressApiClient('key', client: fake);
      const params = CongressQueryParams(
        limit: 50,
        offset: 10,
        currentMember: true,
      );

      await client.get('member/congress/118', null, params);

      final q = fake.lastRequestedUri!.queryParameters;
      expect(q['api_key'], 'key');
      expect(q['format'], 'json');
      expect(q['limit'], '50');
      expect(q['offset'], '10');
      expect(q['currentMember'], 'true');
    });

    test('get() with both queryParams and CongressQueryParams merges both', () async {
      final fake = FakeHttpClient(responseBody: '{}');
      final client = CongressApiClient('key', client: fake);
      await client.get(
        'bill',
        {'custom': 'value'},
        const CongressQueryParams(limit: 5),
      );

      final q = fake.lastRequestedUri!.queryParameters;
      expect(q['api_key'], 'key');
      expect(q['format'], 'json');
      expect(q['custom'], 'value');
      expect(q['limit'], '5');
    });

    test('get() on 200 returns decoded JSON', () async {
      const body = '{"bills":[{"number":1,"title":"Test"}]}';
      final fake = FakeHttpClient(responseBody: body);
      final client = CongressApiClient('key', client: fake);

      final result = await client.get('bill');

      expect(result, isA<Map<String, dynamic>>());
      expect(result['bills'], isA<List>());
      expect((result['bills'] as List).first['number'], 1);
      expect((result['bills'] as List).first['title'], 'Test');
    });

    test('get() on non-200 throws CongressApiException', () async {
      final fake = FakeHttpClient(
        responseBody: 'Not Found',
        statusCode: 404,
      );
      final client = CongressApiClient('key', client: fake);

      expect(
        () => client.get('bill/999/hr/1'),
        throwsA(isA<CongressApiException>()
            .having((e) => e.statusCode, 'statusCode', 404)
            .having((e) => e.body, 'body', 'Not Found')),
      );
    });

    test('getBills() requests bill path', () async {
      final fake = FakeHttpClient(responseBody: '{"bills":[]}');
      final client = CongressApiClient('key', client: fake);

      await client.getBills();

      expect(fake.lastRequestedUri!.path, endsWith('bill'));
    });

    test('getBill() builds correct path', () async {
      final fake = FakeHttpClient(responseBody: '{}');
      final client = CongressApiClient('key', client: fake);

      await client.getBill(118, 'hr', 3076);

      expect(fake.lastRequestedUri!.path, contains('bill/118/hr/3076'));
    });

    test('getBill() sends billType as lowercase to API', () async {
      final fake = FakeHttpClient(responseBody: '{}');
      final client = CongressApiClient('key', client: fake);

      await client.getBill(118, 'HR', 3076);
      expect(fake.lastRequestedUri!.path, contains('bill/118/hr/3076'));

      await client.getBillsByCongressAndType(119, 'HJRES');
      expect(fake.lastRequestedUri!.path, contains('bill/119/hjres'));
    });

    test('getMembersByCongress() includes path and optional params', () async {
      final fake = FakeHttpClient(responseBody: '{"members":[]}');
      final client = CongressApiClient('key', client: fake);
      const params = CongressQueryParams(currentMember: true, limit: 20);

      await client.getMembersByCongress(118, params);

      expect(fake.lastRequestedUri!.path, contains('member/congress/118'));
      expect(fake.lastRequestedUri!.queryParameters['currentMember'], 'true');
      expect(fake.lastRequestedUri!.queryParameters['limit'], '20');
    });

    test('getMember() requests member by bioguideId', () async {
      final fake = FakeHttpClient(responseBody: '{}');
      final client = CongressApiClient('key', client: fake);

      await client.getMember('L000174');

      expect(fake.lastRequestedUri!.path, contains('member/L000174'));
    });

    test('getCommittee() requests committee by chamber and code', () async {
      final fake = FakeHttpClient(responseBody: '{}');
      final client = CongressApiClient('key', client: fake);

      await client.getCommittee('house', 'hspw00');

      expect(fake.lastRequestedUri!.path, contains('committee/house/hspw00'));
    });

    test('getCommittee() sends chamber as lowercase to API', () async {
      final fake = FakeHttpClient(responseBody: '{}');
      final client = CongressApiClient('key', client: fake);

      await client.getCommittee('House', 'hspw00');
      expect(fake.lastRequestedUri!.path, contains('committee/house/hspw00'));

      await client.getCommitteesByChamber('SENATE');
      expect(fake.lastRequestedUri!.path, contains('committee/senate'));
    });

    test('getHouseVote() builds congress/session/voteNumber path', () async {
      final fake = FakeHttpClient(responseBody: '{}');
      final client = CongressApiClient('key', client: fake);

      await client.getHouseVote(119, 1, 17);

      expect(
        fake.lastRequestedUri!.path,
        contains('house-vote/119/1/17'),
      );
    });

    test('getTreaty() builds treaty path', () async {
      final fake = FakeHttpClient(responseBody: '{}');
      final client = CongressApiClient('key', client: fake);

      await client.getTreaty(118, 13);

      expect(fake.lastRequestedUri!.path, contains('treaty/118/13'));
    });

    test('getCrsReport() requests report by number', () async {
      final fake = FakeHttpClient(responseBody: '{}');
      final client = CongressApiClient('key', client: fake);

      await client.getCrsReport('R47175');

      expect(fake.lastRequestedUri!.path, contains('crsreport/R47175'));
    });

    test('getAmendment() builds amendment path', () async {
      final fake = FakeHttpClient(responseBody: '{}');
      final client = CongressApiClient('key', client: fake);

      await client.getAmendment(117, 'samdt', '2137');

      expect(
        fake.lastRequestedUri!.path,
        contains('amendment/117/samdt/2137'),
      );
    });

    test('getAmendment() sends amendmentType as lowercase to API', () async {
      final fake = FakeHttpClient(responseBody: '{}');
      final client = CongressApiClient('key', client: fake);

      await client.getAmendment(117, 'SAMDT', '2137');

      expect(
        fake.lastRequestedUri!.path,
        contains('amendment/117/samdt/2137'),
      );
    });

    test('getLaw() sends lawType as lowercase to API', () async {
      final fake = FakeHttpClient(responseBody: '{}');
      final client = CongressApiClient('key', client: fake);

      await client.getLaw(118, 'PL', 117);

      expect(fake.lastRequestedUri!.path, contains('law/118/pl/117'));
    });

    test('getCommitteeReport() sends reportType as lowercase to API', () async {
      final fake = FakeHttpClient(responseBody: '{}');
      final client = CongressApiClient('key', client: fake);

      await client.getCommitteeReport(118, 'HRPT', 1);

      expect(
        fake.lastRequestedUri!.path,
        contains('committee-report/118/hrpt/1'),
      );
    });

    test('getHouseCommunication() sends communicationType as lowercase to API', () async {
      final fake = FakeHttpClient(responseBody: '{}');
      final client = CongressApiClient('key', client: fake);

      await client.getHouseCommunication(118, 'EC', 1);

      expect(
        fake.lastRequestedUri!.path,
        contains('house-communication/118/ec/1'),
      );
    });
  });

  group('CongressApiException', () {
    test('toString() includes statusCode and body', () {
      final e = CongressApiException(
        statusCode: 500,
        body: 'Server error',
      );
      expect(e.toString(), contains('500'));
      expect(e.toString(), contains('Server error'));
    });
  });
}
