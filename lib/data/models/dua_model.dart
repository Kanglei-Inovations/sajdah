class DuaModel {
  final String id;
  final String categoryKey; // Key matching Translation e.g. 'dua_morning'
  final String arabic;
  final String transliteration;
  final String translation;
  final String reference;
  bool isFavorite;

  DuaModel({
    required this.id,
    required this.categoryKey,
    required this.arabic,
    required this.transliteration,
    required this.translation,
    required this.reference,
    this.isFavorite = false,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'categoryKey': categoryKey,
        'arabic': arabic,
        'transliteration': transliteration,
        'translation': translation,
        'reference': reference,
        'isFavorite': isFavorite,
      };

  factory DuaModel.fromJson(Map<String, dynamic> json) => DuaModel(
        id: json['id'],
        categoryKey: json['categoryKey'],
        arabic: json['arabic'],
        transliteration: json['transliteration'],
        translation: json['translation'],
        reference: json['reference'],
        isFavorite: json['isFavorite'] ?? false,
      );
}
