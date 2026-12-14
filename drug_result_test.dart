import 'package:flutter_test/flutter_test.dart';
import 'package:meditrack/models/drug_result.dart';

void main() {
  test('DrugResult parses OpenFDA nested metadata and label fields', () {
    final result = DrugResult.fromJson({
      'openfda': {
        'brand_name': ['Example'],
        'generic_name': ['example ingredient'],
        'manufacturer_name': ['Example Labs'],
      },
      'indications_and_usage': ['For demonstration'],
      'warnings': ['Ask a healthcare professional'],
    });

    expect(result.brandName, 'Example');
    expect(result.genericName, 'example ingredient');
    expect(result.manufacturer, 'Example Labs');
    expect(result.purpose, 'For demonstration');
    expect(result.warnings, 'Ask a healthcare professional');
  });

  test('DrugResult handles missing fields', () {
    final result = DrugResult.fromJson({});
    expect(result.brandName, 'Not listed');
    expect(result.genericName, 'Not listed');
    expect(result.manufacturer, 'Not listed');
    expect(result.warnings, 'Not listed');
  });

  test('DrugResult handles root-level fallback and malformed optional fields', () {
    final result = DrugResult.fromJson({
      'brand_name': 'Scalar brand',
      'generic_name': [],
      'manufacturer_name': null,
      'warnings': [null],
    });

    expect(result.brandName, 'Scalar brand');
    expect(result.genericName, 'Not listed');
    expect(result.manufacturer, 'Not listed');
    expect(result.warnings, 'Not listed');
  });
}
