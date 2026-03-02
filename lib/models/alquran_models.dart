class AlQuranLanguage {
  final String code;
  final String name;
  final String nativeName;
  final String direction;

  const AlQuranLanguage({
    required this.code,
    required this.name,
    required this.nativeName,
    required this.direction,
  });

  factory AlQuranLanguage.fromJson(Map<String, dynamic> json) {
    return AlQuranLanguage(
      code: (json['code'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      nativeName: (json['nativeName'] ?? '').toString(),
      direction: (json['direction'] ?? '').toString(),
    );
  }
}

class AlQuranAudioOption {
  final String id;
  final String reciter;
  final String url;
  final String originalUrl;
  final String type;

  const AlQuranAudioOption({
    required this.id,
    required this.reciter,
    required this.url,
    required this.originalUrl,
    required this.type,
  });

  factory AlQuranAudioOption.fromJson(String id, Map<String, dynamic> json) {
    return AlQuranAudioOption(
      id: id,
      reciter: (json['reciter'] ?? '').toString(),
      url: (json['url'] ?? '').toString(),
      originalUrl: (json['originalUrl'] ?? '').toString(),
      type: (json['type'] ?? '').toString(),
    );
  }
}

class AlQuranSurahSummary {
  final int id;
  final String name;
  final String transliteration;
  final String translation;
  final String type;
  final int totalVerses;

  const AlQuranSurahSummary({
    required this.id,
    required this.name,
    required this.transliteration,
    required this.translation,
    required this.type,
    required this.totalVerses,
  });

  factory AlQuranSurahSummary.fromJson(Map<String, dynamic> json) {
    return AlQuranSurahSummary(
      id: (json['id'] ?? 0) is int
          ? json['id'] as int
          : int.tryParse('${json['id']}') ?? 0,
      name: (json['name'] ?? '').toString(),
      transliteration: (json['transliteration'] ?? '').toString(),
      translation: (json['translation'] ?? '').toString(),
      type: (json['type'] ?? '').toString(),
      totalVerses: (json['total_verses'] ?? 0) is int
          ? json['total_verses'] as int
          : int.tryParse('${json['total_verses']}') ?? 0,
    );
  }
}

class AlQuranVerse {
  final int id;
  final String text;
  final String translation;

  const AlQuranVerse({
    required this.id,
    required this.text,
    required this.translation,
  });

  factory AlQuranVerse.fromJson(Map<String, dynamic> json) {
    return AlQuranVerse(
      id: (json['id'] ?? 0) is int
          ? json['id'] as int
          : int.tryParse('${json['id']}') ?? 0,
      text: (json['text'] ?? '').toString(),
      translation: (json['translation'] ?? '').toString(),
    );
  }
}

class AlQuranSurahDetail {
  final String language;
  final List<AlQuranAudioOption> audio;
  final int id;
  final String name;
  final String transliteration;
  final String translation;
  final String type;
  final int totalVerses;
  final List<AlQuranVerse> verses;

  const AlQuranSurahDetail({
    required this.language,
    required this.audio,
    required this.id,
    required this.name,
    required this.transliteration,
    required this.translation,
    required this.type,
    required this.totalVerses,
    required this.verses,
  });

  factory AlQuranSurahDetail.fromJson(Map<String, dynamic> json) {
    final versesJson = json['verses'] as List<dynamic>?;
    final audioJson = json['audio'];
    final audioOptions = <AlQuranAudioOption>[];
    if (audioJson is Map<String, dynamic>) {
      for (final entry in audioJson.entries) {
        final value = entry.value;
        if (value is Map<String, dynamic>) {
          audioOptions.add(AlQuranAudioOption.fromJson(entry.key, value));
        }
      }
    }
    return AlQuranSurahDetail(
      language: (json['language'] ?? '').toString(),
      audio: audioOptions,
      id: (json['id'] ?? 0) is int
          ? json['id'] as int
          : int.tryParse('${json['id']}') ?? 0,
      name: (json['name'] ?? '').toString(),
      transliteration: (json['transliteration'] ?? '').toString(),
      translation: (json['translation'] ?? '').toString(),
      type: (json['type'] ?? '').toString(),
      totalVerses: (json['total_verses'] ?? 0) is int
          ? json['total_verses'] as int
          : int.tryParse('${json['total_verses']}') ?? 0,
      verses: (versesJson ?? const [])
          .map((e) => AlQuranVerse.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

class AlQuranQuranResponse {
  final String language;
  final List<AlQuranLanguage> availableLanguages;
  final List<AlQuranSurahSummary> surahs;

  const AlQuranQuranResponse({
    required this.language,
    required this.availableLanguages,
    required this.surahs,
  });

  factory AlQuranQuranResponse.fromJson(Map<String, dynamic> json) {
    final langsJson = json['available_languages'] as List<dynamic>?;
    final surahsJson = json['surahs'] as List<dynamic>?;

    return AlQuranQuranResponse(
      language: (json['language'] ?? '').toString(),
      availableLanguages: (langsJson ?? const [])
          .map((e) => AlQuranLanguage.fromJson(e as Map<String, dynamic>))
          .toList(),
      surahs: (surahsJson ?? const [])
          .map((e) => AlQuranSurahSummary.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}
