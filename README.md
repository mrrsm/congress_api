# Congress API (Dart)

A Dart library for the [Congress.gov API](https://api.congress.gov/) (v3). Use it in Dart CLI apps or Flutter apps to access bills, members, committees, votes, nominations, treaties, and other legislative data.

**Requirements:** An API key from [Congress.gov Sign-up](https://api.congress.gov/sign-up/). Rate limit: 5,000 requests per hour.

---

## Managing dependencies with mise

This project uses [mise](https://mise.jdx.dev/) and a `mise.toml` file to pin the Dart and Flutter versions.

1. **Install mise** (if needed):  
   [https://mise.jdx.dev/getting-started.html](https://mise.jdx.dev/getting-started.html)

2. **Install tools** (from the project root):

   ```bash
   mise install
   ```

   This installs the Dart and Flutter versions defined in `mise.toml`.

3. **Use the tools** in this directory:

   ```bash
   mise exec -- dart pub get
   mise exec -- dart analyze
   mise exec -- flutter pub get
   ```

   Or activate the project so your shell uses these versions:

   ```bash
   eval "$(mise activate)"
   cd /path/to/congress_api
   dart pub get
   ```

---

## Building the Dart library

From the package root (where `pubspec.yaml` and `lib/` live):

1. **Install dependencies:**

   ```bash
   mise exec -- dart pub get
   ```

   Or, if Dart is already on your PATH:

   ```bash
   dart pub get
   ```

2. **Verify the package:**

   ```bash
   mise exec -- dart analyze
   ```

3. **Run tests** (when you add any):

   ```bash
   mise exec -- dart test
   ```

The package is a **library**: it does not produce an executable. It is built when you depend on it from another Dart or Flutter project (see below). To publish to [pub.dev](https://pub.dev), run:

```bash
dart pub publish --dry-run   # check first
dart pub publish             # when ready
```

---

## Using the module in a Flutter app

### 1. Add the dependency

**Option A – Local path (development):**

In your Flutter app’s `pubspec.yaml`:

```yaml
dependencies:
  flutter:
    sdk: flutter
  congress_api:
    path: ../congress_api   # path to this repo
```

**Option B – Git:**

```yaml
dependencies:
  congress_api:
    git:
      url: https://github.com/mrrsm/congress_api.git
      ref: main
```

**Option C – After publishing to pub.dev:**

```yaml
dependencies:
  congress_api: ^1.0.0
```

Then install:

```bash
cd your_flutter_app
flutter pub get
```

### 2. Use the client in your Flutter app

```dart
import 'package:congress_api/congress_api.dart';

void main() async {
  final client = CongressApiClient('YOUR_API_KEY');

  // Bills
  final bills = await client.getBills(CongressQueryParams(limit: 10));
  final bill = await client.getBill(118, 'hr', 3076);

  // Members
  final members = await client.getMembersByCongress(118,
      CongressQueryParams(currentMember: true, limit: 20));
  final member = await client.getMember('L000174');

  // Committees, votes, nominations, treaties, etc.
  final committees = await client.getCommitteesByChamber('house');
  final vote = await client.getHouseVote(119, 1, 17);
}
```

### 3. Example: loading bills in a Flutter widget

```dart
import 'package:flutter/material.dart';
import 'package:congress_api/congress_api.dart';

class BillsScreen extends StatefulWidget {
  const BillsScreen({super.key, required this.apiKey});
  final String apiKey;

  @override
  State<BillsScreen> createState() => _BillsScreenState();
}

class _BillsScreenState extends State<BillsScreen> {
  List<dynamic>? bills;
  String? error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final client = CongressApiClient(widget.apiKey);
    try {
      final data = await client.getBills(
        const CongressQueryParams(limit: 25, offset: 0),
      );
      setState(() {
        bills = data['bills'] as List<dynamic>? ?? [];
        error = null;
      });
    } catch (e) {
      setState(() {
        bills = null;
        error = e.toString();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (error != null) return Text('Error: $error');
    if (bills == null) return const CircularProgressIndicator();
    return ListView.builder(
      itemCount: bills!.length,
      itemBuilder: (context, i) {
        final b = bills![i] as Map<String, dynamic>;
        final title = b['title'] ?? b['latestAction']?['text'] ?? 'No title';
        return ListTile(title: Text(title.toString()));
      },
    );
  }
}
```

Store your API key securely (e.g. environment variables or a secrets manager), and do not commit it to version control.

---

## API overview

The client exposes typed methods for all Congress.gov v3 endpoints. Responses are decoded JSON (`Map<String, dynamic>`).

| Area | Examples |
|------|----------|
| **Bills** | `getBills`, `getBill(congress, type, number)`, `getBillActions`, `getBillCosponsors`, `getBillText`, … |
| **Laws** | `getLaws`, `getLaw(congress, type, number)` |
| **Amendments** | `getAmendments`, `getAmendment(congress, type, number)`, `getAmendmentActions`, … |
| **Summaries** | `getSummaries`, `getSummariesByCongress` |
| **Congress** | `getCongresses`, `getCongress`, `getCurrentCongress` |
| **Members** | `getMembers`, `getMember(bioguideId)`, `getMembersByCongress`, `getMemberSponsoredLegislation`, … |
| **House votes** | `getHouseVotes`, `getHouseVote(congress, session, voteNumber)`, `getHouseVoteMembers` |
| **Committees** | `getCommittees`, `getCommittee(chamber, code)`, `getCommitteeBills`, `getCommitteeReports`, … |
| **Committee reports** | `getCommitteeReportsList`, `getCommitteeReport(congress, type, number)`, `getCommitteeReportText` |
| **Committee prints** | `getCommitteePrints`, `getCommitteePrint(congress, chamber, jacketNumber)`, … |
| **Committee meetings** | `getCommitteeMeetings`, `getCommitteeMeeting(congress, chamber, eventId)` |
| **Hearings** | `getHearings`, `getHearing(congress, chamber, jacketNumber)` |
| **Congressional record** | `getCongressionalRecord`, `getDailyCongressionalRecord`, `getBoundCongressionalRecord`, … |
| **House/Senate communications** | `getHouseCommunications`, `getSenateCommunications`, … |
| **House requirements** | `getHouseRequirements`, `getHouseRequirement(number)` |
| **Nominations** | `getNominations`, `getNomination(congress, number)`, `getNominationActions`, … |
| **CRS reports** | `getCrsReports`, `getCrsReport(reportNumber)` |
| **Treaties** | `getTreaties`, `getTreaty(congress, number)`, `getTreatyActions`, … |

Optional query parameters (pagination, date filters, etc.) are passed via `CongressQueryParams` where supported:

```dart
CongressQueryParams(
  limit: 50,
  offset: 0,
  fromDateTime: '2024-01-01T00:00:00Z',
  toDateTime: '2024-12-31T23:59:59Z',
  sort: 'updateDate+desc',
  currentMember: true,  // for member endpoints
)
```

For any path not covered by a named method, use the low-level `get`:

```dart
final data = await client.get('bill/118/hr/3076');
```

---

## License

See repository license (if any). Congress.gov data is subject to the [Library of Congress](https://www.loc.gov/legal/) and [data.gov](https://data.gov/) policies.
