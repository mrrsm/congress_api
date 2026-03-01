import 'dart:convert';

import 'package:http/http.dart' as http;

import 'query_params.dart';

/// Client for the Congress.gov API (v3).
///
/// Requires an API key from https://api.congress.gov/sign-up/
/// Rate limit: 5,000 requests per hour.
class CongressApiClient {
  CongressApiClient(
    this.apiKey, {
    String baseUrl = 'https://api.congress.gov',
    http.Client? client,
  })  : _baseUrl = baseUrl.endsWith('/') ? baseUrl : '$baseUrl/',
        _client = client ?? http.Client();

  final String apiKey;
  final String _baseUrl;
  final http.Client _client;

  String get _v3 => '${_baseUrl}v3';

  /// Low-level GET: request [path] (no leading slash) with optional [queryParams].
  /// Always requests JSON. Returns decoded response body; throws on HTTP error.
  Future<Map<String, dynamic>> get(
    String path, [
    Map<String, String>? queryParams,
    CongressQueryParams? params,
  ]) async {
    final query = <String, String>{
      'api_key': apiKey,
      'format': 'json',
      ...?queryParams,
      ...params?.toMap() ?? {},
    };
    final uri = Uri.parse('$_v3/$path').replace(queryParameters: query);
    final response = await _client.get(uri);
    if (response.statusCode != 200) {
      throw CongressApiException(
        statusCode: response.statusCode,
        body: response.body,
      );
    }
    return jsonDecode(response.body) as Map<String, dynamic>;
  }

  Map<String, String> _qp(CongressQueryParams? p) => p?.toMap() ?? {};

  /// Congress API expects type/chamber path segments in lowercase.
  static String _lc(String value) => value.toLowerCase();

  // ——— Bill ———
  Future<Map<String, dynamic>> getBills([CongressQueryParams? params]) =>
      get('bill', _qp(params));

  Future<Map<String, dynamic>> getBillsByCongress(
    int congress, [
    CongressQueryParams? params,
  ]) =>
      get('bill/$congress', _qp(params));

  Future<Map<String, dynamic>> getBillsByCongressAndType(
    int congress,
    String billType, [
    CongressQueryParams? params,
  ]) =>
      get('bill/$congress/${_lc(billType)}', _qp(params));

  Future<Map<String, dynamic>> getBill(
    int congress,
    String billType,
    int billNumber, [
    CongressQueryParams? params,
  ]) =>
      get('bill/$congress/${_lc(billType)}/$billNumber', _qp(params));

  Future<Map<String, dynamic>> getBillActions(
    int congress,
    String billType,
    int billNumber, [
    CongressQueryParams? params,
  ]) =>
      get('bill/$congress/${_lc(billType)}/$billNumber/actions', _qp(params));

  Future<Map<String, dynamic>> getBillAmendments(
    int congress,
    String billType,
    int billNumber, [
    CongressQueryParams? params,
  ]) =>
      get('bill/$congress/${_lc(billType)}/$billNumber/amendments', _qp(params));

  Future<Map<String, dynamic>> getBillCommittees(
    int congress,
    String billType,
    int billNumber, [
    CongressQueryParams? params,
  ]) =>
      get('bill/$congress/${_lc(billType)}/$billNumber/committees', _qp(params));

  Future<Map<String, dynamic>> getBillCosponsors(
    int congress,
    String billType,
    int billNumber, [
    CongressQueryParams? params,
  ]) =>
      get('bill/$congress/${_lc(billType)}/$billNumber/cosponsors', _qp(params));

  Future<Map<String, dynamic>> getBillRelatedBills(
    int congress,
    String billType,
    int billNumber, [
    CongressQueryParams? params,
  ]) =>
      get('bill/$congress/${_lc(billType)}/$billNumber/relatedbills', _qp(params));

  Future<Map<String, dynamic>> getBillSubjects(
    int congress,
    String billType,
    int billNumber, [
    CongressQueryParams? params,
  ]) =>
      get('bill/$congress/${_lc(billType)}/$billNumber/subjects', _qp(params));

