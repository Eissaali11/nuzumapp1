import 'package:flutter/material.dart';

import '../../../core/localization/app_locale_mode.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/widgets/language_menu_button.dart';

class SetupScreen extends StatefulWidget {
  const SetupScreen({
    super.key,
    required this.initialUrl,
    required this.isLoading,
    this.errorMessage,
    required this.onSave,
    required this.localeMode,
    required this.onLocaleModeChanged,
  });

  final String initialUrl;
  final bool isLoading;
  final String? errorMessage;
  final Future<void> Function(String value) onSave;
  final AppLocaleMode localeMode;
  final Future<void> Function(AppLocaleMode mode) onLocaleModeChanged;

  @override
  State<SetupScreen> createState() => _SetupScreenState();
}

class _SetupScreenState extends State<SetupScreen> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialUrl);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.setupTitle),
        actions: [
          LanguageMenuButton(
            localeMode: widget.localeMode,
            onSelected: widget.onLocaleModeChanged,
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.setupDescription),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Directionality(
                textDirection: TextDirection.rtl,
                child: Text(
                  'أمثلة سريعة:\n- محاكي أندرويد: http://10.0.2.2:5000\n- نفس الكمبيوتر: http://127.0.0.1:5000\n- هاتف على نفس الشبكة: استخدم عنوان IP الخاص بالكمبيوتر',
                ),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _controller,
              keyboardType: TextInputType.url,
              textDirection: TextDirection.ltr,
              decoration: InputDecoration(
                labelText: l10n.baseUrlLabel,
                hintText: l10n.baseUrlHint,
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: widget.isLoading
                  ? null
                  : () async {
                      await widget.onSave(_controller.text);
                    },
              child: widget.isLoading
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(l10n.saveAndContinue),
            ),
            if (widget.errorMessage != null && widget.errorMessage!.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Text(
                  widget.errorMessage!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
