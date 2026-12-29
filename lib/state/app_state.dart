import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/defaults.dart';
import '../data/models.dart';
import '../data/repository.dart';

/// Session-wide state: who is signed in, their role, settings and language.
class AppState extends ChangeNotifier {
  AppState(this.repo, this._prefs, {this.version = '1.0.0'}) {
    final saved = _prefs.getString(_langKey);
    final device = WidgetsBinding.instance.platformDispatcher.locale;
    _lang = saved ?? (device.languageCode == 'hi' ? 'hi' : 'en');
    _configSub = repo.config().listen((c) {
      config = c;
      notifyListeners();
    }, onError: (Object e) => debugPrint('Settings failed: $e'));
    _authSub = repo.authChanges().listen(_onUser);
  }

  static const _langKey = 'lang';

  final Repository repo;
  final SharedPreferences _prefs;
  final String version;

  late String _lang;
  String get lang => _lang;
  Locale get locale => Locale(_lang);

  AppConfig config = defaultConfig;

  AuthUser? user;
  Profile? profile;
  bool? _admin;
  bool _authKnown = false;
  bool _profileKnown = false;
  bool sessionError = false;

  bool get isAdmin => _admin ?? false;

  /// True until we know which screen to show.
  bool get loading =>
      !_authKnown ||
      (user != null && (_admin == null || (!isAdmin && !_profileKnown)));

  late final StreamSubscription<AppConfig> _configSub;
  late final StreamSubscription<AuthUser?> _authSub;
  StreamSubscription<bool>? _adminSub;
  StreamSubscription<Profile?>? _profileSub;

  void _onUser(AuthUser? next) {
    _authKnown = true;
    if (next?.uid != user?.uid) {
      profile = null;
      _admin = null;
      _profileKnown = false;
    }
    user = next;
    _watchSession();
    notifyListeners();
  }

  void _watchSession() {
    _adminSub?.cancel();
    _profileSub?.cancel();
    _adminSub = null;
    _profileSub = null;
    sessionError = false;
    final u = user;
    if (u == null) return;
    _adminSub = repo.isAdmin(u).listen((v) {
      _admin = v;
      notifyListeners();
    }, onError: _onSessionError);
    _profileSub = repo.profile(u.uid).listen((p) {
      profile = p;
      _profileKnown = true;
      notifyListeners();
    }, onError: _onSessionError);
  }

  void _onSessionError(Object e) {
    // Signing out closes these streams with a permission error.
    if (user == null) return;
    debugPrint('Session failed: $e');
    sessionError = true;
    notifyListeners();
  }

  void retrySession() {
    _watchSession();
    notifyListeners();
  }

  Future<void> setLang(String lang) async {
    if (lang == _lang) return;
    _lang = lang;
    notifyListeners();
    await _prefs.setString(_langKey, lang);
    final u = user;
    final p = profile;
    if (u != null && p != null && p.isComplete) {
      try {
        await repo.saveProfile(u, p.copyWith(lang: lang));
      } catch (e) {
        debugPrint('Language not saved to profile: $e');
      }
    }
  }

  Future<void> signOut() async {
    // Stop listening first, so nothing reads data without permission.
    await _adminSub?.cancel();
    await _profileSub?.cancel();
    await repo.signOut();
  }

  bool get mustUpdate => isOlder(version, config.text('update', 'minVersion'));

  /// Compares versions such as 1.2.0 number by number.
  static bool isOlder(String current, String minimum) {
    List<int> parts(String v) => [
      for (final p in v.split('+').first.split('.'))
        int.tryParse(p.trim()) ?? 0,
    ];
    final a = parts(current);
    final b = parts(minimum);
    for (var i = 0; i < b.length; i++) {
      final left = i < a.length ? a[i] : 0;
      if (left != b[i]) return left < b[i];
    }
    return false;
  }

  @override
  void dispose() {
    _configSub.cancel();
    _authSub.cancel();
    _adminSub?.cancel();
    _profileSub?.cancel();
    super.dispose();
  }
}
