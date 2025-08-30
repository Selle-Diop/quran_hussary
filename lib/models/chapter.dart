class Chapter {
  final int id;
  final int revelationOrder;
  final String nameSimple;
  final String nameComplex;
  final String nameArabic;
  final int versesCount;
  final int pages;
  final String translatedName;

  Chapter({
    required this.id,
    required this.revelationOrder,
    required this.nameSimple,
    required this.nameComplex,
    required this.nameArabic,
    required this.versesCount,
    required this.pages,
    required this.translatedName,
  });

  factory Chapter.fromJson(Map<String, dynamic> json) {
    return Chapter(
      id: json['id'],
      revelationOrder: json['revelation_order'],
      nameSimple: json['name_simple'],
      nameComplex: json['name_complex'],
      nameArabic: json['name_arabic'],
      versesCount: json['verses_count'],
      pages: json['pages']?.length ?? 0,
      translatedName: json['translated_name']?['name'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'revelation_order': revelationOrder,
      'name_simple': nameSimple,
      'name_complex': nameComplex,
      'name_arabic': nameArabic,
      'verses_count': versesCount,
      'pages': pages,
      'translated_name': translatedName,
    };
  }
}
