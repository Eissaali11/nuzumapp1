import 'package:flutter/material.dart';

import '../localization/app_locale_mode.dart';
import '../localization/app_localizations.dart';

class LanguageMenuButton extends StatelessWidget {
  const LanguageMenuButton({
    super.key,
    required this.localeMode,
    required this.onSelected,
  });

  final AppLocaleMode localeMode;
  final Future<void> Function(AppLocaleMode mode) onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return IconButton(
      tooltip: l10n.language,
      icon: const Icon(Icons.language),
      onPressed: () {
        showModalBottomSheet<void>(
          context: context,
          isScrollControlled: true,
          showDragHandle: true,
          builder: (sheetContext) {
            return _LanguageSettingsSheet(
              localeMode: localeMode,
              onSelected: (mode) async {
                await onSelected(mode);
                if (sheetContext.mounted) {
                  Navigator.of(sheetContext).pop();
                }
              },
            );
          },
        );
      },
    );
  }
}

class _LanguageSettingsSheet extends StatelessWidget {
  const _LanguageSettingsSheet({
    required this.localeMode,
    required this.onSelected,
  });

  final AppLocaleMode localeMode;
  final Future<void> Function(AppLocaleMode mode) onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final maxSheetHeight = MediaQuery.sizeOf(context).height * 0.82;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: maxSheetHeight),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l10n.language,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  l10n.languageSettingsDescription,
                  style: theme.textTheme.bodyMedium,
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surfaceContainerHighest.withValues(
                      alpha: 0.5,
                    ),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.check_circle_outline,
                        color: theme.colorScheme.primary,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n.currentLanguageLabel,
                              style: theme.textTheme.labelLarge,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              _labelForMode(l10n, localeMode),
                              style: theme.textTheme.titleMedium,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                RadioGroup<AppLocaleMode>(
                  groupValue: localeMode,
                  onChanged: (value) {
                    if (value != null) {
                      onSelected(value);
                    }
                  },
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      RadioListTile<AppLocaleMode>(
                        value: AppLocaleMode.system,
                        title: Text(l10n.languageSystem),
                      ),
                      RadioListTile<AppLocaleMode>(
                        value: AppLocaleMode.arabic,
                        title: Text(l10n.languageArabic),
                      ),
                      RadioListTile<AppLocaleMode>(
                        value: AppLocaleMode.english,
                        title: Text(l10n.languageEnglish),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: Text(l10n.close),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _labelForMode(AppLocalizations l10n, AppLocaleMode mode) {
    switch (mode) {
      case AppLocaleMode.system:
        return l10n.languageSystem;
      case AppLocaleMode.arabic:
        return l10n.languageArabic;
      case AppLocaleMode.english:
        return l10n.languageEnglish;
    }
  }
}
