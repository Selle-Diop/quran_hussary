import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:quran_hussary_app/widgets/chapter_list_item.dart';
import '../services/simple_audio_service.dart';
import '../services/quran_api_service.dart';
import '../models/chapter.dart';
import '../widgets/simple_audio_player.dart';
import '../widgets/next_prayer_widget.dart';
import '../widgets/prayer_times_bottom_sheet.dart';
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
  String _selectedReciterId = 'hussary_mujawwad';
  bool _showReciterSelector = false;
  String _searchQuery = '';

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
      final audioService = Provider.of<SimpleAudioService>(
        context,
        listen: false,
      );
      audioService.setChaptersList(chapters);
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppTheme.primaryGradient),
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
                              style: Theme.of(context).textTheme.headlineMedium
                                  ?.copyWith(
                                    color: AppTheme.textLight,
                                    fontWeight: FontWeight.bold,
                                  ),
                            ),
                            Text(
                              'Mahmoud Khalil Al-Hussary',
                              style: Theme.of(context).textTheme.bodyLarge
                                  ?.copyWith(
                                    color: AppTheme.textLight.withOpacity(0.9),
                                  ),
                            ),
                          ],
                        ),
                        Row(
                          children: [
                            Container(
                              width: 60,
                              height: 60,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: AppTheme.primaryGold,
                                  width: 2,
                                ),
                                image: DecorationImage(
                                  image: AssetImage(
                                    'assets/images/hussary.jpg',
                                  ),
                                  fit: BoxFit.cover,
                                ),
                              ),
                            ),
                            // Bouton sélecteur de récitateur
                            // Container(
                            //   decoration: AppTheme.goldDecoration,
                            //   child: IconButton(
                            //     icon: const Icon(Icons.record_voice_over, color: Colors.white),
                            //     onPressed: () {
                            //       setState(() {
                            //         _showReciterSelector = !_showReciterSelector;
                            //       });
                            //     },
                            //   ),
                            // ),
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

              // Photo d'Al-Hussary
              // Container(
              //   margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              //   padding: const EdgeInsets.all(16),
              //   decoration: BoxDecoration(
              //     color: Colors.white.withOpacity(0.1),
              //     borderRadius: BorderRadius.circular(12),
              //     border: Border.all(
              //       color: AppTheme.primaryGold.withOpacity(0.3),
              //     ),
              //   ),
              //   child: Row(
              //     children: [
              //       // Photo d'Al-Hussary
              //       Container(
              //         width: 60,
              //         height: 60,
              //         decoration: BoxDecoration(
              //           shape: BoxShape.circle,
              //           border: Border.all(
              //             color: AppTheme.primaryGold,
              //             width: 2,
              //           ),
              //           image: const DecorationImage(
              //             image: NetworkImage(
              //               'https://i.imgur.com/8X9Kj5L.jpg',
              //             ),
              //             fit: BoxFit.cover,
              //           ),
              //         ),
              //       ),
              //       const SizedBox(width: 16),
              //       // Informations sur le récitateur
              //       Expanded(
              //         child: Column(
              //           crossAxisAlignment: CrossAxisAlignment.start,
              //           children: [
              //             Text(
              //               'الشيخ محمود خليل الحصري',
              //               style: Theme.of(context).textTheme.titleMedium
              //                   ?.copyWith(
              //                     color: AppTheme.textLight,
              //                     fontWeight: FontWeight.bold,
              //                   ),
              //             ),
              //             const SizedBox(height: 4),
              //             Text(
              //               'Sheikh Mahmoud Khalil Al-Hussary',
              //               style: Theme.of(context).textTheme.bodyMedium
              //                   ?.copyWith(
              //                     color: AppTheme.textLight.withOpacity(0.8),
              //                   ),
              //             ),
              //             const SizedBox(height: 4),
              //             Text(
              //               'Récitation classique • 64 kbps',
              //               style: Theme.of(context).textTheme.bodySmall
              //                   ?.copyWith(
              //                     color: AppTheme.primaryGold,
              //                     fontWeight: FontWeight.w500,
              //                   ),
              //             ),
              //           ],
              //         ),
              //       ),
              //     ],
              //   ),
              // ),

              // Prochaine prière seulement
              GestureDetector(
                onTap: () => PrayerTimesBottomSheet.show(context),
                child: const NextPrayerWidget(),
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
          if (audioService.currentChapter == null)
            return const SizedBox.shrink();

          return Container(
            decoration: AppTheme.primaryDecoration,
            child: const SimpleAudioPlayer(),
          );
        },
      ),
    );
  }

  Widget _buildContent() {
    // Filtrer les sourates selon la recherche (français et anglais)
    final List<Chapter> visibleChapters = _chapters.where((chapter) {
      if (_searchQuery.isEmpty) return true;
      final query = _searchQuery.toLowerCase();
      final fr = chapter.translatedName.toLowerCase();
      final en = chapter.nameSimple.toLowerCase();
      return fr.contains(query) || en.contains(query);
    }).toList();

    if (_isLoading) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(color: AppTheme.primaryGold),
            SizedBox(height: 16),
            Text(
              'Chargement des sourates...',
              style: TextStyle(fontSize: 18, color: AppTheme.textSecondary),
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
                    'Erreur de chargement',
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
              label: const Text('Réessayer'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryGold,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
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
                      'Sourates du Coran',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    Text(
                      '${_chapters.length} sourates',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
                const Spacer(),
                // Indicateur du récitateur sélectionné
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryGold.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: AppTheme.primaryGold.withOpacity(0.3),
                    ),
                  ),
                  child: Text(
                    // AppConstants.hussaryReciters[_selectedReciterId]?.name ??
                    'Mujawwad',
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

        // Barre de recherche
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: TextField(
              onChanged: (value) {
                setState(() {
                  _searchQuery = value;
                });
              },
              decoration: InputDecoration(
                hintText: 'Rechercher une sourate...',
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: Colors.grey[100],
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
        ),

        // Liste des sourates
        SliverList(
          delegate: SliverChildBuilderDelegate((context, index) {
            if (index == visibleChapters.length) {
              return const SizedBox(
                height: 120,
              ); // Espace pour le lecteur audio
            }
            return Container(
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              decoration: AppTheme.cardDecoration,
              child: ChapterListItem(chapter: visibleChapters[index]),
            );
          }, childCount: visibleChapters.length + 1),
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
