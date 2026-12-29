import 'package:animations/animations.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/sun_arc.dart';
import 'core/theme.dart';
import 'core/ui.dart';
import 'data/demo_repository.dart';
import 'data/repository.dart';
import 'features/admin/admin_shell.dart';
import 'features/auth/login_screen.dart';
import 'features/customer/customer_shell.dart';
import 'features/profile/profile_form.dart';
import 'l10n/app_localizations.dart';
import 'state/app_state.dart';

class SolarApp extends StatefulWidget {
  const SolarApp({
    super.key,
    required this.repo,
    required this.prefs,
    required this.version,
  });

  /// Null when Firebase hasn't been configured.
  final Repository? repo;
  final SharedPreferences prefs;
  final String version;

  @override
  State<SolarApp> createState() => _SolarAppState();
}

class _SolarAppState extends State<SolarApp> {
  final _navigator = GlobalKey<NavigatorState>();
  AppState? _state;
  String? _lastSession;

  @override
  void initState() {
    super.initState();
    if (widget.repo != null) _start(widget.repo!);
  }

  void _start(Repository repo) {
    final state = AppState(repo, widget.prefs, version: widget.version);
    state.addListener(_onState);
    setState(() => _state = state);
  }

  /// Closes any open pages when the account or role changes, so an admin page
  /// can't stay on screen after access is removed.
  void _onState() {
    final s = _state!;
    final session = '${s.user?.uid}/${s.isAdmin}';
    if (_lastSession != null && _lastSession != session) {
      _navigator.currentState?.popUntil((r) => r.isFirst);
    }
    _lastSession = session;
  }

  @override
  void dispose() {
    _state?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = _state;
    if (state == null) {
      return _material(
        null,
        Builder(
          builder: (context) => Scaffold(
            body: Notice(
              icon: Icons.link_off_rounded,
              title: context.l10n.notConnectedTitle,
              body: context.l10n.notConnectedBody,
              action: context.l10n.openDemo,
              onAction: () => _start(DemoRepository()),
            ),
          ),
        ),
      );
    }
    return ChangeNotifierProvider.value(
      value: state,
      child: Selector<AppState, Locale>(
        selector: (_, s) => s.locale,
        builder: (_, locale, _) => _material(locale, const _Gate()),
      ),
    );
  }

  Widget _material(Locale? locale, Widget home) => MaterialApp(
    navigatorKey: _navigator,
    onGenerateTitle: (context) => context.l10n.appName,
    debugShowCheckedModeBanner: false,
    theme: buildTheme(Brightness.light),
    darkTheme: buildTheme(Brightness.dark),
    locale: locale,
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    home: home,
  );
}

/// Decides which part of the app this person sees.
class _Gate extends StatelessWidget {
  const _Gate();

  @override
  Widget build(BuildContext context) {
    final app = context.watchApp;
    final (String key, Widget screen) = _pick(context, app);
    return PageTransitionSwitcher(
      duration: const Duration(milliseconds: 450),
      transitionBuilder: (child, animation, secondary) => FadeThroughTransition(
        animation: animation,
        secondaryAnimation: secondary,
        fillColor: context.palette.paper,
        child: child,
      ),
      child: KeyedSubtree(key: ValueKey(key), child: screen),
    );
  }

  (String, Widget) _pick(BuildContext context, AppState app) {
    final l = context.l10n;
    if (app.mustUpdate) {
      final message = app.config.local('update', 'message').of(app.lang);
      final url = Uri.tryParse(app.config.text('update', 'storeUrl'));
      final hasUrl = url != null && url.hasScheme;
      return (
        'update',
        Scaffold(
          body: Notice(
            icon: Icons.system_update_outlined,
            title: l.updateTitle,
            body: message.isEmpty ? l.updateBody : message,
            action: hasUrl ? l.updateNow : null,
            onAction: hasUrl ? () => openLink(context, url) : null,
          ),
        ),
      );
    }
    if (app.sessionError) {
      return ('error', Scaffold(body: LoadError(onRetry: app.retrySession)));
    }
    if (app.loading) return ('loading', const _Loading());
    if (app.user == null) return ('login', const LoginScreen());
    if (app.isAdmin) return ('admin', const AdminShell());
    if (app.config.maintenance) {
      final message = app.config.local('maintenance', 'message').of(app.lang);
      return (
        'maintenance',
        Scaffold(
          body: Notice(
            icon: Icons.build_outlined,
            title: l.maintenanceTitle,
            body: message.isEmpty ? l.maintenanceBody : message,
          ),
        ),
      );
    }
    if (!(app.profile?.isComplete ?? false)) {
      return ('setup', const ProfileFormScreen(firstTime: true));
    }
    return ('customer', const CustomerShell());
  }
}

class _Loading extends StatelessWidget {
  const _Loading();

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Center(
      child: SizedBox(
        width: 120,
        height: 74,
        child: SunArc(
          progress: .5,
          color: context.palette.sun,
          track: context.palette.line,
          stroke: 4,
          sunRadius: 9,
        ),
      ),
    ),
  );
}