  Future<Map<String, dynamic>> getBillSummaries(
    int congress,
    String billType,
    int billNumber, [
    CongressQueryParams? params,
  ]) =>
      get('bill/$congress/${_lc(billType)}/$billNumber/summaries', _qp(params));

  Future<Map<String, dynamic>> getBillText(
    int congress,
    String billType,
    int billNumber, [
    CongressQueryParams? params,
  ]) =>
      get('bill/$congress/${_lc(billType)}/$billNumber/text', _qp(params));

  Future<Map<String, dynamic>> getBillTitles(
    int congress,
    String billType,
    int billNumber, [
    CongressQueryParams? params,
  ]) =>
      get('bill/$congress/${_lc(billType)}/$billNumber/titles', _qp(params));

  // ——— Law ———
  Future<Map<String, dynamic>> getLaws(int congress, [CongressQueryParams? params]) =>
      get('law/$congress', _qp(params));

  Future<Map<String, dynamic>> getLawsByType(
    int congress,
    String lawType, [
    CongressQueryParams? params,
  ]) =>
      get('law/$congress/${_lc(lawType)}', _qp(params));

  Future<Map<String, dynamic>> getLaw(
    int congress,
    String lawType,
    int lawNumber, [
    CongressQueryParams? params,
  ]) =>
      get('law/$congress/${_lc(lawType)}/$lawNumber', _qp(params));

  // ——— Amendment ———
  Future<Map<String, dynamic>> getAmendments([CongressQueryParams? params]) =>
      get('amendment', _qp(params));

  Future<Map<String, dynamic>> getAmendmentsByCongress(
    int congress, [
    CongressQueryParams? params,
  ]) =>
      get('amendment/$congress', _qp(params));

  Future<Map<String, dynamic>> getAmendmentsByCongressAndType(
    int congress,
    String amendmentType, [
    CongressQueryParams? params,
  ]) =>
      get('amendment/$congress/${_lc(amendmentType)}', _qp(params));

  Future<Map<String, dynamic>> getAmendment(
    int congress,
    String amendmentType,
    String amendmentNumber, [
    CongressQueryParams? params,
  ]) =>
      get('amendment/$congress/${_lc(amendmentType)}/$amendmentNumber', _qp(params));

  Future<Map<String, dynamic>> getAmendmentActions(
    int congress,
    String amendmentType,
    String amendmentNumber, [
    CongressQueryParams? params,
  ]) =>
      get(
          'amendment/$congress/${_lc(amendmentType)}/$amendmentNumber/actions',
          _qp(params));

  Future<Map<String, dynamic>> getAmendmentCosponsors(
    int congress,
    String amendmentType,
    String amendmentNumber, [
    CongressQueryParams? params,
  ]) =>
      get(
          'amendment/$congress/${_lc(amendmentType)}/$amendmentNumber/cosponsors',
          _qp(params));

  Future<Map<String, dynamic>> getAmendmentAmendments(
    int congress,
    String amendmentType,
    String amendmentNumber, [
    CongressQueryParams? params,
  ]) =>
      get(
          'amendment/$congress/${_lc(amendmentType)}/$amendmentNumber/amendments',
          _qp(params));

  Future<Map<String, dynamic>> getAmendmentText(
    int congress,
    String amendmentType,
    String amendmentNumber, [
    CongressQueryParams? params,
  ]) =>
      get(
          'amendment/$congress/${_lc(amendmentType)}/$amendmentNumber/text',
          _qp(params));

  // ——— Summaries ———
  Future<Map<String, dynamic>> getSummaries([CongressQueryParams? params]) =>
      get('summaries', _qp(params));

  Future<Map<String, dynamic>> getSummariesByCongress(
    int congress, [
    CongressQueryParams? params,
  ]) =>
      get('summaries/$congress', _qp(params));

  // ——— Congress ———
  Future<Map<String, dynamic>> getCongresses([CongressQueryParams? params]) =>
      get('congress', _qp(params));

  Future<Map<String, dynamic>> getCongress(int congress) =>
      get('congress/$congress');

  Future<Map<String, dynamic>> getCurrentCongress() => get('congress/current');

