import 'package:flutter/material.dart';

import '../../localization/l10n.dart';
import '../../providers/models/enum/available_language.dart';
import '../../theme/app_theme.dart';

/// Choix de la langue, appliqué tout de suite à toute l'application.
class LanguageSection extends StatelessWidget {
  const LanguageSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withAlpha(20),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.language,
                    color: AppColors.primary,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  l10n.language,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: SegmentedButton<AvailableLanguage>(
                segments: const [
                  ButtonSegment(
                    value: AvailableLanguage.fr,
                    label: Text('Français'),
                  ),
                  ButtonSegment(
                    value: AvailableLanguage.en,
                    label: Text('English'),
                  ),
                ],
                selected: {AppLanguage.current.value},
                onSelectionChanged: (choice) =>
                    AppLanguage.select(choice.single),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
