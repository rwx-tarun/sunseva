import 'package:animations/animations.dart';
import 'package:flutter/material.dart';

import '../../core/motion.dart';
import '../../core/sun_arc.dart';
import '../../core/theme.dart';
import '../../core/ui.dart';
import '../../data/models.dart';
import 'complaint_screen.dart';

/// List card that grows into the full complaint when tapped.
class ComplaintCard extends StatelessWidget {
  const ComplaintCard(this.complaint, {super.key, this.showCustomer = false});

  final Complaint complaint;
  final bool showCustomer;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return OpenContainer<void>(
      tappable: false,
      transitionType: ContainerTransitionType.fadeThrough,
      transitionDuration: reduceMotion(context)
          ? Duration.zero
          : const Duration(milliseconds: 480),
      closedElevation: 0,
      openElevation: 0,
      closedColor: p.surface,
      openColor: p.paper,
      middleColor: p.paper,
      closedShape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(kCardRadius),
        side: BorderSide(color: p.line),
      ),
      openBuilder: (_, _) => ComplaintScreen(initial: complaint),
      closedBuilder: (context, open) => Pressable(
        onTap: open,
        child: _CardBody(complaint, showCustomer: showCustomer),
      ),
    );
  }
}

class _CardBody extends StatelessWidget {
  const _CardBody(this.c, {required this.showCustomer});

  final Complaint c;
  final bool showCustomer;

  @override
  Widget build(BuildContext context) {
    final app = context.watchApp;
    final category = app.config.find('categories', c.category);
    final title = app.config.label('categories', c.category, app.lang);
    final urgent = c.priority == 'high' && c.status.isActive;
    return Padding(
      padding: const EdgeInsets.all(18),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      categoryIcon(category?.icon),
                      size: 20,
                      color: context.palette.muted,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: context.type.titleMedium,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  showCustomer
                      ? '${c.customer.name}, ${c.customer.address}'
                      : c.description,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.type.bodySmall,
                ),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 10,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    StatusTag(c.status),
                    if (showCustomer && urgent)
                      Text(
                        app.config.label('priorities', c.priority, app.lang),
                        style: context.type.labelSmall!.copyWith(
                          color: hexColor(
                            context,
                            app.config.find('priorities', c.priority)?.color,
                          ),
                        ),
                      ),
                    Text(
                      '${c.ticket}  ${relativeTime(context, c.updatedAt)}',
                      style: context.type.labelSmall,
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          ExcludeSemantics(
            child: StatusArc(
              status: c.status,
              color: statusColor(context, c.status),
            ),
          ),
        ],
      ),
    );
  }
}

/// What a tab knows about its live list.
class Feed {
  const Feed({this.items, this.failed = false, required this.retry});

  final List<Complaint>? items;
  final bool failed;
  final VoidCallback retry;
}

/// Subscribes once and hands the list to every tab.
class FeedBuilder extends StatefulWidget {
  const FeedBuilder({super.key, required this.source, required this.builder});

  final Stream<List<Complaint>> Function() source;
  final Widget Function(BuildContext, Feed) builder;

  @override
  State<FeedBuilder> createState() => _FeedBuilderState();
}

class _FeedBuilderState extends State<FeedBuilder> {
  late Stream<List<Complaint>> _stream = widget.source();

  void _retry() => setState(() => _stream = widget.source());

  @override
  Widget build(BuildContext context) => StreamBuilder(
    stream: _stream,
    builder: (context, snap) {
      if (snap.hasError) debugPrint('Complaints failed: ${snap.error}');
      return widget.builder(
        context,
        Feed(items: snap.data, failed: snap.hasError, retry: _retry),
      );
    },
  );
}
