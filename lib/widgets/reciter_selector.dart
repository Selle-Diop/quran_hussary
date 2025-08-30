import 'package:flutter/material.dart';
import '../config/app_constants.dart';
import '../theme/app_theme.dart';

class ReciterSelector extends StatelessWidget {
  final String selectedReciterId;
  final Function(String) onReciterChanged;

  const ReciterSelector({
    Key? key,
    required this.selectedReciterId,
    required this.onReciterChanged,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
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
                Icon(
                  Icons.record_voice_over,
                  color: AppTheme.textLight,
                  size: 24,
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
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: AppConstants.hussaryReciters.entries.map((entry) {
                final reciter = entry.value;
                final isSelected = selectedReciterId == reciter.id;
                
                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    gradient: isSelected ? AppTheme.goldGradient : null,
                    color: isSelected ? null : Colors.grey.shade50,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isSelected ? AppTheme.primaryGold : Colors.grey.shade300,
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
                              colors: [Colors.white, Colors.white70],
                            )
                          : AppTheme.primaryGradient,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        _getReciterIcon(reciter.id),
                        color: isSelected ? AppTheme.darkGreen : AppTheme.textLight,
                        size: 24,
                      ),
                    ),
                    title: Text(
                      reciter.name,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: isSelected ? Colors.white : AppTheme.textPrimary,
                        fontSize: 16,
                      ),
                    ),
                    subtitle: Text(
                      reciter.description,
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
                    onTap: () => onReciterChanged(reciter.id),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  IconData _getReciterIcon(String reciterId) {
    switch (reciterId) {
      case 'hussary_64':
        return Icons.volume_up;
      case 'hussary_128':
        return Icons.high_quality;
      case 'hussary_murattal':
        return Icons.slow_motion_video;
      case 'hussary_mujawwad':
        return Icons.music_note;
      default:
        return Icons.person;
    }
  }
}
