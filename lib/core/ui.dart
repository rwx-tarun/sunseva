import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../data/models.dart';
import '../l10n/app_localizations.dart';
import '../state/app_state.dart';
import 'motion.dart';
import 'theme.dart';

extension AppContext on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
  AppState get app => read<AppState>();
  AppState get watchApp => watch<AppState>();
}

/// Icon names that can be typed into a category's `icon` field.
IconData categoryIcon(String? name) => switch (name) {
  'power' => Icons.power_off_outlined,
  'inverter' => Icons.electrical_services_outlined,
  'panel' => Icons.solar_power_outlined,
  'wiring' => Icons.cable_outlined,
  'battery' => Icons.battery_alert_outlined,
  'meter' => Icons.speed_outlined,
  'cleaning' => Icons.water_drop_outlined,
  'billing' => Icons.receipt_long_outlined,
  'install' => Icons.construction_outlined,
  'warranty' => Icons.verified_user_outlined,
  'app' => Icons.phone_android_outlined,
  _ => Icons.help_outline_rounded,
};

String relativeTime(BuildContext context, DateTime at) {
  final diff = DateTime.now().difference(at);
  if (diff.inMinutes < 1) return context.l10n.justNow;
  if (diff.inMinutes < 60) return context.l10n.minutesAgo(diff.inMinutes);
  if (diff.inHours < 12) return context.l10n.hoursAgo(diff.inHours);
  return dateTimeText(context, at);
}

String dateTimeText(BuildContext context, DateTime at) {
  final lang = Localizations.localeOf(context).languageCode;
  return DateFormat('d MMM, h:mm a', lang).format(at);
}

String dayText(BuildContext context, DateTime day) {
  final now = DateTime.now();
  final diff = DateTime(
    day.year,
    day.month,
    day.day,
  ).difference(DateTime(now.year, now.month, now.day)).inHours;
  if (diff == 0) return context.l10n.today;
  if (diff > 0 && diff <= 25) return context.l10n.tomorrow;
  final lang = Localizations.localeOf(context).languageCode;
  return DateFormat('EEE, d MMM', lang).format(day);
}

void toast(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}

/// Numbers in Firestore may be typed with spaces or a country code.
String dialable(String phone) {
  final digits = phone.replaceAll(RegExp(r'\D'), '');
  return digits.length == 10 ? '91$digits' : digits;
}

Future<void> openLink(BuildContext context, Uri uri) async {
  var ok = false;
  try {
    ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
  } on PlatformException {
    ok = false;
  }
  if (!ok && context.mounted) toast(context, context.l10n.cantOpen);
}

Uri callUri(String phone) => Uri(scheme: 'tel', path: '+${dialable(phone)}');

Uri whatsappUri(String phone, [String text = '']) => Uri.parse(
  'https://wa.me/${dialable(phone)}'
  '${text.isEmpty ? '' : '?text=${Uri.encodeComponent(text)}'}',
);

Uri mapUri(String address) => Uri.parse(
  'https://www.google.com/maps/search/?api=1'
  '&query=${Uri.encodeComponent(address)}',
);

/// White card with a hairline edge.
class Panel extends StatelessWidget {
  const Panel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(18),
    this.color,
  });

  final Widget child;
  final EdgeInsets padding;
  final Color? color;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: padding,
    decoration: BoxDecoration(
      color: color ?? context.palette.surface,
      borderRadius: BorderRadius.circular(kCardRadius),
      border: Border.all(color: context.palette.line),
    ),
    child: child,
  );
}

/// Button that shows its own progress and ignores repeat taps.
class BusyButton extends StatelessWidget {
  const BusyButton({
    super.key,
    required this.label,
    required this.busy,
    required this.onPressed,
    this.leading,
    this.style,
  });

  final String label;
  final bool busy;
  final VoidCallback? onPressed;
  final Widget? leading;
  final ButtonStyle? style;

  @override
  Widget build(BuildContext context) => FilledButton(
    style: style,
    onPressed: onPressed == null
        ? null
        : () {
            if (!busy) onPressed!();
          },
    child: AnimatedSwitcher(
      duration: const Duration(milliseconds: 200),
      child: busy
          ? SizedBox.square(
              key: const ValueKey('busy'),
              dimension: 22,
              child: CircularProgressIndicator(
                strokeWidth: 2.4,
                color: DefaultTextStyle.of(context).style.color,
                semanticsLabel: label,
              ),
            )
          : Row(
              key: ValueKey(label),
              mainAxisSize: MainAxisSize.min,
              children: [
                if (leading != null) ...[leading!, const SizedBox(width: 12)],
                Flexible(child: Text(label, textAlign: TextAlign.center)),
              ],
            ),
    ),
  );
}

