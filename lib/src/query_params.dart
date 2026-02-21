/// Optional query parameters for Congress.gov API requests.
///
/// Not all parameters apply to every endpoint; see the API documentation.
/// [CongressApiClient] merges these with the required [api_key] and `format=json`.
class CongressQueryParams {
  const CongressQueryParams({
    this.limit,
    this.offset,
    this.fromDateTime,
    this.toDateTime,
    this.sort,
    this.currentMember,
    this.conference,
    this.y,
    this.m,
    this.d,
  });

  /// Number of records to return (max 250).
  final int? limit;

  /// Starting record index (0-based).
  final int? offset;

  /// Filter by update date start (YYYY-MM-DDTHH:mm:ssZ).
  final String? fromDateTime;

  /// Filter by update date end (YYYY-MM-DDTHH:mm:ssZ).
  final String? toDateTime;

  /// Sort order, e.g. `updateDate+asc` or `updateDate+desc`.
  final String? sort;

  /// For member endpoints: filter by current member (true/false).
  final bool? currentMember;

  /// For committee reports: include conference reports (true/false).
  final bool? conference;

  /// Year (e.g. congressional record).
  final int? y;

  /// Month (e.g. congressional record).
  final int? m;

  /// Day (e.g. congressional record).
  final int? d;

  /// Converts to a map of query string keys/values; omits nulls.
  Map<String, String> toMap() {
    final map = <String, String>{};
    if (limit != null) map['limit'] = limit.toString();
    if (offset != null) map['offset'] = offset.toString();
    if (fromDateTime != null) map['fromDateTime'] = fromDateTime!;
    if (toDateTime != null) map['toDateTime'] = toDateTime!;
    if (sort != null) map['sort'] = sort!;
    if (currentMember != null) map['currentMember'] = currentMember.toString();
    if (conference != null) map['conference'] = conference.toString();
    if (y != null) map['y'] = y.toString();
    if (m != null) map['m'] = m.toString();
    if (d != null) map['d'] = d.toString();
    return map;
  }
}
