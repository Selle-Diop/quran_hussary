class Surah {
  final int number;
  final String nameArabic;
  final String nameFrench;
  final String nameEnglish;
  final int ayahCount;
  final String audioUrl;

  Surah({
    required this.number,
    required this.nameArabic,
    required this.nameFrench,
    required this.nameEnglish,
    required this.ayahCount,
    required this.audioUrl,
  });

  factory Surah.fromJson(Map<String, dynamic> json) {
    return Surah(
      number: json['number'],
      nameArabic: json['nameArabic'],
      nameFrench: json['nameFrench'],
      nameEnglish: json['nameEnglish'],
      ayahCount: json['ayahCount'],
      audioUrl: json['audioUrl'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'number': number,
      'nameArabic': nameArabic,
      'nameFrench': nameFrench,
      'nameEnglish': nameEnglish,
      'ayahCount': ayahCount,
      'audioUrl': audioUrl,
    };
  }
}
