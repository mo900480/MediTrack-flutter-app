import 'dart:convert';
import 'dart:async';
import 'package:http/http.dart' as http;
import '../models/drug_result.dart';

class MedicineApiService {
  MedicineApiService({http.Client? client})
      : _client = client ?? http.Client(),
        _ownsClient = client == null;

  final http.Client _client;
  final bool _ownsClient;

  Future<List<DrugResult>> search(String query) async {
    final trimmedQuery = query.trim();
    if (trimmedQuery.isEmpty) return [];

    final escapedQuery = trimmedQuery
        .replaceAll(r'\', r'\\')
        .replaceAll('"', r'\"');
    final uri = Uri.https(
      'api.fda.gov',
      '/drug/label.json',
      {
        'search':
            'openfda.brand_name:"$escapedQuery" OR openfda.generic_name:"$escapedQuery"',
        'limit': '15',
      },
    );

    final response = await _client
        .get(uri)
        .timeout(const Duration(seconds: 15));
    if (response.statusCode == 404) return [];
    if (response.statusCode != 200) {
      throw MedicineApiException(
        'The FDA medicine service returned HTTP ${response.statusCode}.',
      );
    }

    final decoded = jsonDecode(response.body);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Unexpected FDA response format.');
    }
    final results = decoded['results'];
    if (results is! List) return [];
    return results
        .whereType<Map>()
        .map((item) => DrugResult.fromJson(Map<String, dynamic>.from(item)))
        .toList();
  }

  void dispose() {
    if (_ownsClient) _client.close();
  }
}

class MedicineApiException implements Exception {
  const MedicineApiException(this.message);

  final String message;

  @override
  String toString() => message;
}
