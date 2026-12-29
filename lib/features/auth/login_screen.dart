import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/motion.dart';
import '../../core/sun_arc.dart';
import '../../core/theme.dart';
import '../../core/ui.dart';
import '../../data/repository.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  String? _busy;

  Future<void> _signIn(String which) async {
    if (_busy != null) return;
    setState(() => _busy = which);
    try {
      await context.app.repo.signIn(demoAdmin: which == 'admin');
    } on SignInCancelled {
      // The person closed the picker; nothing to explain.
    } catch (e) {
      debugPrint('Sign-in failed: $e');
      if (mounted) toast(context, context.l10n.signInFailed);
    } finally {
      if (mounted) setState(() => _busy = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watchApp;
    final l = context.l10n;
    final white = FilledButton.styleFrom(
      backgroundColor: Colors.white,
      foregroundColor: Palette.light.ink,
      minimumSize: const Size.fromHeight(58),
    );
    final links = [
      (l.privacy, app.config.text('legal', 'privacyUrl')),
      (l.terms, app.config.text('legal', 'termsUrl')),
    ].where((e) => Uri.tryParse(e.$2)?.hasScheme ?? false);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: overlayFor(Brightness.dark),
      child: Scaffold(
        body: DecoratedBox(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFF0A2A36), Color(0xFF175765)],
            ),
          ),
          child: SafeArea(
            child: CustomScrollView(
              slivers: [
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(28, 16, 28, 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Align(
                          alignment: Alignment.centerRight,
                          child: LanguageSwitch(onDark: true),
                        ),
                        const Spacer(),
                        ExcludeSemantics(
                          child: AspectRatio(
                            aspectRatio: 1.75,
                            child: SunArc(
                              progress: .62,
                              color: Palette.dark.sun,
                              track: Colors.white.withValues(alpha: .16),
                              stroke: 4,
                              sunRadius: 21,
                              duration: const Duration(milliseconds: 1900),
                            ),
                          ),
                        ),
                        const Spacer(),
                        Reveal(
                          index: 3,
                          child: Text(
                            l.loginTitle,
                            style: context.type.displayMedium!.copyWith(
                              color: Colors.white,
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Reveal(
                          index: 5,
                          child: Text(
                            l.loginBody,
                            style: context.type.bodyLarge!.copyWith(
                              color: Colors.white.withValues(alpha: .8),
                            ),
                          ),
                        ),
                        const SizedBox(height: 32),
                        if (app.repo.isDemo) ...[
                          Reveal(
                            index: 7,
                            child: BusyButton(
                              label: l.demoCustomer,
                              busy: _busy == 'customer',
                              style: white,
                              onPressed: () => _signIn('customer'),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Reveal(
                            index: 8,
                            child: BusyButton(
                              label: l.demoAdmin,
                              busy: _busy == 'admin',
                              style: white.copyWith(
                                backgroundColor: WidgetStatePropertyAll(
                                  Colors.white.withValues(alpha: .14),
                                ),
                                foregroundColor: const WidgetStatePropertyAll(
                                  Colors.white,
                                ),
                              ),
                              onPressed: () => _signIn('admin'),
                            ),
                          ),
                          const SizedBox(height: 14),
                          Center(
                            child: Text(
                              l.demoNote,
                              textAlign: TextAlign.center,
                              style: context.type.bodySmall!.copyWith(
                                color: Colors.white.withValues(alpha: .8),
                              ),
                            ),
                          ),
                        ] else
                          Reveal(
                            index: 7,
                            child: BusyButton(
                              label: l.continueGoogle,
                              busy: _busy != null,
                              style: white,
                              leading: const _GoogleMark(),
                              onPressed: () => _signIn('customer'),
                            ),
                          ),
                        if (links.isNotEmpty)
                          Center(
                            child: Wrap(
                              children: [
                                for (final (label, url) in links)
                                  TextButton(
                                    style: TextButton.styleFrom(
                                      foregroundColor: Colors.white,
                                      textStyle: context.type.labelSmall,
                                    ),
                                    onPressed: () =>
                                        openLink(context, Uri.parse(url)),
                                    child: Text(label),
                                  ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _GoogleMark extends StatelessWidget {
  const _GoogleMark();

  @override
  Widget build(BuildContext context) =>
      const CustomPaint(size: Size.square(20), painter: _GooglePainter());
}

class _GooglePainter extends CustomPainter {
  const _GooglePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width * .21;
    final rect = (Offset.zero & size).deflate(w / 2);
    void arc(double from, double to, int color) => canvas.drawArc(
      rect,
      from * math.pi / 180,
      (to - from) * math.pi / 180,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = w
        ..color = Color(color),
    );
    arc(-160, -42, 0xFFEA4335);
    arc(152, 200, 0xFFFBBC05);
    arc(48, 152, 0xFF34A853);
    arc(0, 48, 0xFF4285F4);
    canvas.drawRect(
      Rect.fromLTRB(
        size.width * .5,
        size.height / 2 - w / 2,
        size.width,
        size.height / 2 + w / 2,
      ),
      Paint()..color = const Color(0xFF4285F4),
    );
  }

  @override
  bool shouldRepaint(_GooglePainter old) => false;
}
