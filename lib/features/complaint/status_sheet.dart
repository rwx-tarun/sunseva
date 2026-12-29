import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/motion.dart';
import '../../core/theme.dart';
import '../../core/ui.dart';
import '../../data/models.dart';

class _SheetFrame extends StatelessWidget {
  const _SheetFrame({
    required this.title,
    required this.children,
    required this.action,
  });

  final String title;
  final List<Widget> children;
  final Widget action;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    padding: EdgeInsets.fromLTRB(
      kGutter,
      0,
      kGutter,
      20 +
          MediaQuery.viewInsetsOf(context).bottom +
          MediaQuery.viewPaddingOf(context).bottom,
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(title, style: context.type.headlineMedium),
        const SizedBox(height: 18),
        ...children,
        const SizedBox(height: 20),
        action,
      ],
    ),
  );
}

/// Admin: pick the next status, with a reason when rejecting.
class StatusSheet extends StatefulWidget {
  const StatusSheet(this.complaint, {super.key});

  final Complaint complaint;

  @override
  State<StatusSheet> createState() => _StatusSheetState();
}

class _StatusSheetState extends State<StatusSheet> {
  late Status _status = widget.complaint.status.next.first;
  String? _reason;
  final _note = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _busy = true);
    try {
      await context.app.repo.setStatus(
        widget.complaint,
        _status,
        note: _note.text.trim(),
        rejectionReason: _status == Status.rejected ? _reason : null,
      );
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      debugPrint('Status change failed: $e');
      if (!mounted) return;
      toast(context, context.l10n.saveFailed);
      setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watchApp;
    final l = context.l10n;
    final rejecting = _status == Status.rejected;
    final reasons = app.config.active('rejectionReasons');
    final ready = !rejecting || _reason != null || reasons.isEmpty;
    return _SheetFrame(
      title: l.moveTo,
      action: BusyButton(
        label: l.updateStatus,
        busy: _busy,
        onPressed: ready ? _save : null,
      ),
      children: [
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            for (final s in widget.complaint.status.next)
              ChoicePill(
                label: app.config.label('statuses', s.code, app.lang),
                dot: statusColor(context, s),
                selected: s == _status,
                onTap: () => setState(() => _status = s),
              ),
          ],
        ),
        AnimatedSize(
          duration: const Duration(milliseconds: 280),
          curve: kEase,
          alignment: Alignment.topCenter,
          child: !rejecting
              ? const SizedBox(width: double.infinity)
              : Padding(
                  padding: const EdgeInsets.only(top: 22),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l.rejectWhy, style: context.type.titleMedium),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: [
                          for (final r in reasons)
                            ChoicePill(
                              label: r.name.of(app.lang),
                              selected: r.id == _reason,
                              onTap: () => setState(() => _reason = r.id),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
        ),
        const SizedBox(height: 22),
        TextField(
          controller: _note,
          minLines: 2,
          maxLines: 4,
          textCapitalization: TextCapitalization.sentences,
          inputFormatters: [LengthLimitingTextInputFormatter(500)],
          decoration: InputDecoration(hintText: l.noteCustomer),
        ),
      ],
    );
  }
}

/// Customer: say what is still wrong and reopen.
class ReopenSheet extends StatefulWidget {
  const ReopenSheet(this.complaint, {super.key});

  final Complaint complaint;

  @override
  State<ReopenSheet> createState() => _ReopenSheetState();
}

class _ReopenSheetState extends State<ReopenSheet> {
  final _note = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _busy = true);
    try {
      await context.app.repo.reopen(widget.complaint, _note.text.trim());
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      debugPrint('Reopen failed: $e');
      if (!mounted) return;
      toast(context, context.l10n.saveFailed);
      setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => _SheetFrame(
    title: context.l10n.reopen,
    action: ListenableBuilder(
      listenable: _note,
      builder: (context, _) => BusyButton(
        label: context.l10n.reopen,
        busy: _busy,
        onPressed: _note.text.trim().isEmpty ? null : _save,
      ),
    ),
    children: [
      TextField(
        controller: _note,
        autofocus: true,
        minLines: 3,
        maxLines: 5,
        textCapitalization: TextCapitalization.sentences,
        inputFormatters: [LengthLimitingTextInputFormatter(500)],
        decoration: InputDecoration(hintText: context.l10n.reopenHint),
      ),
    ],
  );
}
