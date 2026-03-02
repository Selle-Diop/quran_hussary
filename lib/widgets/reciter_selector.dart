import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/reciters_service.dart';
import '../theme/app_theme.dart';

class ReciterSelector extends StatefulWidget {
  const ReciterSelector({super.key});

  @override
  State<ReciterSelector> createState() => _ReciterSelectorState();
}

class _ReciterSelectorState extends State<ReciterSelector> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final recitersService = context.watch<RecitersService>();

    return Container(
      margin: const EdgeInsets.all(16),
      decoration: AppTheme.cardDecoration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              gradient: AppTheme.primaryGradient,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(16),
                topRight: Radius.circular(16),
              ),
            ),
            child: Row(
              children: [
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(
                    Icons.arrow_back,
                    color: AppTheme.textLight,
                    size: 22,
                  ),
                ),

                const SizedBox(width: 12),
                Text(
                  'Choisir la récitation',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: AppTheme.textLight,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Builder(
                builder: (context) {
                  if (recitersService.isLoading) {
                    return const Center(
                      child: Padding(
                        padding: EdgeInsets.all(16),
                        child: CircularProgressIndicator(),
                      ),
                    );
                  }

                  if (recitersService.error != null) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          recitersService.error!,
                          style: const TextStyle(color: Colors.red),
                        ),
                        const SizedBox(height: 12),
                        ElevatedButton(
                          onPressed: () => recitersService.reload(),
                          child: const Text('Recharger'),
                        ),
                      ],
                    );
                  }

                  final allReciters = recitersService.reciters;
                  final query = _query.trim().toLowerCase();
                  final reciters = query.isEmpty
                      ? allReciters
                      : allReciters
                            .where((r) => r.name.toLowerCase().contains(query))
                            .toList();
                  final selectedId = recitersService.selectedReciterId;
                  final selectedReciter = recitersService.selectedReciter;
                  final availableRiwayat = recitersService.availableRiwayat;
                  final selectedRiwayaId = recitersService.selectedRiwayaId;

                  return Column(
                    children: [
                      TextField(
                        controller: _searchController,
                        onChanged: (value) {
                          setState(() {
                            _query = value;
                          });
                        },
                        decoration: InputDecoration(
                          hintText: 'Rechercher un récitateur...',
                          prefixIcon: const Icon(Icons.search),
                          filled: true,
                          fillColor: Colors.grey.shade50,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Expanded(
                        child: ListView(
                          children: [
                            ...reciters.map((reciter) {
                              final isSelected = selectedId == reciter.id;

                              return Container(
                                margin: const EdgeInsets.only(bottom: 12),
                                decoration: BoxDecoration(
                                  gradient: isSelected
                                      ? AppTheme.goldGradient
                                      : null,
                                  color: isSelected
                                      ? null
                                      : Colors.grey.shade50,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: isSelected
                                        ? AppTheme.primaryGold
                                        : Colors.grey.shade300,
                                    width: isSelected ? 2 : 1,
                                  ),
                                ),
                                child: ListTile(
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 8,
                                  ),
                                  leading: Container(
                                    width: 48,
                                    height: 48,
                                    decoration: BoxDecoration(
                                      gradient: isSelected
                                          ? const LinearGradient(
                                              colors: [
                                                Colors.white,
                                                Colors.white70,
                                              ],
                                            )
                                          : AppTheme.primaryGradient,
                                      shape: BoxShape.circle,
                                    ),
                                    child: Icon(
                                      Icons.person,
                                      color: isSelected
                                          ? AppTheme.darkGreen
                                          : AppTheme.textLight,
                                      size: 24,
                                    ),
                                  ),
                                  title: Text(
                                    reciter.name,
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: isSelected
                                          ? Colors.white
                                          : AppTheme.textPrimary,
                                      fontSize: 16,
                                    ),
                                  ),
                                  subtitle: Text(
                                    reciter.moshaf.isNotEmpty
                                        ? reciter.moshaf.first.name
                                        : '',
                                    style: TextStyle(
                                      color: isSelected
                                          ? Colors.white.withOpacity(0.9)
                                          : AppTheme.textSecondary,
                                      fontSize: 13,
                                    ),
                                  ),
                                  trailing: isSelected
                                      ? const Icon(
                                          Icons.check_circle,
                                          color: Colors.white,
                                          size: 24,
                                        )
                                      : Icon(
                                          Icons.radio_button_unchecked,
                                          color: Colors.grey.shade400,
                                          size: 24,
                                        ),
                                  onTap: () =>
                                      recitersService.selectReciter(reciter.id),
                                ),
                              );
                            }).toList(),
                            if (selectedReciter != null &&
                                availableRiwayat.isNotEmpty)
                              const SizedBox(height: 16),
                            if (selectedReciter != null &&
                                availableRiwayat.isNotEmpty)
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.grey.shade50,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: Colors.grey.shade300,
                                  ),
                                ),
                                child: DropdownButtonHideUnderline(
                                  child: DropdownButton<int>(
                                    value:
                                        (selectedRiwayaId != null &&
                                            availableRiwayat.any(
                                              (r) => r.id == selectedRiwayaId,
                                            ))
                                        ? selectedRiwayaId
                                        : availableRiwayat.first.id,
                                    isDense: true,
                                    isExpanded: true,
                                    items: availableRiwayat
                                        .map(
                                          (r) => DropdownMenuItem<int>(
                                            value: r.id,
                                            child: Text(
                                              r.name,
                                              overflow: TextOverflow.ellipsis,
                                              maxLines: 1,
                                              style: const TextStyle(
                                                fontSize: 13,
                                                fontWeight: FontWeight.w600,
                                                color: AppTheme.textPrimary,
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
                              ),
                          ],
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
