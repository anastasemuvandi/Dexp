class Category {
  final int? id;
  final String name;
  final bool isCustom;

  const Category({this.id, required this.name, required this.isCustom});

  factory Category.fromMap(Map<String, dynamic> map) => Category(
        id: map['id'] as int?,
        name: map['name'] as String,
        isCustom: (map['is_custom'] as int) == 1,
      );

  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        'name': name,
        'is_custom': isCustom ? 1 : 0,
      };

  Category copyWith({int? id, String? name, bool? isCustom}) => Category(
        id: id ?? this.id,
        name: name ?? this.name,
        isCustom: isCustom ?? this.isCustom,
      );

  @override
  String toString() => name;
}
