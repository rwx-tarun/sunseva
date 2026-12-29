import 'package:flutter/material.dart';

import '../../core/motion.dart';
import '../../core/shell.dart';
import '../../core/theme.dart';
import '../../core/ui.dart';
import '../../data/models.dart';
import '../complaint/complaint_card.dart';
import '../profile/profile_tab.dart';

class AdminShell extends StatefulWidget {
  const AdminShell({super.key});

  @override
  State<AdminShell> createState() => _AdminShellState();
}

class _AdminShellState extends State<AdminShell> {
  int _tab = 0;
  Status? _filter;

  void _show(Status status) => setState(() {
    _filter = status;
    _tab = 1;
  });

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return FeedBuilder(
      source: context.app.repo.allComplaints,
      builder: (context, feed) => TabShell(
        index: _tab,
        onChanged: (i) => setState(() => _tab = i),
        tabs: [
          (Icons.wb_sunny_outlined, Icons.wb_sunny_rounded, l.tabOverview),
          (Icons.list_alt_outlined, Icons.list_alt_rounded, l.tabComplaints),
          (Icons.person_outline_rounded, Icons.person_rounded, l.tabProfile),
        ],
        children: [
          _Overview(feed: feed, onShow: _show),
          _AllComplaints(
            feed: feed,
            filter: _filter,
            onFilter: (s) => setState(() => _filter = s),
          ),
          const ProfileTab(),
        ],
      ),
    );
  }
}

class _Overview extends StatelessWidget {
  const _Overview({required this.feed, required this.onShow});

