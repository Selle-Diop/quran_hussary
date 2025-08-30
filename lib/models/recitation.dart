class Recitation {
  final int id;
  final String reciterName;
  final String style;
  final String translatedName;

  Recitation({
    required this.id,
    required this.reciterName,
    required this.style,
    required this.translatedName,
  });

  factory Recitation.fromJson(Map<String, dynamic> json) {
    return Recitation(
      id: json['id'],
      reciterName: json['reciter_name'],
      style: json['style'],
      translatedName: json['translated_name']?['name'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'reciter_name': reciterName,
      'style': style,
      'translated_name': translatedName,
    };
  }
}
