import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:meditrack/services/medicine_api_service.dart';

void main() {
  test('search encodes user text and parses FDA label results', () async {
    Uri? requestedUri;
    final client = MockClient((request) async {
      requestedUri = request.url;
      return http.Response(
        jsonEncode({
          'results': [
            {
              'openfda': {
                'brand_name': ['Example'],
                'generic_name': ['example ingredient'],
                'manufacturer_name': ['Example Labs'],
              },
              'indications_and_usage': ['For demonstration'],
              'warnings': ['Read the label'],
            },
          ],
        }),
        200,
      );
    });
    final service = MedicineApiService(client: client);

    final results = await service.search('brand "with" spaces & symbols');

    expect(requestedUri!.host, 'api.fda.gov');
    expect(
      requestedUri!.queryParameters['search'],
      'openfda.brand_name:"brand \\"with\\" spaces & symbols" OR '
      'openfda.generic_name:"brand \\"with\\" spaces & symbols"',
    );
    expect(results.single.brandName, 'Example');
    expect(results.single.genericName, 'example ingredient');
  });

  test('404 is an empty result set', () async {
    final service = MedicineApiService(
      client: MockClient((_) async => http.Response('{}', 404)),
    );

    expect(await service.search('missing medicine'), isEmpty);
  });

  test('non-success responses are reported', () async {
    final service = MedicineApiService(
      client: MockClient((_) async => http.Response('{}', 503)),
    );

    expect(
      () => service.search('medicine'),
      throwsA(isA<MedicineApiException>()),
    );
  });
}
