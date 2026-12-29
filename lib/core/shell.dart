import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'motion.dart';
import 'theme.dart';

/// Bottom-tab scaffold. Tabs keep their scroll position and fade in.
class TabShell extends StatefulWidget {
  const TabShell({
    super.key,
    required this.index,
    required this.onChanged,
    required this.tabs,
    required this.children,
  });

  final int index;
  final ValueChanged<int> onChanged;
  final List<(IconData, IconData, String)> tabs;
  final List<Widget> children;

  @override
  State<TabShell> createState() => _TabShellState();
}

class _TabShellState extends State<TabShell>
    with SingleTickerProviderStateMixin {
  late final _fade = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 300),
    value: 1,
  );

  @override
  void didUpdateWidget(TabShell old) {
    super.didUpdateWidget(old);
    if (old.index != widget.index && !reduceMotion(context)) {
      _fade.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _fade.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: widget.index == 0,
    onPopInvokedWithResult: (popped, _) {
      if (!popped) widget.onChanged(0);
    },
    child: AnnotatedRegion<SystemUiOverlayStyle>(
      value: overlayFor(Theme.of(context).brightness),
      child: Scaffold(
        body: FadeTransition(
          opacity: CurvedAnimation(parent: _fade, curve: Curves.easeOut),
          child: ScaleTransition(
            scale: Tween(
              begin: .985,
              end: 1.0,
            ).animate(CurvedAnimation(parent: _fade, curve: kEase)),
            child: IndexedStack(index: widget.index, children: widget.children),
          ),
        ),
        bottomNavigationBar: DecoratedBox(
          decoration: BoxDecoration(
            border: Border(top: BorderSide(color: context.palette.line)),
          ),
          child: NavigationBar(
            selectedIndex: widget.index,
            onDestinationSelected: widget.onChanged,
            destinations: [
              for (final (icon, selected, label) in widget.tabs)
                NavigationDestination(
                  icon: Icon(icon),
                  selectedIcon: Icon(selected),
                  label: label,
                ),
            ],
          ),
        ),
      ),
    ),
  );
}
