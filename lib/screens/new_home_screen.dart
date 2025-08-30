import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/simple_audio_service.dart';
import '../widgets/simple_audio_player.dart';
import '../widgets/chapter_list_item.dart';
import '../widgets/reciter_selector.dart';
import '../models/chapter.dart';
import '../services/quran_api_service.dart';
import '../test_audio.dart';
import '../theme/app_theme.dart';
import '../config/app_constants.dart';

class NewHomeScreen extends StatefulWidget {
  const NewHomeScreen({super.key});

  @override
  State<NewHomeScreen> createState() => _NewHomeScreenState();
}

class _NewHomeScreenState extends State<NewHomeScreen> {
  final QuranApiService _apiService = QuranApiService();
  List<Chapter> _chapters = [];
  bool _isLoading = true;
  String? _error;
  String _selectedReciterId = 'hussary_64';
  bool _showReciterSelector = false;

  @override
  void initState() {
    super.initState();
    _loadChapters();
  }

  Future<void> _loadChapters() async {
    try {
      setState(() {
        _isLoading = true;
        _error = null;
      });

      await _apiService.authenticate();
      final chapters = await _apiService.getChapters();
      setState(() {
        _chapters = chapters;
        _isLoading = false;
      });
      
      // Passer la liste des chapitres au service audio
      final audioService = Provider.of<SimpleAudioService>(context, listen: false);
      audioService.setChaptersList(chapters);
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  void _updateAudioServiceReciter(String reciterId) {
    final reciterInfo = AppConstants.hussaryReciters[reciterId];
    if (reciterInfo != null) {
      print('🎙️ Récitateur changé: ${reciterInfo.name}');
      // Ici on pourrait mettre à jour l'URL de base dans le service
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppTheme.primaryGradient,
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Header avec titre et boutons
              Container(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'القرآن الكريم',
                              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                color: AppTheme.textLight,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              'بصوت الشيخ الحصري',
                              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                color: AppTheme.textLight.withOpacity(0.9),
                              ),
                            ),
                          ],
                        ),
                        Row(
                          children: [
                            // Bouton sélecteur de récitateur
                            Container(
                              decoration: AppTheme.goldDecoration,
                              child: IconButton(
                                icon: const Icon(Icons.record_voice_over, color: Colors.white),
                                onPressed: () {
                                  setState(() {
                                    _showReciterSelector = !_showReciterSelector;
                                  });
                                },
                              ),
                            ),
                            const SizedBox(width: 12),
                            // Bouton test audio
                            // Container(
                            //   decoration: BoxDecoration(
                            //     color: Colors.white.withOpacity(0.2),
                            //     borderRadius: BorderRadius.circular(12),
                            //   ),
                            //   child: IconButton(
                            //     icon: const Icon(Icons.bug_report, color: AppTheme.textLight),
                            //     onPressed: () {
                            //       Navigator.push(
                            //         context,
                            //         MaterialPageRoute(builder: (context) => TestAudioScreen()),
                            //       );
                            //     },
                            //   ),
                            // ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              
              // Sélecteur de récitateur (conditionnel)
              if (_showReciterSelector)
                ReciterSelector(
                  selectedReciterId: _selectedReciterId,
                  onReciterChanged: (reciterId) {
                    setState(() {
                      _selectedReciterId = reciterId;
                      _showReciterSelector = false;
                    });
                    _updateAudioServiceReciter(reciterId);
                  },
                ),
              
              // Liste des sourates
              Expanded(
                child: Container(
                  margin: const EdgeInsets.only(top: 16),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(24),
                      topRight: Radius.circular(24),
                    ),
                  ),
                  child: _buildContent(),
                ),
              ),
            ],
          ),
        ),
      ),
      bottomSheet: Consumer<SimpleAudioService>(
        builder: (context, audioService, child) {
          if (audioService.currentChapter == null) return const SizedBox.shrink();
          
          return Container(
            decoration: AppTheme.primaryDecoration,
            child: const SimpleAudioPlayer(),
          );
        },
      ),
    );
  }

  Widget _buildContent() {
    if (_isLoading) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(color: AppTheme.primaryGold),
            SizedBox(height: 16),
            Text(
              'تحميل السور...',
              style: TextStyle(
                fontSize: 18,
                color: AppTheme.textSecondary,
              ),
            ),
          ],
        ),
      );
    }

    if (_error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.red.shade50,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.red.shade200),
              ),
              child: Column(
                children: [
                  Icon(
                    Icons.error_outline,
                    size: 64,
                    color: Colors.red.shade400,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'خطأ في التحميل',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.red.shade700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _error!,
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.grey.shade600),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _loadChapters,
              icon: const Icon(Icons.refresh),
              label: const Text('إعادة المحاولة'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryGold,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              ),
            ),
          ],
        ),
      );
    }

    return CustomScrollView(
      slivers: [
        // Header de la liste
        SliverToBoxAdapter(
          child: Container(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: AppTheme.goldDecoration,
                  child: const Icon(
                    Icons.menu_book,
                    color: Colors.white,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 16),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'سور القرآن الكريم',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    Text(
                      '${_chapters.length} سورة',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
                const Spacer(),
                // Indicateur du récitateur sélectionné
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryGold.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppTheme.primaryGold.withOpacity(0.3)),
                  ),
                  child: Text(
                    AppConstants.hussaryReciters[_selectedReciterId]?.name.split(' ').last ?? 'الحصري',
                    style: const TextStyle(
                      color: AppTheme.darkGreen,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        
        // Liste des sourates
        SliverList(
          delegate: SliverChildBuilderDelegate(
            (context, index) {
              if (index == _chapters.length) {
                return const SizedBox(height: 120); // Espace pour le lecteur audio
              }
              return Container(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                decoration: AppTheme.cardDecoration,
                child: ChapterListItem(chapter: _chapters[index]),
              );
            },
            childCount: _chapters.length + 1,
          ),
        ),
      ],
    );
  }

  @override
  void dispose() {
    _apiService.dispose();
    super.dispose();
  }
}
