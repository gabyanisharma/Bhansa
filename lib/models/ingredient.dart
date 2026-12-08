class Ingredient {
  final String name;
  final double quantity;
  final String unit;
  final bool isLeftover;

  const Ingredient({
    required this.name,
    required this.quantity,
    required this.unit,
    this.isLeftover = false,
  });

  Ingredient copyWith({
    String? name,
    double? quantity,
    String? unit,
    bool? isLeftover,
  }) {
    return Ingredient(
      name: name ?? this.name,
      quantity: quantity ?? this.quantity,
      unit: unit ?? this.unit,
      isLeftover: isLeftover ?? this.isLeftover,
    );
  }

  String get quantityText =>
      quantity == quantity.roundToDouble()
          ? quantity.toInt().toString()
          : quantity.toString();
}