import 'package:flutter/material.dart';
import '../data/surahs_data.dart';
import '../widgets/surah_list_item.dart';
import '../widgets/audio_player_widget.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final surahs = SurahsData.getSurahs();

    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Column(
          children: [
            Text(
              'القرآن الكريم',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            Text(
              'Mahmoud Khalil Al-Hussary',
              style: TextStyle(
                fontSize: 14,
                color: Colors.white70,
              ),
            ),
          ],
        ),
        centerTitle: true,
        backgroundColor: Colors.green,
        elevation: 0,
        toolbarHeight: 80,
      ),
      body: Column(
        children: [
          // Header with reciter info
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.green,
                  Colors.green.shade400,
                ],
              ),
            ),
            child: Column(
              children: [
                CircleAvatar(
                  radius: 40,
                  backgroundColor: Colors.white,
                  child: Icon(
                    Icons.person,
                    size: 50,
                    color: Colors.green.shade700,
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'الشيخ محمود خليل الحصري',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const Text(
                  'Sheikh Mahmoud Khalil Al-Hussary',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.white70,
                  ),
                ),
              ],
            ),
          ),
          
          // Surahs list
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.only(top: 16, bottom: 100),
              itemCount: surahs.length,
              itemBuilder: (context, index) {
                return SurahListItem(surah: surahs[index]);
              },
            ),
          ),
        ],
      ),
      bottomSheet: const AudioPlayerWidget(),
    );
  }
}
