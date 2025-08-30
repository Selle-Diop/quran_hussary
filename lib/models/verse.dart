class Verse {
  final int id;
  final int verseNumber;
  final int chapterId;
  final String verseKey;
  final String textUthmani;
  final String textImlaei;
  final List<Translation> translations;
  final List<Word> words;
  final AudioFile? audio;

  Verse({
    required this.id,
    required this.verseNumber,
    required this.chapterId,
    required this.verseKey,
    required this.textUthmani,
    required this.textImlaei,
    required this.translations,
    required this.words,
    this.audio,
  });

  factory Verse.fromJson(Map<String, dynamic> json) {
    return Verse(
      id: json['id'],
      verseNumber: json['verse_number'],
      chapterId: json['chapter_id'],
      verseKey: json['verse_key'],
      textUthmani: json['text_uthmani'] ?? '',
      textImlaei: json['text_imlaei'] ?? '',
      translations: (json['translations'] as List?)
          ?.map((t) => Translation.fromJson(t))
          .toList() ?? [],
      words: (json['words'] as List?)
          ?.map((w) => Word.fromJson(w))
          .toList() ?? [],
      audio: json['audio'] != null ? AudioFile.fromJson(json['audio']) : null,
    );
  }
}

class Translation {
  final int id;
  final String text;
  final String languageName;

  Translation({
    required this.id,
    required this.text,
    required this.languageName,
  });

  factory Translation.fromJson(Map<String, dynamic> json) {
    return Translation(
      id: json['id'],
      text: json['text'],
      languageName: json['language_name'] ?? '',
    );
  }
}

class Word {
  final int id;
  final int position;
  final String textUthmani;
  final String textImlaei;
  final String transliteration;
  final Translation? translation;
  final AudioFile? audio;

  Word({
    required this.id,
    required this.position,
    required this.textUthmani,
    required this.textImlaei,
    required this.transliteration,
    this.translation,
    this.audio,
  });

  factory Word.fromJson(Map<String, dynamic> json) {
    return Word(
      id: json['id'],
      position: json['position'],
      textUthmani: json['text_uthmani'] ?? '',
      textImlaei: json['text_imlaei'] ?? '',
      transliteration: json['transliteration']?['text'] ?? '',
      translation: json['translation'] != null 
          ? Translation.fromJson(json['translation'])
          : null,
      audio: json['audio'] != null ? AudioFile.fromJson(json['audio']) : null,
    );
  }
}

class AudioFile {
  final String url;
  final String format;
  final List<int>? segments;

  AudioFile({
    required this.url,
    required this.format,
    this.segments,
  });

  factory AudioFile.fromJson(Map<String, dynamic> json) {
    return AudioFile(
      url: json['url'],
      format: json['format'] ?? 'mp3',
      segments: json['segments']?.cast<int>(),
    );
  }
}
