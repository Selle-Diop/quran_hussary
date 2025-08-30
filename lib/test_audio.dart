import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';

class TestAudioScreen extends StatefulWidget {
  @override
  _TestAudioScreenState createState() => _TestAudioScreenState();
}

class _TestAudioScreenState extends State<TestAudioScreen> {
  final AudioPlayer _player = AudioPlayer();
  bool _isPlaying = false;
  String _status = 'Prêt à tester';

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  Future<void> _testAudio() async {
    setState(() {
      _status = 'Test en cours...';
    });

    try {
      // Test avec une URL audio connue
      const testUrl = 'https://download.quranicaudio.com/quran/mahmood_khaleel_al-husaree/001.mp3';
      print('🧪 Test URL: $testUrl');
      
      // Diagnostics détaillés
      print('🔊 Volume système avant: ${_player.volume}');
      print('🎵 État player avant: ${_player.playerState}');
      
      await _player.setAudioSource(AudioSource.uri(Uri.parse(testUrl)));
      await _player.setVolume(1.0);
      
      print('🔊 Volume après setVolume: ${_player.volume}');
      print('🎵 Durée détectée: ${_player.duration}');
      
      await _player.play();
      
      // Attendre un peu et vérifier l'état
      await Future.delayed(Duration(seconds: 2));
      
      print('🎵 État après play: ${_player.playerState}');
      print('🎵 Position: ${_player.position}');
      print('🔊 Volume final: ${_player.volume}');
      
      setState(() {
        _isPlaying = true;
        _status = 'Lecture - Vol:${_player.volume} Pos:${_player.position.inSeconds}s';
      });
      
      print('✅ Audio démarré avec succès');
    } catch (e) {
      setState(() {
        _status = 'Erreur: $e';
      });
      print('❌ Erreur test audio: $e');
    }
  }

  Future<void> _stopAudio() async {
    await _player.stop();
    setState(() {
      _isPlaying = false;
      _status = 'Arrêté';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Test Audio'),
        backgroundColor: Colors.green,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              _status,
              style: TextStyle(fontSize: 18),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 30),
            ElevatedButton(
              onPressed: _isPlaying ? null : _testAudio,
              child: Text('Tester Audio'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                foregroundColor: Colors.white,
                padding: EdgeInsets.symmetric(horizontal: 30, vertical: 15),
              ),
            ),
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: _isPlaying ? _stopAudio : null,
              child: Text('Arrêter'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
                padding: EdgeInsets.symmetric(horizontal: 30, vertical: 15),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
