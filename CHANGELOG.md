# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [1.0.0] - 2025-02-21

### Added

- Initial release of the Congress.gov API (v3) Dart client.
- `CongressApiClient` with configurable API key, base URL, and optional `http.Client`.
- Low-level `get(path, [queryParams, params])` for any API path.
- Typed methods for all Congress.gov v3 endpoints:
  - Bills (list, by congress/type, detail, actions, amendments, committees, cosponsors, related bills, subjects, summaries, text, titles)
  - Laws (by congress, type, and number)
  - Amendments (list, detail, actions, cosponsors, amendments, text)
  - Summaries (list, by congress)
  - Congress (list, by number, current)
  - Members (list, by bioguideId, by congress/state/district, sponsored/cosponsored legislation)
  - House roll call votes (list, by congress/session, detail, members)
  - Committees (list, by chamber/congress, detail, bills, reports, nominations, communications)
  - Committee reports (list, detail, text)
  - Committee prints (list, detail, text)
  - Committee meetings (list, detail)
  - Hearings (list, detail)
  - Congressional record (general, daily, bound; volume/issue/articles and year/month/day variants)
  - House and Senate communications (list, by congress/type, detail)
  - House requirements (list, detail, matching communications)
  - Nominations (list, detail, nominees, actions, committees, hearings)
  - CRS reports (list, by report number)
  - Treaties (list, detail, partition, actions)
- `CongressQueryParams` for optional query parameters (limit, offset, fromDateTime, toDateTime, sort, currentMember, conference, y, m, d).
- `CongressApiException` for non-200 API responses (statusCode and body).
- Test suite (`dart test`) with `CongressQueryParams` tests and client tests using a fake HTTP client (no live API calls).

[Unreleased]: https://github.com/mrrsm/congress_api/compare/v1.0.0...HEAD
[1.0.0]: https://github.com/mrrsm/congress_api/releases/tag/v1.0.0
