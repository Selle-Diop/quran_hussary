class Mp3QuranMoshaf {
  final int id;
  final String name;
  final String server;
  final int surahTotal;
  final int moshafType;
  final String surahList;

  Mp3QuranMoshaf({
    required this.id,
    required this.name,
    required this.server,
    required this.surahTotal,
    required this.moshafType,
    required this.surahList,
  });

  factory Mp3QuranMoshaf.fromJson(Map<String, dynamic> json) {
    return Mp3QuranMoshaf(
      id: json['id'],
      name: json['name'] ?? '',
      server: json['server'] ?? '',
      surahTotal: json['surah_total'] ?? 0,
      moshafType: json['moshaf_type'] ?? 0,
      surahList: json['surah_list'] ?? '',
    );
  }
}

class Mp3QuranReciter {
  final int id;
  final String name;
  final String letter;
  final List<Mp3QuranMoshaf> moshaf;

  Mp3QuranReciter({
    required this.id,
    required this.name,
    required this.letter,
    required this.moshaf,
  });

  factory Mp3QuranReciter.fromJson(Map<String, dynamic> json) {
    final moshafJson = json['moshaf'] as List<dynamic>?;

    return Mp3QuranReciter(
      id: json['id'],
      name: json['name'] ?? '',
      letter: json['letter'] ?? '',
      moshaf: (moshafJson ?? const [])
          .map((e) => Mp3QuranMoshaf.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}