  // ——— Member ———
  Future<Map<String, dynamic>> getMembers([CongressQueryParams? params]) =>
      get('member', _qp(params));

  Future<Map<String, dynamic>> getMember(String bioguideId) =>
      get('member/$bioguideId');

  Future<Map<String, dynamic>> getMemberSponsoredLegislation(
    String bioguideId, [
    CongressQueryParams? params,
  ]) =>
      get('member/$bioguideId/sponsored-legislation', _qp(params));

  Future<Map<String, dynamic>> getMemberCosponsoredLegislation(
    String bioguideId, [
    CongressQueryParams? params,
  ]) =>
      get('member/$bioguideId/cosponsored-legislation', _qp(params));

  Future<Map<String, dynamic>> getMembersByCongress(
    int congress, [
    CongressQueryParams? params,
  ]) =>
      get('member/congress/$congress', _qp(params));

  Future<Map<String, dynamic>> getMembersByState(
    String stateCode, [
    CongressQueryParams? params,
  ]) =>
      get('member/$stateCode', _qp(params));

  Future<Map<String, dynamic>> getMembersByStateAndDistrict(
    String stateCode,
    int district, [
    CongressQueryParams? params,
  ]) =>
      get('member/$stateCode/$district', _qp(params));

  Future<Map<String, dynamic>> getMembersByCongressStateAndDistrict(
    int congress,
    String stateCode,
    int district, [
    CongressQueryParams? params,
  ]) =>
      get('member/congress/$congress/$stateCode/$district', _qp(params));

  // ——— House vote (beta) ———
  Future<Map<String, dynamic>> getHouseVotes([CongressQueryParams? params]) =>
      get('house-vote', _qp(params));

  Future<Map<String, dynamic>> getHouseVotesByCongress(
    int congress, [
    CongressQueryParams? params,
  ]) =>
      get('house-vote/$congress', _qp(params));

  Future<Map<String, dynamic>> getHouseVotesByCongressAndSession(
    int congress,
    int session, [
    CongressQueryParams? params,
  ]) =>
      get('house-vote/$congress/$session', _qp(params));

  Future<Map<String, dynamic>> getHouseVote(
    int congress,
    int session,
    int voteNumber, [
    CongressQueryParams? params,
  ]) =>
      get('house-vote/$congress/$session/$voteNumber', _qp(params));

  Future<Map<String, dynamic>> getHouseVoteMembers(
    int congress,
    int session,
    int voteNumber, [
    CongressQueryParams? params,
  ]) =>
      get('house-vote/$congress/$session/$voteNumber/members', _qp(params));

  // ——— Committee ———
  Future<Map<String, dynamic>> getCommittees([CongressQueryParams? params]) =>
      get('committee', _qp(params));

  Future<Map<String, dynamic>> getCommitteesByChamber(
    String chamber, [
    CongressQueryParams? params,
  ]) =>
      get('committee/${_lc(chamber)}', _qp(params));

  Future<Map<String, dynamic>> getCommitteesByCongress(
    int congress, [
    CongressQueryParams? params,
  ]) =>
      get('committee/$congress', _qp(params));

  Future<Map<String, dynamic>> getCommitteesByCongressAndChamber(
    int congress,
    String chamber, [
    CongressQueryParams? params,
  ]) =>
      get('committee/$congress/${_lc(chamber)}', _qp(params));

  Future<Map<String, dynamic>> getCommittee(
    String chamber,
    String committeeCode,
  ) =>
      get('committee/${_lc(chamber)}/$committeeCode');

  Future<Map<String, dynamic>> getCommitteeByCongress(
    int congress,
    String chamber,
    String committeeCode,
  ) =>
      get('committee/$congress/${_lc(chamber)}/$committeeCode');

  Future<Map<String, dynamic>> getCommitteeBills(
    String chamber,
    String committeeCode, [
    CongressQueryParams? params,
  ]) =>
      get('committee/${_lc(chamber)}/$committeeCode/bills', _qp(params));

