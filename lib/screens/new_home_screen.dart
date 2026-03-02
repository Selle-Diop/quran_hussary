import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:quran_hussary_app/widgets/chapter_list_item.dart';
import '../services/simple_audio_service.dart';
import '../services/reciters_service.dart';
import '../services/quran_api_service.dart';
import '../models/chapter.dart';
import '../widgets/simple_audio_player.dart';
import '../widgets/reciter_selector.dart';
import '../widgets/next_prayer_widget.dart';
import '../widgets/prayer_times_bottom_sheet.dart';
import '../theme/app_theme.dart';
import 'alquran_surahs_screen.dart';
import 'reciters_screen.dart';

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
  String _searchQuery = '';
  String? _lastAppliedServer;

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

      final recitersService = Provider.of<RecitersService>(
        context,
        listen: false,
      );
      final server = recitersService.selectedServer;
      if (server != null && server.isNotEmpty) {
        _lastAppliedServer = server;
        audioService.setReciterServer(
          server: server,
          reciterName: recitersService.selectedReciter?.name,
        );
      }
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final recitersService = context.watch<RecitersService>();
    final audioService = context.read<SimpleAudioService>();

    final selectedServer = recitersService.selectedServer;
    if (selectedServer != null && selectedServer.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        if (_lastAppliedServer == selectedServer) return;
        _lastAppliedServer = selectedServer;
        audioService.setReciterServer(
          server: selectedServer,
          reciterName: recitersService.selectedReciter?.name,
        );
      });
    }

    return Scaffold(
      resizeToAvoidBottomInset: true,
      drawer: Drawer(
        child: SafeArea(
          child: Column(
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                color: AppTheme.darkGreen,
                child: const Text(
                  'Menu',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              ListTile(
                leading: const Icon(Icons.person),
                title: const Text('Recitateurs'),
                onTap: () {
                  Navigator.of(context).pop();
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const RecitersScreen()),
                  );
                },
              ),
              ListTile(
                leading: const Icon(Icons.menu_book),
                title: const Text('Coran'),
                onTap: () {
                  Navigator.of(context).pop();
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const AlQuranSurahsScreen(),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
      body: Container(
        decoration: const BoxDecoration(gradient: AppTheme.primaryGradient),
        child: SafeArea(
          child: Column(
            children: [
              // Header avec titre et boutons
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Builder(
                        builder: (context) {
                          return IconButton(
                            onPressed: () => Scaffold.of(context).openDrawer(),
                            icon: const Icon(
                              Icons.menu,
                              color: AppTheme.textLight,
                            ),
                          );
                        },
                      ),
                    ),
                    Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Quran SN',
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.headlineSmall
                                ?.copyWith(
                                  color: AppTheme.textLight,
                                  fontWeight: FontWeight.bold,
                                ),
                          ),
                          Text(
                            'Le noble coran',
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(
                                  color: AppTheme.textLight.withOpacity(0.9),
                                ),
                          ),
                        ],
                      ),
                    ),
                    Align(
                      alignment: Alignment.centerRight,
                      child: GestureDetector(
                        onTap: () {
                          showModalBottomSheet(
                            context: context,
                            isScrollControlled: true,
                            backgroundColor: Colors.transparent,
                            builder: (context) {
                              return SafeArea(
                                child: Container(
                                  decoration: const BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.vertical(
                                      top: Radius.circular(24),
                                    ),
                                  ),
                                  child: const ReciterSelector(),
                                ),
                              );
                            },
                          );
                        },
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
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
                                image: recitersService.selectedReciterId == 118
                                    ? const DecorationImage(
                                        image: AssetImage(
                                          'assets/images/hussary.jpg',
                                        ),
                                        fit: BoxFit.cover,
                                      )
                                    : null,
                                color: recitersService.selectedReciterId == 118
                                    ? null
                                    : Colors.white.withOpacity(0.2),
                              ),
                              child: recitersService.selectedReciterId == 118
                                  ? null
                                  : const Icon(
                                      Icons.person,
                                      color: AppTheme.textLight,
                                    ),
                            ),
                            const SizedBox(height: 5),
                            SizedBox(
                              width: 90,
                              child: Text(
                                recitersService.selectedReciter?.name ??
                                    'Récitation du Coran',
                                textAlign: TextAlign.center,
                                softWrap: true,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context).textTheme.bodyMedium
                                    ?.copyWith(
                                      color: AppTheme.textLight.withOpacity(
                                        0.9,
                                      ),
                                    ),
                              ),
                            ),
                          ],
                        ),
                      ),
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
                  // margin: const EdgeInsets.only(top: 16),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(24),
                      topRight: Radius.circular(24),
                    ),
                  ),
                  child: _buildContent(
                    recitersService: recitersService,
                    audioService: audioService,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      bottomSheet: Consumer<SimpleAudioService>(
        builder: (context, audioService, child) {
          if (audioService.currentChapter == null) {
            return const SizedBox.shrink();
          }

          final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
          return AnimatedPadding(
            duration: const Duration(milliseconds: 150),
            curve: Curves.easeOut,
            padding: EdgeInsets.only(bottom: bottomInset),
            child: SafeArea(
              top: false,
              child: Container(
                decoration: AppTheme.primaryDecoration,
                child: const SimpleAudioPlayer(),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildContent({
    required RecitersService recitersService,
    required SimpleAudioService audioService,
  }) {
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
                const SizedBox(width: 14),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Les Sourates',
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
                // const Spacer(),
                const SizedBox(width: 16),
                // Indicateur du récitateur sélectionné
                Flexible(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 220),
                    child: Container(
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
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          if (recitersService.selectedReciter != null &&
                              recitersService.availableRiwayat.isNotEmpty)
                            DropdownButtonHideUnderline(
                              child: DropdownButton<int>(
                                value:
                                    (recitersService.selectedRiwayaId != null &&
                                        recitersService.availableRiwayat.any(
                                          (r) =>
                                              r.id ==
                                              recitersService.selectedRiwayaId,
                                        ))
                                    ? recitersService.selectedRiwayaId
                                    : recitersService.availableRiwayat.first.id,
                                isDense: true,
                                isExpanded: true,
                                iconEnabledColor: AppTheme.darkGreen,
                                dropdownColor: Colors.white,
                                items: recitersService.availableRiwayat
                                    .map(
                                      (r) => DropdownMenuItem<int>(
                                        value: r.id,
                                        child: Text(
                                          r.name.isNotEmpty
                                              ? r.name
                                              : 'Riwaya ${r.id}',
                                          overflow: TextOverflow.ellipsis,
                                          maxLines: 1,
                                          style: const TextStyle(
                                            color: AppTheme.darkGreen,
                                            fontSize: 12,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ),
                                    )
                                    .toList(),
                                onChanged: (value) {
                                  if (value == null) return;
                                  recitersService.selectRiwaya(value);
                                },
                              ),
                            ),
                        ],
                      ),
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
