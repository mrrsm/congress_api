// One-off script to verify Congress API client against live API.
// Pass your Congress.gov API key as the first command-line argument.
import 'dart:io';

import 'package:congress_api/congress_api.dart';

void main(List<String> args) async {
  final apiKey = args.isNotEmpty ? args.first.trim() : null;
  if (apiKey == null || apiKey.isEmpty) {
    print('Usage: dart run tool/verify_api.dart <API_KEY>');
    print('Get an API key at https://api.congress.gov/sign-up/');
    exit(1);
  }

  final client = CongressApiClient(apiKey);
  final errors = <String>[];

  try {
    final bills = await client.getBills(const CongressQueryParams(limit: 1));
    if (bills['bills'] is! List) {
      if (bills['pagination'] == null) errors.add('getBills: unexpected response shape');
    }
    if (errors.isEmpty || !errors.last.startsWith('getBills')) {
      print('getBills(limit: 1): OK');
    }
  } catch (e) {
    errors.add('getBills: $e');
    print('getBills: $e');
  }

  try {
    final congress = await client.getCongress(118);
    final data = congress['congress'];
    final number = data is Map ? data['number'] : congress['congress'];
    if (number != 118) {
      errors.add('getCongress(118): expected 118, got $number');
    }
    print('getCongress(118): OK');
  } catch (e) {
    errors.add('getCongress: $e');
    print('getCongress: $e');
  }

  try {
    final current = await client.getCurrentCongress();
    if (current['congress'] == null) {
      errors.add('getCurrentCongress: missing congress');
    }
    print('getCurrentCongress(): OK');
  } catch (e) {
    errors.add('getCurrentCongress: $e');
    print('getCurrentCongress: $e');
  }

  try {
    final member = await client.getMember('L000174');
    final data = member['member'] ?? member;
    final bioguideId = data is Map ? data['bioguideId'] : null;
    if (bioguideId != 'L000174') {
      errors.add('getMember(L000174): got $bioguideId');
    }
    print('getMember(L000174): OK');
  } catch (e) {
    errors.add('getMember: $e');
    print('getMember: $e');
  }

  try {
    final stateMembers = await client.getMembersByState('CA', const CongressQueryParams(limit: 1));
    if (stateMembers['members'] is! List) {
      errors.add('getMembersByState(CA): expected members list');
    }
    print('getMembersByState(CA): OK');
  } catch (e) {
    errors.add('getMembersByState: $e');
    print('getMembersByState: $e');
  }

  try {
    final bill = await client.getBill(118, 'hr', 3076);
    final data = bill['bill'] ?? bill;
    if (data is! Map) {
      errors.add('getBill(118, hr, 3076): no bill object');
    } else {
      final type = data['billType'] ?? data['type'];
      final num = data['number'];
      if (num != 3076 && num != '3076') {
        errors.add('getBill(118, hr, 3076): expected number 3076, got $num');
      } else if (type != null && (type as String).toLowerCase() != 'hr') {
        errors.add('getBill(118, hr, 3076): expected type hr, got $type');
      }
    }
    print('getBill(118, hr, 3076): OK');
  } catch (e) {
    errors.add('getBill: $e');
    print('getBill: $e');
  }

  try {
    // API expects lowercase type; client must send 'hr' even when caller passes 'HR'.
    final bill = await client.getBill(118, 'HR', 3076);
    final data = bill['bill'] ?? bill;
    if (data is! Map) {
      errors.add('getBill(118, HR, 3076) [uppercase]: no bill object');
    } else {
      final num = data['number'];
      if (num != 3076 && num != '3076') {
        errors.add('getBill(118, HR, 3076): expected number 3076, got $num');
      }
    }
    print('getBill(118, HR, 3076) [uppercase type]: OK');
  } catch (e) {
    errors.add('getBill(uppercase type): $e');
    print('getBill(uppercase type): $e');
  }

  if (errors.isNotEmpty) {
    print('\nErrors (${errors.length}):');
    for (final e in errors) print('  $e');
    exit(1);
  }
  print('\nAll live API checks passed.');
}
