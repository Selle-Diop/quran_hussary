import 'package:flutter/material.dart';
import '../models/alquran_models.dart';
import '../services/alquran_api_service.dart';
import '../theme/app_theme.dart';
import 'alquran_surah_detail_screen.dart';

class AlQuranSurahsScreen extends StatefulWidget {
  const AlQuranSurahsScreen({super.key});

  @override
  State<AlQuranSurahsScreen> createState() => _AlQuranSurahsScreenState();
}

class _AlQuranSurahsScreenState extends State<AlQuranSurahsScreen> {
  final AlQuranApiService _api = AlQuranApiService();

  String _language = 'fr';
  Future<AlQuranQuranResponse>? _future;

  @override
  void initState() {
    super.initState();
    _future = _api.getQuran(language: _language);
  }

  void _setLanguage(String lang) {
    if (_language == lang) return;
    setState(() {
      _language = lang;
      _future = _api.getQuran(language: _language);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Coran'),
        backgroundColor: AppTheme.darkGreen,
        foregroundColor: Colors.white,
      ),
      body: FutureBuilder<AlQuranQuranResponse>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: AppTheme.primaryGold),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  'Erreur: ${snapshot.error}',
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          final data = snapshot.data;
          if (data == null) {
            return const Center(child: Text('Aucune donnée'));
          }

          final languages = data.availableLanguages;

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    const Text(
                      'Langue:',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        value: _language,
                        isExpanded: true,
                        items: languages
                            .map(
                              (l) => DropdownMenuItem<String>(
                                value: l.code,
                                child: Text('${l.nativeName} (${l.code})'),
                              ),
                            )
                            .toList(),
                        onChanged: (v) {
                          if (v == null) return;
                          _setLanguage(v);
                        },
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),
              Expanded(
                child: ListView.separated(
                  itemCount: data.surahs.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final s = data.surahs[index];
                    return ListTile(
                      leading: CircleAvatar(
                        backgroundColor: AppTheme.primaryGold,
                        foregroundColor: Colors.white,
                        child: Text('${s.id}'),
                      ),
                      title: Text(s.name),
                      subtitle: Text('${s.transliteration} • ${s.translation}'),
                      trailing: Text('${s.totalVerses}'),
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => AlQuranSurahDetailScreen(
                              surahId: s.id,
                              language: _language,
                              title: s.transliteration,
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