  Future<Map<String, dynamic>> getCommitteeReports(
    String chamber,
    String committeeCode, [
    CongressQueryParams? params,
  ]) =>
      get('committee/${_lc(chamber)}/$committeeCode/reports', _qp(params));

  Future<Map<String, dynamic>> getCommitteeNominations(
    String chamber,
    String committeeCode, [
    CongressQueryParams? params,
  ]) =>
      get('committee/${_lc(chamber)}/$committeeCode/nominations', _qp(params));

  Future<Map<String, dynamic>> getCommitteeHouseCommunications(
    String chamber,
    String committeeCode, [
    CongressQueryParams? params,
  ]) =>
      get('committee/${_lc(chamber)}/$committeeCode/house-communication', _qp(params));

  Future<Map<String, dynamic>> getCommitteeSenateCommunications(
    String chamber,
    String committeeCode, [
    CongressQueryParams? params,
  ]) =>
      get('committee/${_lc(chamber)}/$committeeCode/senate-communication', _qp(params));

  // ——— Committee report ———
  Future<Map<String, dynamic>> getCommitteeReportsList([
    CongressQueryParams? params,
  ]) =>
      get('committee-report', _qp(params));

  Future<Map<String, dynamic>> getCommitteeReportsByCongress(
    int congress, [
    CongressQueryParams? params,
  ]) =>
      get('committee-report/$congress', _qp(params));

  Future<Map<String, dynamic>> getCommitteeReportsByCongressAndType(
    int congress,
    String reportType, [
    CongressQueryParams? params,
  ]) =>
      get('committee-report/$congress/${_lc(reportType)}', _qp(params));

  Future<Map<String, dynamic>> getCommitteeReport(
    int congress,
    String reportType,
    int reportNumber,
  ) =>
      get('committee-report/$congress/${_lc(reportType)}/$reportNumber');

  Future<Map<String, dynamic>> getCommitteeReportText(
    int congress,
    String reportType,
    int reportNumber, [
    CongressQueryParams? params,
  ]) =>
      get(
          'committee-report/$congress/${_lc(reportType)}/$reportNumber/text',
          _qp(params));

  // ——— Committee print ———
  Future<Map<String, dynamic>> getCommitteePrints([
    CongressQueryParams? params,
  ]) =>
      get('committee-print', _qp(params));

  Future<Map<String, dynamic>> getCommitteePrintsByCongress(
    int congress, [
    CongressQueryParams? params,
  ]) =>
      get('committee-print/$congress', _qp(params));

  Future<Map<String, dynamic>> getCommitteePrintsByCongressAndChamber(
    int congress,
    String chamber, [
    CongressQueryParams? params,
  ]) =>
      get('committee-print/$congress/${_lc(chamber)}', _qp(params));

  Future<Map<String, dynamic>> getCommitteePrint(
    int congress,
    String chamber,
    int jacketNumber,
  ) =>
      get('committee-print/$congress/${_lc(chamber)}/$jacketNumber');

  Future<Map<String, dynamic>> getCommitteePrintText(
    int congress,
    String chamber,
    int jacketNumber, [
    CongressQueryParams? params,
  ]) =>
      get(
          'committee-print/$congress/${_lc(chamber)}/$jacketNumber/text',
          _qp(params));

  // ——— Committee meeting ———
  Future<Map<String, dynamic>> getCommitteeMeetings([
    CongressQueryParams? params,
  ]) =>
      get('committee-meeting', _qp(params));

  Future<Map<String, dynamic>> getCommitteeMeetingsByCongress(
    int congress, [
    CongressQueryParams? params,
  ]) =>
      get('committee-meeting/$congress', _qp(params));

  Future<Map<String, dynamic>> getCommitteeMeetingsByCongressAndChamber(
    int congress,
    String chamber, [
    CongressQueryParams? params,
  ]) =>
      get('committee-meeting/$congress/${_lc(chamber)}', _qp(params));

  Future<Map<String, dynamic>> getCommitteeMeeting(
    int congress,
    String chamber,
    String eventId,
  ) =>
      get('committee-meeting/$congress/${_lc(chamber)}/$eventId');

