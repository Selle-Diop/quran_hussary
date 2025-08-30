// Ce widget a été remplacé par EnhancedAudioPlayer
// Il sera supprimé dans la prochaine version
// Veuillez utiliser EnhancedAudioPlayer à la place

import 'package:flutter/material.dart';

class AudioPlayerWidget extends StatelessWidget {
  const AudioPlayerWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      child: const Center(
        child: Text(
          'Ce widget a été remplacé par EnhancedAudioPlayer',
          style: TextStyle(color: Colors.grey),
        ),
      ),
    );
  }
}
