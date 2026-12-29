import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/motion.dart';
import '../../core/shell.dart';
import '../../core/sun_arc.dart';
import '../../core/theme.dart';
import '../../core/ui.dart';
import '../complaint/complaint_card.dart';
import '../profile/profile_tab.dart';
import 'raise_screen.dart';

class CustomerShell extends StatefulWidget {
  const CustomerShell({super.key});

  @override
  State<CustomerShell> createState() => _CustomerShellState();
}

class _CustomerShellState extends State<CustomerShell> {
  int _tab = 0;
  late final String _uid = context.app.user!.uid;

  void _raise(Feed feed) {
    final app = context.app;
    final l = context.l10n;
    final active = (feed.items ?? []).where((c) => c.status.isActive).length;
    if (active >= app.config.maxOpen) {
      showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(l.limitTitle),
          content: Text(l.limitBody(app.config.maxOpen)),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(l.done),
            ),
          ],
        ),
      );
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        fullscreenDialog: true,
        builder: (_) => const RaiseScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return FeedBuilder(
      source: () => context.app.repo.myComplaints(_uid),
      builder: (context, feed) => TabShell(
        index: _tab,
        onChanged: (i) => setState(() => _tab = i),
        tabs: [
          (Icons.wb_sunny_outlined, Icons.wb_sunny_rounded, l.tabHome),
          (Icons.list_alt_outlined, Icons.list_alt_rounded, l.tabComplaints),
          (Icons.person_outline_rounded, Icons.person_rounded, l.tabProfile),
        ],
        children: [
          _Home(feed: feed, onRaise: () => _raise(feed)),
          _MyComplaints(feed: feed, onRaise: () => _raise(feed)),
          const ProfileTab(),
        ],
      ),
    );
  }
}

class _Home extends StatelessWidget {
  const _Home({required this.feed, required this.onRaise});

  final Feed feed;
  final VoidCallback onRaise;

  @override
  Widget build(BuildContext context) {
    final app = context.watchApp;
    final l = context.l10n;
    final cfg = app.config;
    final active = feed.items?.where((c) => c.status.isActive).toList();
    final bannerTitle = cfg.local('banner', 'title');
    final bannerMessage = cfg.local('banner', 'message');
    final showBanner =
        cfg.flag('banner', 'enabled') &&
        !(bannerTitle.isEmpty && bannerMessage.isEmpty);

    return ListView(
      padding: const EdgeInsets.only(bottom: 32),
      children: [
        // White status icons only while the sky is behind them.
        AnnotatedRegion<SystemUiOverlayStyle>(
          value: overlayFor(Brightness.dark),
          child: _SkyHero(onRaise: onRaise),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(kGutter, 20, kGutter, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (showBanner) ...[
                Reveal(
                  index: 2,
                  child: Panel(
                    color: context.palette.sunSoft,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (!bannerTitle.isEmpty)
                          Text(
                            bannerTitle.of(app.lang),
                            style: context.type.titleMedium,
                          ),
                        if (!bannerMessage.isEmpty)
                          Text(
                            bannerMessage.of(app.lang),
                            style: context.type.bodyMedium,
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
              ],
              Text(l.activeNow, style: context.type.titleLarge),
              const SizedBox(height: 12),
              if (feed.failed)
                LoadError(onRetry: feed.retry)
              else if (active == null)
                const Skeleton(count: 2)
              else if (active.isEmpty)
                Panel(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l.nothingActive, style: context.type.titleMedium),
                      Text(l.nothingActiveBody, style: context.type.bodySmall),
                    ],
                  ),
                )
              else
                for (final (i, c) in active.indexed)
                  Padding(
                    key: ValueKey(c.id),
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Reveal(index: 3 + i, child: ComplaintCard(c)),
                  ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Greeting over the current sky, with the sun where it is right now.
class _SkyHero extends StatelessWidget {
  const _SkyHero({required this.onRaise});

  final VoidCallback onRaise;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final app = context.watchApp;
    final now = DateTime.now();
    final sky = Sky.at(now);
    final greeting = now.hour < 12
        ? l.goodMorning
        : now.hour < 17
        ? l.goodAfternoon
        : l.goodEvening;
    final first = (app.profile?.name ?? '').trim().split(' ').first;
    return Container(
      decoration: BoxDecoration(
        gradient: sky.gradient,
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(36)),
      ),
      padding: EdgeInsets.fromLTRB(
        24,
        MediaQuery.paddingOf(context).top + 14,
        24,
        24,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ExcludeSemantics(
            child: SizedBox(
              height: 150,
              child: SunArc(
                progress: sky.progress,
                color: sky.body,
                track: Colors.white.withValues(alpha: .18),
                stroke: 3,
                sunRadius: 15,
                duration: const Duration(milliseconds: 1700),
              ),
            ),
          ),
          Text(
            l.greetingName(greeting, first),
            style: context.type.bodyLarge!.copyWith(
              color: Colors.white.withValues(alpha: .85),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            l.heroQuestion,
            style: context.type.headlineLarge!.copyWith(color: Colors.white),
          ),
          const SizedBox(height: 20),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Palette.light.sun,
              foregroundColor: Palette.light.onSun,
            ),
            onPressed: onRaise,
            child: Text(l.raise),
          ),
        ],
      ),
    );
  }
}

class _MyComplaints extends StatelessWidget {
  const _MyComplaints({required this.feed, required this.onRaise});

  final Feed feed;
  final VoidCallback onRaise;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final items = feed.items;
    final Widget body;
    if (feed.failed) {
      body = LoadError(onRetry: feed.retry);
    } else if (items == null) {
      body = const SingleChildScrollView(
        padding: EdgeInsets.all(kGutter),
        child: Skeleton(count: 4),
      );
    } else if (items.isEmpty) {
      body = Notice(
        icon: Icons.wb_sunny_outlined,
        title: l.noComplaints,
        body: l.noComplaintsBody,
        action: l.raise,
        onAction: onRaise,
      );
    } else {
      body = ListView.separated(
        padding: const EdgeInsets.fromLTRB(kGutter, 8, kGutter, 100),
        itemCount: items.length,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (_, i) => Reveal(
          key: ValueKey(items[i].id),
          index: i,
          child: ComplaintCard(items[i]),
        ),
      );
    }
    return Scaffold(
      appBar: AppBar(
        title: Text(l.tabComplaints, style: context.type.headlineLarge),
        toolbarHeight: 76,
      ),
      body: body,
      floatingActionButton: items == null || items.isEmpty
          ? null
          : FloatingActionButton.extended(
              heroTag: null,
              elevation: 2,
              backgroundColor: context.palette.sun,
              foregroundColor: context.palette.onSun,
              onPressed: onRaise,
              icon: const Icon(Icons.add_rounded),
              label: Text(
                l.raise,
                style: context.type.labelLarge!.copyWith(
                  color: context.palette.onSun,
                ),
              ),
            ),
    );
  }
}