/// Choice pill that fills when selected.
class ChoicePill extends StatelessWidget {
  const ChoicePill({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.dot,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Color? dot;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Pressable(
      onTap: onTap,
      selected: selected,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: kEase,
        constraints: const BoxConstraints(minHeight: 48),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
        decoration: BoxDecoration(
          color: selected ? p.ink : p.surface,
          borderRadius: BorderRadius.circular(kCardRadius),
          border: Border.all(color: selected ? p.ink : p.line),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (dot != null) ...[
              Container(
                width: 9,
                height: 9,
                decoration: BoxDecoration(
                  color: selected ? p.sun : dot,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 9),
            ],
            Flexible(
              child: Text(
                label,
                style: context.type.labelMedium!.copyWith(
                  fontSize: 15,
                  color: selected ? p.paper : p.ink,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Shared empty, error and full-screen message layout.
class Notice extends StatelessWidget {
  const Notice({
    super.key,
    required this.icon,
    required this.title,
    required this.body,
    this.action,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String body;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => Center(
    child: SingleChildScrollView(
      padding: const EdgeInsets.all(32),
      child: Reveal(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 76,
              height: 76,
              decoration: BoxDecoration(
                color: context.palette.sunSoft,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 32, color: context.palette.ink),
            ),
            const SizedBox(height: 22),
            Text(
              title,
              style: context.type.headlineMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 340),
              child: Text(
                body,
                textAlign: TextAlign.center,
                style: context.type.bodyMedium!.copyWith(
                  color: context.palette.muted,
                ),
              ),
            ),
            if (action != null) ...[
              const SizedBox(height: 26),
              FilledButton(onPressed: onAction, child: Text(action!)),
            ],
          ],
        ),
      ),
    ),
  );
}

class LoadError extends StatelessWidget {
  const LoadError({super.key, required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Notice(
    icon: Icons.cloud_off_outlined,
    title: context.l10n.loadFailed,
    body: context.l10n.loadFailedBody,
    action: context.l10n.tryAgain,
    onAction: onRetry,
  );
}

/// English / Hindi switch with a sliding thumb.
class LanguageSwitch extends StatelessWidget {
  const LanguageSwitch({super.key, this.onDark = false});

  final bool onDark;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final app = context.watchApp;
    const options = [('en', 'English'), ('hi', 'हिन्दी')];
    final idle = onDark ? Colors.white : p.muted;
    return Container(
      width: 184,
      height: 48,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: onDark ? Colors.white.withValues(alpha: .14) : p.line,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Stack(
        children: [
          AnimatedAlign(
            duration: reduceMotion(context)
                ? Duration.zero
                : const Duration(milliseconds: 320),
            curve: kEase,
            alignment: app.lang == 'en'
                ? Alignment.centerLeft
                : Alignment.centerRight,
            child: FractionallySizedBox(
              widthFactor: .5,
              heightFactor: 1,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: onDark ? Colors.white : p.surface,
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
            ),
          ),
          Row(
            children: [
              for (final (code, name) in options)
                Expanded(
                  child: Semantics(
                    button: true,
                    selected: app.lang == code,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () {
                        HapticFeedback.selectionClick();
                        app.setLang(code);
                      },
                      child: Center(
                        child: Text(
                          name,
                          style: context.type.labelMedium!.copyWith(
                            color: app.lang == code
                                ? (onDark ? Palette.light.ink : p.ink)
                                : idle,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Status label in the colour set in Firestore.
class StatusTag extends StatelessWidget {
  const StatusTag(this.status, {super.key});

  final Status status;

  @override
  Widget build(BuildContext context) {
    final app = context.watchApp;
    final color = statusColor(context, status);
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: .12),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        app.config.label('statuses', status.code, app.lang),
        style: context.type.labelSmall!.copyWith(color: color),
      ),
    );
  }
}

Color statusColor(BuildContext context, Status status) =>
    hexColor(context, context.app.config.find('statuses', status.code)?.color);
