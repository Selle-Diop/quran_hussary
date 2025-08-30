// Ce widget a été remplacé par ChapterListItem
// Il sera supprimé dans la prochaine version
// Veuillez utiliser ChapterListItem à la place

import 'package:flutter/material.dart';
import '../models/surah.dart';

class SurahListItem extends StatelessWidget {
  final Surah surah;

  const SurahListItem({
    super.key,
    required this.surah,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: ListTile(
        title: Text(surah.nameArabic),
        subtitle: const Text('Ce widget a été remplacé par ChapterListItem'),
        trailing: const Icon(Icons.info, color: Colors.grey),
      ),
    );
  }
}