  // ——— Hearing ———
  Future<Map<String, dynamic>> getHearings([CongressQueryParams? params]) =>
      get('hearing', _qp(params));

  Future<Map<String, dynamic>> getHearingsByCongress(
    int congress, [
    CongressQueryParams? params,
  ]) =>
      get('hearing/$congress', _qp(params));

  Future<Map<String, dynamic>> getHearingsByCongressAndChamber(
    int congress,
    String chamber, [
    CongressQueryParams? params,
  ]) =>
      get('hearing/$congress/${_lc(chamber)}', _qp(params));

  Future<Map<String, dynamic>> getHearing(
    int congress,
    String chamber,
    int jacketNumber, [
    CongressQueryParams? params,
  ]) =>
      get('hearing/$congress/${_lc(chamber)}/$jacketNumber', _qp(params));

  // ——— Congressional record ———
  Future<Map<String, dynamic>> getCongressionalRecord([
    CongressQueryParams? params,
  ]) =>
      get('congressional-record', _qp(params));

  // ——— Daily congressional record ———
  Future<Map<String, dynamic>> getDailyCongressionalRecord([
    CongressQueryParams? params,
  ]) =>
      get('daily-congressional-record', _qp(params));

  Future<Map<String, dynamic>> getDailyCongressionalRecordByVolume(
    int volumeNumber, [
    CongressQueryParams? params,
  ]) =>
      get('daily-congressional-record/$volumeNumber', _qp(params));

  Future<Map<String, dynamic>> getDailyCongressionalRecordByVolumeAndIssue(
    int volumeNumber,
    int issueNumber, [
    CongressQueryParams? params,
  ]) =>
      get(
          'daily-congressional-record/$volumeNumber/$issueNumber',
          _qp(params));

  Future<Map<String, dynamic>> getDailyCongressionalRecordArticles(
    int volumeNumber,
    int issueNumber, [
    CongressQueryParams? params,
  ]) =>
      get(
          'daily-congressional-record/$volumeNumber/$issueNumber/articles',
          _qp(params));

  // ——— Bound congressional record ———
  Future<Map<String, dynamic>> getBoundCongressionalRecord([
    CongressQueryParams? params,
  ]) =>
      get('bound-congressional-record', _qp(params));

  Future<Map<String, dynamic>> getBoundCongressionalRecordByYear(
    int year, [
    CongressQueryParams? params,
  ]) =>
      get('bound-congressional-record/$year', _qp(params));

  Future<Map<String, dynamic>> getBoundCongressionalRecordByYearAndMonth(
    int year,
    int month, [
    CongressQueryParams? params,
  ]) =>
      get('bound-congressional-record/$year/$month', _qp(params));

  Future<Map<String, dynamic>> getBoundCongressionalRecordByDate(
    int year,
    int month,
    int day, [
    CongressQueryParams? params,
  ]) =>
      get('bound-congressional-record/$year/$month/$day', _qp(params));

  // ——— House communication ———
  Future<Map<String, dynamic>> getHouseCommunications([
    CongressQueryParams? params,
  ]) =>
      get('house-communication', _qp(params));

  Future<Map<String, dynamic>> getHouseCommunicationsByCongress(
    int congress, [
    CongressQueryParams? params,
  ]) =>
      get('house-communication/$congress', _qp(params));

  Future<Map<String, dynamic>> getHouseCommunicationsByCongressAndType(
    int congress,
    String communicationType, [
    CongressQueryParams? params,
  ]) =>
      get(
          'house-communication/$congress/${_lc(communicationType)}',
          _qp(params));

  Future<Map<String, dynamic>> getHouseCommunication(
    int congress,
    String communicationType,
    int communicationNumber,
  ) =>
      get(
          'house-communication/$congress/${_lc(communicationType)}/$communicationNumber');

  // ——— House requirement ———
  Future<Map<String, dynamic>> getHouseRequirements([
    CongressQueryParams? params,
  ]) =>
      get('house-requirement', _qp(params));

  Future<Map<String, dynamic>> getHouseRequirement(int requirementNumber) =>
      get('house-requirement/$requirementNumber');

