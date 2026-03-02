class Mp3QuranRiwaya {
  final int id;
  final String name;

  Mp3QuranRiwaya({
    required this.id,
    required this.name,
  });

  factory Mp3QuranRiwaya.fromJson(Map<String, dynamic> json) {
    return Mp3QuranRiwaya(
      id: json['id'],
      name: json['name'] ?? '',
    );
  }
}
