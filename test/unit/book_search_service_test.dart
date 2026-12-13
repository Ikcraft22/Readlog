import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:readlog/data/services/book_search_service.dart';

void main() {
  test('recommendations use Google Books without an API key', () async {
    final requests = <Uri>[];
    final service = BookSearchService(
      client: MockClient((request) async {
        requests.add(request.url);
        if (request.url.host == 'openlibrary.org') {
          return http.Response('{"works":[]}', 200);
        }
        return http.Response(
          jsonEncode({
            'items': [
              {
                'id': 'book-id',
                'volumeInfo': {'title': 'A book'},
              },
            ],
          }),
          200,
        );
      }),
    );

    final result = await service.fetchRecommendations(period: 'monthly');
    final googleRequests = requests
        .where((uri) => uri.host == 'www.googleapis.com')
        .toList();

    expect(result.shelves, hasLength(2));
    expect(googleRequests, isNotEmpty);
    expect(
      googleRequests.every((uri) => !uri.queryParameters.containsKey('key')),
      isTrue,
    );
    expect(result.warning, isNull);
  });

  test(
    'recommendations surface catalog rate limits without throwing',
    () async {
      final service = BookSearchService(
        client: MockClient((_) async => http.Response('', 429)),
      );

      final result = await service.fetchRecommendations(period: 'weekly');

      expect(result.shelves, isEmpty);
      expect(result.warning, contains('límite temporal'));
    },
  );
}