  Future<Map<String, dynamic>> getHouseRequirementMatchingCommunications(
    int requirementNumber, [
    CongressQueryParams? params,
  ]) =>
      get(
          'house-requirement/$requirementNumber/matching-communications',
          _qp(params));

  // ——— Senate communication ———
  Future<Map<String, dynamic>> getSenateCommunications([
    CongressQueryParams? params,
  ]) =>
      get('senate-communication', _qp(params));

  Future<Map<String, dynamic>> getSenateCommunicationsByCongress(
    int congress, [
    CongressQueryParams? params,
  ]) =>
      get('senate-communication/$congress', _qp(params));

  Future<Map<String, dynamic>> getSenateCommunicationsByCongressAndType(
    int congress,
    String communicationType, [
    CongressQueryParams? params,
  ]) =>
      get(
          'senate-communication/$congress/${_lc(communicationType)}',
          _qp(params));

  Future<Map<String, dynamic>> getSenateCommunication(
    int congress,
    String communicationType,
    int communicationNumber,
  ) =>
      get(
          'senate-communication/$congress/${_lc(communicationType)}/$communicationNumber');

  // ——— Nomination ———
  Future<Map<String, dynamic>> getNominations([CongressQueryParams? params]) =>
      get('nomination', _qp(params));

  Future<Map<String, dynamic>> getNominationsByCongress(
    int congress, [
    CongressQueryParams? params,
  ]) =>
      get('nomination/$congress', _qp(params));

  Future<Map<String, dynamic>> getNomination(
    int congress,
    int nominationNumber,
  ) =>
      get('nomination/$congress/$nominationNumber');

  Future<Map<String, dynamic>> getNominationNominees(
    int congress,
    int nominationNumber,
    int ordinal, [
    CongressQueryParams? params,
  ]) =>
      get(
          'nomination/$congress/$nominationNumber/$ordinal',
          _qp(params));

  Future<Map<String, dynamic>> getNominationActions(
    int congress,
    int nominationNumber, [
    CongressQueryParams? params,
  ]) =>
      get('nomination/$congress/$nominationNumber/actions', _qp(params));

  Future<Map<String, dynamic>> getNominationCommittees(
    int congress,
    int nominationNumber, [
    CongressQueryParams? params,
  ]) =>
      get('nomination/$congress/$nominationNumber/committees', _qp(params));

  Future<Map<String, dynamic>> getNominationHearings(
    int congress,
    int nominationNumber, [
    CongressQueryParams? params,
  ]) =>
      get('nomination/$congress/$nominationNumber/hearings', _qp(params));

  // ——— CRS report ———
  Future<Map<String, dynamic>> getCrsReports([CongressQueryParams? params]) =>
      get('crsreport', _qp(params));

  Future<Map<String, dynamic>> getCrsReport(String reportNumber) =>
      get('crsreport/$reportNumber');

  // ——— Treaty ———
  Future<Map<String, dynamic>> getTreaties([CongressQueryParams? params]) =>
      get('treaty', _qp(params));

  Future<Map<String, dynamic>> getTreatiesByCongress(
    int congress, [
    CongressQueryParams? params,
  ]) =>
      get('treaty/$congress', _qp(params));

  Future<Map<String, dynamic>> getTreaty(
    int congress,
    int treatyNumber,
  ) =>
      get('treaty/$congress/$treatyNumber');

  Future<Map<String, dynamic>> getTreatyPartition(
    int congress,
    int treatyNumber,
    String treatySuffix,
  ) =>
      get('treaty/$congress/$treatyNumber/$treatySuffix');

  Future<Map<String, dynamic>> getTreatyActions(
    int congress,
    int treatyNumber, [
    CongressQueryParams? params,
  ]) =>
      get('treaty/$congress/$treatyNumber/actions', _qp(params));
}

/// Thrown when the Congress.gov API returns a non-200 response.
class CongressApiException implements Exception {
  CongressApiException({required this.statusCode, required this.body});

  final int statusCode;
  final String body;

  @override
  String toString() => 'CongressApiException: $statusCode $body';
}
