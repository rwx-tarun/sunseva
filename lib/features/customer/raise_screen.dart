import 'package:animations/animations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/motion.dart';
import '../../core/sun_arc.dart';
import '../../core/theme.dart';
import '../../core/ui.dart';
import '../../data/models.dart';
import '../complaint/complaint_screen.dart';
import '../profile/profile_form.dart' show BottomAction;

/// Set to true to ask for a visit day and time again.
const _askVisit = false;
const _steps = _askVisit ? 3 : 2;

/// Short steps: what, how bad and, if [_askVisit] is on, when.
class RaiseScreen extends StatefulWidget {
  const RaiseScreen({super.key});

  @override
  State<RaiseScreen> createState() => _RaiseScreenState();
}

class _RaiseScreenState extends State<RaiseScreen> {
  int _step = 0;
  bool _forward = true;
  bool _busy = false;
  bool _showError = false;

  String? _category;
  String? _priority;
  String? _slot;
  late DateTime _day;
  final _text = TextEditingController();

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _day = DateTime(now.year, now.month, now.day + 1);
    final cfg = context.app.config;
    final priorities = cfg.active('priorities');
    if (priorities.isNotEmpty) {
      _priority = priorities
          .firstWhere((o) => o.isDefault, orElse: () => priorities.first)
          .id;
    }
    // An empty slot means the customer wasn't asked for a visit time.
    if (_askVisit) _slot = cfg.active('timeSlots').firstOrNull?.id;
  }

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _go(int step) {
    FocusScope.of(context).unfocus();
    setState(() {
      _forward = step > _step;
      _step = step;
    });
  }

  Future<void> _back() async {
    if (_busy) return;
    if (_step > 0) return _go(_step - 1);
    if (_text.text.trim().isNotEmpty) {
      final l = context.l10n;
      final leave = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(l.discardTitle),
          content: Text(l.discardBody),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(l.discard),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(l.keepWriting),
            ),
          ],
        ),
      );
      if (leave != true) return;
    }
    if (mounted) Navigator.pop(context);
  }

  Future<void> _next() async {
    if (_step == 1) {
      if (_text.text.trim().length < 5) {
        setState(() => _showError = true);
        return;
      }
      if (_askVisit) return _go(2);
    }
    await _submit();
  }

  Future<void> _submit() async {
    final app = context.app;
    setState(() => _busy = true);
    try {
      final created = await app.repo.createComplaint(
        app.user!,
        app.profile!.copyWith(lang: app.lang),
        ComplaintDraft(
          category: _category!,
          priority: _priority ?? 'medium',
          slot: _slot ?? '',
          visitDate: _day,
          description: _text.text.trim(),
        ),
      );
      if (!mounted) return;
      HapticFeedback.mediumImpact();
      await Navigator.pushReplacement(
        context,
        MaterialPageRoute<void>(builder: (_) => SentScreen(created)),
      );
    } catch (e) {
      debugPrint('Complaint failed: $e');
      if (!mounted) return;
      toast(context, context.l10n.submitFailed);
      setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final titles = [l.stepProblem, l.stepDetails, l.stepVisit];
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (popped, _) {
        if (!popped) _back();
      },
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            tooltip: l.back,
            onPressed: _back,
            icon: AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              child: Icon(
                _step == 0 ? Icons.close_rounded : Icons.arrow_back_rounded,
                key: ValueKey(_step == 0),
              ),
            ),
          ),
          actions: [
            Semantics(
              label: l.stepOf(_step + 1, _steps),
              child: SizedBox(
                width: 84,
                height: 46,
                child: SunArc(
                  progress: (_askVisit
                      ? const [.16, .5, .84]
                      : const [.25, .75])[_step],
                  color: context.palette.sun,
                  track: context.palette.line,
                  sunRadius: 6,
                  duration: const Duration(milliseconds: 600),
                ),
              ),
            ),
            const SizedBox(width: 16),
          ],
        ),
        body: PageTransitionSwitcher(
          reverse: !_forward,
          duration: reduceMotion(context)
              ? Duration.zero
              : const Duration(milliseconds: 380),
          transitionBuilder: (child, a, b) => SharedAxisTransition(
            animation: a,
            secondaryAnimation: b,
            transitionType: SharedAxisTransitionType.horizontal,
            fillColor: context.palette.paper,
            child: child,
          ),
          child: ListView(
            key: ValueKey(_step),
            padding: const EdgeInsets.fromLTRB(kGutter, 8, kGutter, 32),
            children: [
              Text(titles[_step], style: context.type.headlineLarge),
              const SizedBox(height: 22),
              ...switch (_step) {
                0 => _problem(context),
                1 => _details(context),
                _ => _visit(context),
              },
            ],
          ),
        ),
        bottomNavigationBar: _step == 0
            ? null
            : BottomAction(
                child: BusyButton(
                  label: _step == _steps - 1 ? l.submit : l.next,
                  busy: _busy,
                  onPressed: _next,
                ),
              ),
      ),
    );
  }

  List<Widget> _problem(BuildContext context) {
    final app = context.watchApp;
    final p = context.palette;
    final options = app.config.active('categories');
    final scale = MediaQuery.textScalerOf(context).scale(1);
    return [
      GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: 240,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          mainAxisExtent: 74 + 54 * scale.clamp(1, 3),
        ),
        itemCount: options.length,
        itemBuilder: (context, i) {
          final o = options[i];
          final selected = o.id == _category;
          return Reveal(
            index: i,
            child: Pressable(
              selected: selected,
              onTap: () {
                setState(() => _category = o.id);
                _go(1);
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: selected ? p.sunSoft : p.surface,
                  borderRadius: BorderRadius.circular(kCardRadius),
                  border: Border.all(
                    color: selected ? p.sun : p.line,
                    width: selected ? 2 : 1,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(categoryIcon(o.icon), size: 28, color: p.ink),
                    const Spacer(),
                    Text(
                      o.name.of(app.lang),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: context.type.titleSmall!.copyWith(height: 1.3),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    ];
  }

  List<Widget> _details(BuildContext context) {
    final app = context.watchApp;
    final l = context.l10n;
    return [
      Text(l.describe, style: context.type.titleMedium),
      const SizedBox(height: 10),
      TextField(
        controller: _text,
        minLines: 5,
        maxLines: 9,
        textCapitalization: TextCapitalization.sentences,
        inputFormatters: [LengthLimitingTextInputFormatter(1000)],
        onChanged: (_) {
          if (_showError) setState(() => _showError = false);
        },
        decoration: InputDecoration(
          hintText: l.describeHint,
          errorText: _showError ? l.describeError : null,
        ),
      ),
      const SizedBox(height: 26),
      Text(l.howUrgent, style: context.type.titleMedium),
      const SizedBox(height: 10),
      Wrap(
        spacing: 10,
        runSpacing: 10,
        children: [
          for (final o in app.config.active('priorities'))
            ChoicePill(
              label: o.name.of(app.lang),
              dot: hexColor(context, o.color),
              selected: o.id == _priority,
              onTap: () => setState(() => _priority = o.id),
            ),
        ],
      ),
    ];
  }

  List<Widget> _visit(BuildContext context) {
    final app = context.watchApp;
    final l = context.l10n;
    final now = DateTime.now();
    return [
      Text(l.pickDay, style: context.type.titleMedium),
      const SizedBox(height: 10),
      SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        clipBehavior: Clip.none,
        child: Row(
          children: [
            for (var i = 0; i < 10; i++)
              Builder(
                builder: (context) {
                  final day = DateTime(now.year, now.month, now.day + i);
                  return Padding(
                    padding: const EdgeInsets.only(right: 10),
                    child: ChoicePill(
                      label: dayText(context, day),
                      selected: day == _day,
                      onTap: () => setState(() => _day = day),
                    ),
                  );
                },
              ),
          ],
        ),
      ),
      const SizedBox(height: 26),
      Text(l.pickTime, style: context.type.titleMedium),
      const SizedBox(height: 10),
      Wrap(
        spacing: 10,
        runSpacing: 10,
        children: [
          for (final o in app.config.active('timeSlots'))
            ChoicePill(
              label: o.name.of(app.lang),
              selected: o.id == _slot,
              onTap: () => setState(() => _slot = o.id),
            ),
        ],
      ),
      const SizedBox(height: 30),
      Panel(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.place_outlined, color: context.palette.muted),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l.visitAt, style: context.type.labelSmall),
                  Text(
                    app.profile?.address ?? '',
                    style: context.type.titleMedium,
                  ),
                  Text(
                    '+91 ${app.profile?.phone ?? ''}',
                    style: context.type.bodySmall,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ];
  }
}

/// Sunrise, ticket number, and where to go next.
class SentScreen extends StatelessWidget {
  const SentScreen(this.complaint, {super.key});

  final Complaint complaint;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(28),
            child: Column(
              children: [
                ExcludeSemantics(
                  child: SizedBox(
                    width: 280,
                    height: 165,
                    child: SunArc(
                      progress: .5,
                      color: context.palette.sun,
                      track: context.palette.line,
                      stroke: 5,
                      sunRadius: 20,
                      duration: const Duration(milliseconds: 1500),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Reveal(
                  index: 5,
                  child: Text(
                    l.sentTitle,
                    textAlign: TextAlign.center,
                    style: context.type.headlineLarge,
                  ),
                ),
                const SizedBox(height: 18),
                Reveal(
                  index: 7,
                  child: Column(
                    children: [
                      Text(l.sentBody, style: context.type.bodySmall),
                      Text(complaint.ticket, style: context.type.displayMedium),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: BottomAction(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            FilledButton(
              onPressed: () => Navigator.pushReplacement(
                context,
                MaterialPageRoute<void>(
                  builder: (_) => ComplaintScreen(initial: complaint),
                ),
              ),
              child: Text(l.viewComplaint),
            ),
            const SizedBox(height: 6),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(l.done),
            ),
          ],
        ),
      ),
    );
  }
}
