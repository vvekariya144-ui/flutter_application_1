class CategoryModel {
  final String id;
  final String name;
  final double rate;
  final String unit;
  final String description;
  final int itemCount;
  final String iconName;

  const CategoryModel({
    required this.id,
    required this.name,
    required this.rate,
    required this.unit,
    required this.description,
    this.itemCount = 50,
    this.iconName = 'more_horiz',
  });

  CategoryModel copyWith({
    String? id,
    String? name,
    double? rate,
    String? unit,
    String? description,
    int? itemCount,
    String? iconName,
  }) {
    return CategoryModel(
      id: id ?? this.id,
      name: name ?? this.name,
      rate: rate ?? this.rate,
      unit: unit ?? this.unit,
      description: description ?? this.description,
      itemCount: itemCount ?? this.itemCount,
      iconName: iconName ?? this.iconName,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'rate': rate,
      'unit': unit,
      'description': description,
      'item_count': itemCount,
      'icon_name': iconName,
    };
  }

  factory CategoryModel.fromMap(Map<String, dynamic> map) {
    return CategoryModel(
      id: map['id']?.toString() ?? '',
      name: map['name']?.toString() ?? '',
      rate: (map['rate'] as num?)?.toDouble() ?? 0.0,
      unit: map['unit']?.toString() ?? 'per piece',
      description: map['description']?.toString() ?? '',
      itemCount: (map['item_count'] as num?)?.toInt() ?? 50,
      iconName: map['icon_name']?.toString() ?? 'more_horiz',
    );
  }
}
