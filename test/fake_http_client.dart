import 'dart:convert';

import 'package:http/http.dart' as http;

/// Fake [http.Client] that returns predefined responses and records requests.
class FakeHttpClient extends http.BaseClient {
  FakeHttpClient({this.responseBody = '{}', this.statusCode = 200});

  final String responseBody;
  final int statusCode;

  Uri? lastRequestedUri;
  final List<Uri> requestedUris = [];

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    lastRequestedUri = request.url;
    requestedUris.add(request.url);
    final bodyBytes = utf8.encode(responseBody);
    return http.StreamedResponse(
      Stream.value(bodyBytes),
      statusCode,
      contentLength: bodyBytes.length,
    );
  }
}
