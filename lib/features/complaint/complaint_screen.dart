import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/motion.dart';
import '../../core/sun_arc.dart';
import '../../core/theme.dart';
import '../../core/translation.dart';
import '../../core/ui.dart';
import '../../data/models.dart';
import '../profile/profile_form.dart' show BottomAction;
import 'status_sheet.dart';

/// One complaint, for both roles. Admins also get contact buttons, internal
/// notes and status changes.
class ComplaintScreen extends StatefulWidget {
  const ComplaintScreen({super.key, required this.initial});

  final Complaint initial;

  @override
  State<ComplaintScreen> createState() => _ComplaintScreenState();
}

class _ComplaintScreenState extends State<ComplaintScreen> {
  late final _stream = context.app.repo.complaint(widget.initial.id);

  @override
  Widget build(BuildContext context) => StreamBuilder(
    stream: _stream,
    builder: (context, snap) {
      if (snap.hasError) debugPrint('Complaint failed: ${snap.error}');
      return _view(context, snap.data ?? widget.initial);
    },
  );

  Widget _view(BuildContext context, Complaint c) {
    final app = context.watchApp;
    final l = context.l10n;
    final color = statusColor(context, c.status);
    final canReopen =
        !app.isAdmin && c.reopenableAt(DateTime.now(), app.config);
    final reason = c.status == Status.rejected ? c.rejectionReason : null;

    return Scaffold(
      appBar: AppBar(title: Text(c.ticket)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(kGutter, 4, kGutter, 32),
        children: [
          Center(
            child: SizedBox(
              width: 260,
              height: 150,
              child: SunArc(
                progress: statusProgress(c.status),
                color: color,
                track: context.palette.line,
                stroke: 5,
                sunRadius: 12,
                child: Align(
                  alignment: const Alignment(0, .75),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 52),
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 350),
                      child: Text(
                        app.config.label('statuses', c.status.code, app.lang),
                        key: ValueKey(c.status),
                        textAlign: TextAlign.center,
                        style: context.type.headlineMedium,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          if (reason != null)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                app.config.label('rejectionReasons', reason, app.lang),
                textAlign: TextAlign.center,
                style: context.type.bodyMedium!.copyWith(color: color),
              ),
            ),
          const SizedBox(height: 24),
          if (app.isAdmin) ...[
            Reveal(index: 1, child: _CustomerPanel(c)),
            const SizedBox(height: 12),
          ],
          Reveal(index: 2, child: _DetailsPanel(c)),
          const SizedBox(height: 28),
          Text(l.progress, style: context.type.titleLarge),
          const SizedBox(height: 14),
          _Timeline(c.timeline),
          if (canReopen) ...[
            const SizedBox(height: 16),
            Text(
              l.reopenBody(app.config.reopenDays),
              style: context.type.bodySmall,
            ),
            const SizedBox(height: 12),
            OutlinedButton(onPressed: () => _reopen(c), child: Text(l.reopen)),
          ],
          if (app.isAdmin) ...[const SizedBox(height: 28), _Notes(c.id)],
        ],
      ),
      bottomNavigationBar: app.isAdmin
          ? BottomAction(
              child: FilledButton(
                onPressed: () => _changeStatus(c),
                child: Text(l.updateStatus),
              ),
            )
          : null,
    );
  }

  Future<void> _changeStatus(Complaint c) async {
    final done = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => StatusSheet(c),
    );
    if (done == true && mounted) {
      HapticFeedback.mediumImpact();
      toast(context, context.l10n.statusUpdated);
    }
  }

  Future<void> _reopen(Complaint c) async {
    final done = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => ReopenSheet(c),
    );
    if (done == true && mounted) toast(context, context.l10n.reopened);
  }
}

class _CustomerPanel extends StatelessWidget {
  const _CustomerPanel(this.c);

  final Complaint c;