  final Feed feed;
  final ValueChanged<Status> onShow;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final app = context.watchApp;
    final items = feed.items;
    if (feed.failed) return LoadError(onRetry: feed.retry);
    if (items == null) {
      return const SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(kGutter, 28, kGutter, 0),
          child: Skeleton(count: 4, height: 130),
        ),
      );
    }

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    int count(Status s) => items.where((c) => c.status == s).length;
    final resolvedToday = items
        .where(
          (c) =>
              (c.status == Status.resolved || c.status == Status.closed) &&
              c.resolvedAt != null &&
              !c.resolvedAt!.isBefore(today),
        )
        .length;
    // High priority first, then whoever has waited longest.
    int rank(Complaint c) => c.priority == 'high' ? 0 : 1;
    final waiting = items.where((c) => c.status == Status.open).toList()
      ..sort((a, b) {
        final byRank = rank(a).compareTo(rank(b));
        return byRank != 0 ? byRank : a.createdAt.compareTo(b.createdAt);
      });

    String label(Status s) => app.config.label('statuses', s.code, app.lang);

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(kGutter, 24, kGutter, 32),
        children: [
          Text(l.tabOverview, style: context.type.headlineLarge),
          const SizedBox(height: 18),
          Reveal(
            child: Pressable(
              onTap: () => onShow(Status.open),
              child: Container(
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  color: context.palette.sun,
                  borderRadius: BorderRadius.circular(kCardRadius),
                ),
                child: _Stat(
                  value: count(Status.open),
                  label: label(Status.open),
                  color: context.palette.onSun,
                  big: true,
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: Reveal(
                    index: 1,
                    child: Pressable(
                      onTap: () => onShow(Status.inProgress),
                      child: Panel(
                        child: _Stat(
                          value: count(Status.inProgress),
                          label: label(Status.inProgress),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Reveal(
                    index: 2,
                    child: Pressable(
                      onTap: () => onShow(Status.resolved),
                      child: Panel(
                        child: _Stat(
                          value: resolvedToday,
                          label: l.resolvedToday,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 30),
          Text(l.needsAttention, style: context.type.titleLarge),
          const SizedBox(height: 12),
          if (waiting.isEmpty)
            Panel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l.allClear, style: context.type.titleMedium),
                  Text(l.allClearBody, style: context.type.bodySmall),
                ],
              ),
            )
          else
            for (final (i, c) in waiting.take(5).indexed)
              Padding(
                key: ValueKey(c.id),
                padding: const EdgeInsets.only(bottom: 12),
                child: Reveal(
                  index: 3 + i,
                  child: ComplaintCard(c, showCustomer: true),
                ),
              ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({
    required this.value,
    required this.label,
    this.color,
    this.big = false,
  });

  final int value;
  final String label;
  final Color? color;
  final bool big;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      CountUp(
        value,
        style: (big ? context.type.displayLarge : context.type.headlineLarge)!
            .copyWith(color: color, fontSize: big ? 60 : 34, height: 1.05),
      ),
      const SizedBox(height: 4),
      Text(
        label,
        style: (big ? context.type.titleMedium : context.type.bodySmall)!
            .copyWith(color: color),
      ),
    ],
  );
}

class _AllComplaints extends StatefulWidget {
  const _AllComplaints({
    required this.feed,
    required this.filter,
    required this.onFilter,
  });

  final Feed feed;
  final Status? filter;
  final ValueChanged<Status?> onFilter;

  @override
  State<_AllComplaints> createState() => _AllComplaintsState();
}

class _AllComplaintsState extends State<_AllComplaints> {
  final _search = TextEditingController();
  String _query = '';

  /// Found by ticket number on the server, for complaints too old to be in
  /// the live list.
  Complaint? _older;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  bool _matches(Complaint c) {
    final q = _query;
    if (q.isEmpty) return true;
    return c.ticket.toLowerCase().contains(q) ||
        c.customer.name.toLowerCase().contains(q) ||
        c.customer.phone.contains(q);
  }

  Future<void> _onQuery(String text) async {
    final q = text.trim().toLowerCase();
    setState(() {
      _query = q;
      _older = null;
    });
    final digits = RegExp(r'^(?:sol-?)?(\d{4,8})$').firstMatch(q)?.group(1);
    if (digits == null || (widget.feed.items ?? []).any(_matches)) return;
    try {
      final found = await context.app.repo.findByNumber(int.parse(digits));
      if (mounted && _query == q) setState(() => _older = found);
    } catch (e) {
      debugPrint('Ticket lookup failed: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final app = context.watchApp;
    final items = widget.feed.items;

    final Widget body;
    if (widget.feed.failed) {
      body = LoadError(onRetry: widget.feed.retry);
    } else if (items == null) {
      body = const SingleChildScrollView(
        padding: EdgeInsets.all(kGutter),
        child: Skeleton(count: 4),
      );
    } else {
      final shown = [...items.where(_matches), ?_older]
          .where((c) => widget.filter == null || c.status == widget.filter)
          .toList();
      body = shown.isEmpty
          ? Notice(
              icon: Icons.search_off_rounded,
              title: l.noResults,
              body: l.noResultsBody,
            )
          : ListView.separated(
              key: ValueKey(widget.filter),
              padding: const EdgeInsets.fromLTRB(kGutter, 8, kGutter, 32),
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              itemCount: shown.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (_, i) => Reveal(
                key: ValueKey(shown[i].id),
                index: i,
                child: ComplaintCard(shown[i], showCustomer: true),
              ),
            );
    }

    return SafeArea(
      bottom: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(kGutter, 24, kGutter, 14),
            child: Text(l.tabComplaints, style: context.type.headlineLarge),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: kGutter),
            child: TextField(
              controller: _search,
              onChanged: _onQuery,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: l.search,
                prefixIcon: Icon(
                  Icons.search_rounded,
                  color: context.palette.muted,
                ),
                suffixIcon: _query.isEmpty
                    ? null
                    : IconButton(
                        tooltip: MaterialLocalizations.of(
                          context,
                        ).deleteButtonTooltip,
                        icon: const Icon(Icons.close_rounded),
                        onPressed: () {
                          _search.clear();
                          _onQuery('');
                        },
                      ),
              ),
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(kGutter, 14, 10, 10),
            child: Row(
              children: [
                for (final s in <Status?>[null, ...Status.values])
                  Padding(
                    padding: const EdgeInsets.only(right: 10),
                    child: ChoicePill(
                      label: s == null
                          ? l.all
                          : app.config.label('statuses', s.code, app.lang),
                      dot: s == null ? null : statusColor(context, s),
                      selected: widget.filter == s,
                      onTap: () => widget.onFilter(s),
                    ),
                  ),
              ],
            ),
          ),
          Expanded(child: body),
        ],
      ),
    );
  }
}
