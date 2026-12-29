import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_mlkit_translation/google_mlkit_translation.dart';

import 'motion.dart';
import 'theme.dart';
import 'ui.dart';

/// Hindi if the text has any Devanagari, otherwise English. Hindi typed in
/// English letters counts as English, and won't translate well.
String writtenIn(String text) =>
    RegExp(r'[\u0900-\u097F]').hasMatch(text) ? 'hi' : 'en';

/// Translates on the phone with ML Kit; the text is never sent anywhere.
/// Each language (about 30 MB) is downloaded the first time it's needed.
class Translation {
  static Translation instance = Translation();

  final _done = <(String, String), String>{};

  bool get supported =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  Future<String> translate(String text, String to) async {
    final known = _done[(text, to)];
    if (known != null) return known;

    TranslateLanguage language(String code) =>
        code == 'hi' ? TranslateLanguage.hindi : TranslateLanguage.english;
    final source = language(writtenIn(text));
    final target = language(to);
    final models = OnDeviceTranslatorModelManager();
    for (final l in [source, target]) {
      if (await models.isModelDownloaded(l.bcpCode)) continue;
      // The person just asked for this, so don't wait for Wi-Fi.
      final ok = await models
          .downloadModel(l.bcpCode, isWifiRequired: false)
          .timeout(const Duration(minutes: 3));
      if (!ok) throw StateError('Could not download ${l.bcpCode}');
    }
    final translator = OnDeviceTranslator(
      sourceLanguage: source,
      targetLanguage: target,
    );
    try {
      return _done[(text, to)] = await translator.translateText(text);
    } finally {
      await translator.close();
    }
  }
}

/// Text someone typed, with a translate button when it isn't in the reader's
/// language. The original always stays visible.
class TranslatableText extends StatefulWidget {
  const TranslatableText(this.text, {super.key, this.style});

  final String text;
  final TextStyle? style;

  @override
  State<TranslatableText> createState() => _TranslatableTextState();
}

class _TranslatableTextState extends State<TranslatableText> {
  String? _result;
  String? _resultLang;
  bool _busy = false;

  Future<void> _translate(String lang) async {
    setState(() => _busy = true);
    try {
      final result = await Translation.instance.translate(widget.text, lang);
      if (!mounted) return;
      setState(() {
        _result = result;
        _resultLang = lang;
      });
    } catch (e) {
      debugPrint('Translation failed: $e');
      if (mounted) toast(context, context.l10n.translateFailed);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final lang = context.watchApp.lang;
    final original = Text(widget.text, style: widget.style);
    final hasLetters = RegExp(r'[A-Za-z\u0900-\u097F]').hasMatch(widget.text);
    if (!Translation.instance.supported ||
        !hasLetters ||
        writtenIn(widget.text) == lang) {
      return original;
    }
    final result = _resultLang == lang ? _result : null;
    return AnimatedSize(
      duration: reduceMotion(context)
          ? Duration.zero
          : const Duration(milliseconds: 280),
      curve: kEase,
      alignment: Alignment.topLeft,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          original,
          if (result != null)
            Reveal(
              key: ValueKey(lang),
              child: Container(
                width: double.infinity,
                margin: const EdgeInsets.only(top: 10),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: context.palette.sunSoft,
                  borderRadius: BorderRadius.circular(kControlRadius),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(result, style: widget.style),
                    const SizedBox(height: 4),
                    Text(l.translatedBy, style: context.type.labelSmall),
                  ],
                ),
              ),
            ),
          TextButton.icon(
            style: TextButton.styleFrom(
              padding: EdgeInsets.zero,
              textStyle: context.type.labelMedium,
            ),
            onPressed: _busy
                ? null
                : result != null
                ? () => setState(() => _result = null)
                : () => _translate(lang),
            icon: _busy
                ? const SizedBox.square(
                    dimension: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.translate_rounded, size: 18),
            label: Text(
              _busy
                  ? l.translating
                  : result != null
                  ? l.hideTranslation
                  : l.translate,
            ),
          ),
        ],
      ),
    );
  }
}
