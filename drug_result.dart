class DrugResult {
  const DrugResult({
    required this.brandName,
    required this.genericName,
    required this.manufacturer,
    required this.purpose,
    required this.warnings,
  });

  final String brandName;
  final String genericName;
  final String manufacturer;
  final String purpose;
  final String warnings;

  factory DrugResult.fromJson(Map<String, dynamic> json) {
    // OpenFDA places brand, generic, and manufacturer names inside `openfda`.
    // Some fixtures/older responses may expose the same fields at the root,
    // so keep a safe root-level fallback.
    final openFda = json['openfda'];
    final metadata = openFda is Map
        ? Map<String, dynamic>.from(openFda)
        : const <String, dynamic>{};

    String first(Object? value) {
      final item = value is List
          ? (value.isEmpty ? null : value.first)
          : value;
      if (item == null || item.toString().trim().isEmpty) {
        return 'Not listed';
      }
      return item.toString().trim();
    }

    String field(String key) => first(metadata[key] ?? json[key]);

    return DrugResult(
      brandName: field('brand_name'),
      genericName: field('generic_name'),
      manufacturer: field('manufacturer_name'),
      purpose: first(json['indications_and_usage']),
      warnings: first(json['warnings']),
    );
  }
}
