class Ingredient {
  final String name;
  final double confidence;

  Ingredient({required this.name, required this.confidence});

  factory Ingredient.fromJson(Map<String, dynamic> json) {
    return Ingredient(
      name: json['name'] ?? 'Unknown',
      confidence: (json['value'] as num?)?.toDouble() ?? 0.0,
    );
  }

  Ingredient copyWith({
    String? name,
    double? confidence,
  }) {
    return Ingredient(
      name: name ?? this.name,
      confidence: confidence ?? this.confidence,
    );
  }
}