  @override
  Widget build(BuildContext context) {
    final app = context.watchApp;
    final l = context.l10n;
    final who = c.customer;

    // Written in the customer's language, whatever the admin is using.
    String message() => app.config
        .local('whatsapp', 'template')
        .of(who.lang)
        .replaceAll('{name}', who.name)
        .replaceAll('{ticket}', c.ticket)
        .replaceAll(
          '{category}',
          app.config.label('categories', c.category, who.lang),
        );

    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l.customer, style: context.type.labelSmall),
          const SizedBox(height: 2),
          Text(who.name, style: context.type.titleLarge),
          Text('+91 ${who.phone}', style: context.type.bodyMedium),
          Text(who.address, style: context.type.bodySmall),
          const SizedBox(height: 16),
          Row(
            children: [
              _Contact(
                icon: Icons.call_outlined,
                label: l.call,
                strong: true,
                onTap: () => openLink(context, callUri(who.phone)),
              ),
              const SizedBox(width: 10),
              _Contact(
                icon: Icons.chat_outlined,
                label: l.whatsapp,
                onTap: () =>
                    openLink(context, whatsappUri(who.phone, message())),
              ),
              const SizedBox(width: 10),
              _Contact(
                icon: Icons.place_outlined,
                label: l.directions,
                onTap: () => openLink(context, mapUri(who.address)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Contact extends StatelessWidget {
  const _Contact({
    required this.icon,
    required this.label,
    required this.onTap,
    this.strong = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool strong;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final fg = strong ? p.onSun : p.ink;
    return Expanded(
      child: Pressable(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
          decoration: BoxDecoration(
            color: strong ? p.sun : p.paper,
            borderRadius: BorderRadius.circular(kControlRadius),
          ),
          child: Column(
            children: [
              Icon(icon, size: 23, color: fg),
              const SizedBox(height: 5),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.type.labelMedium!.copyWith(color: fg),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DetailsPanel extends StatelessWidget {
  const _DetailsPanel(this.c);

  final Complaint c;

  @override
  Widget build(BuildContext context) {
    final app = context.watchApp;
    final l = context.l10n;
    final cfg = app.config;
    final rows = [
      // Without a slot the customer never picked a visit, so the date is unused.
      if (c.slot.isNotEmpty)
        (
          l.visit,
          '${dayText(context, c.visitDate)}\n'
              '${cfg.label('timeSlots', c.slot, app.lang)}',
        ),
      (l.priority, cfg.label('priorities', c.priority, app.lang)),
      (l.raisedOn, dateTimeText(context, c.createdAt)),
    ];
    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            cfg.label('categories', c.category, app.lang),
            style: context.type.titleLarge,
          ),
          const SizedBox(height: 6),
          TranslatableText(c.description, style: context.type.bodyLarge),
          const SizedBox(height: 16),
          for (final (label, value) in rows) ...[
            const Divider(),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 11),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: Text(label, style: context.type.bodySmall)),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: Text(
                      value,
                      textAlign: TextAlign.end,
                      style: context.type.labelMedium,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Newest first, so the latest news is what you read.
class _Timeline extends StatelessWidget {
  const _Timeline(this.events);

  final List<TimelineEvent> events;

  @override
  Widget build(BuildContext context) {
    final app = context.watchApp;
    final p = context.palette;
    final items = events.reversed.toList();
    return Column(
      children: [
        for (final (i, e) in items.indexed)
          Reveal(
            key: ValueKey('${e.at.microsecondsSinceEpoch}-${e.status}'),
            index: 3 + i,
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(
                    width: 22,
                    child: Column(
                      children: [
                        const SizedBox(height: 5),
                        Container(
                          width: 13,
                          height: 13,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: i == 0
                                ? statusColor(context, e.status)
                                : p.paper,
                            border: Border.all(
                              width: 2.5,
                              color: i == 0
                                  ? statusColor(context, e.status)
                                  : p.muted,
                            ),
                          ),
                        ),
                        if (i < items.length - 1)
                          Expanded(
                            child: Container(
                              width: 2,
                              margin: const EdgeInsets.only(top: 5),
                              color: p.line,
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            app.config.label(
                              'statuses',
                              e.status.code,
                              app.lang,
                            ),
                            style: context.type.titleSmall,
                          ),
                          Text(
                            dateTimeText(context, e.at),
                            style: context.type.labelSmall,
                          ),
                          if (e.note.isNotEmpty)
                            Padding(
                              padding: const EdgeInsets.only(top: 6),
                              child: Text(
                                e.note,
                                style: context.type.bodyMedium,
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
      ],
    );
  }
}

class _Notes extends StatefulWidget {
  const _Notes(this.complaintId);

  final String complaintId;

  @override
  State<_Notes> createState() => _NotesState();
}

class _NotesState extends State<_Notes> {
  late final _stream = context.app.repo.notes(widget.complaintId);
  final _text = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _add() async {
    final text = _text.text.trim();
    if (text.isEmpty || _busy) return;
    final app = context.app;
    setState(() => _busy = true);
    try {
      final user = app.user!;
      await app.repo.addNote(
        widget.complaintId,
        text,
        user.name.isEmpty ? user.email : user.name,
      );
      _text.clear();
    } catch (e) {
      debugPrint('Note failed: $e');
      if (mounted) toast(context, context.l10n.saveFailed);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l.internalNotes, style: context.type.titleLarge),
        Text(l.internalOnly, style: context.type.bodySmall),
        const SizedBox(height: 14),
        TextField(
          controller: _text,
          minLines: 1,
          maxLines: 4,
          textCapitalization: TextCapitalization.sentences,
          inputFormatters: [LengthLimitingTextInputFormatter(1000)],
          decoration: InputDecoration(
            hintText: l.addNote,
            suffixIcon: IconButton(
              tooltip: l.addNote,
              onPressed: _busy ? null : _add,
              icon: const Icon(Icons.arrow_upward_rounded),
            ),
          ),
        ),
        const SizedBox(height: 12),
        StreamBuilder(
          stream: _stream,
          builder: (context, snap) => Column(
            children: [
              for (final n in snap.data ?? const <InternalNote>[])
                Reveal(
                  key: ValueKey(n.at),
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Panel(
                      color: context.palette.sunSoft,
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(n.text, style: context.type.bodyMedium),
                          const SizedBox(height: 4),
                          Text(
                            '${n.author}, ${relativeTime(context, n.at)}',
                            style: context.type.labelSmall,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
