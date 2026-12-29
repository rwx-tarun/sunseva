import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';

import 'models.dart';
import 'repository.dart';

/// Prints every call to [_inner] with its response, time taken and errors.
///
/// Only used in debug builds: the logs contain customer details.
class LoggingRepository implements Repository {
  LoggingRepository(this._inner, {this.log = _print});

  final Repository _inner;
  final void Function(String line) log;

  /// Long lists print this many items, then a count of the rest.
  static const _maxItems = 3;

  static const _json = JsonEncoder.withIndent('  ', _encode);

  static void _print(String line) => debugPrint(line);

  static Object? _encode(Object? o) => switch (o) {
    DateTime() => o.toIso8601String(),
    Status() => o.code,
    Profile() => o.toMap(),
    AuthUser() => {'uid': o.uid, 'email': o.email, 'name': o.name},
    Complaint() => {
      'id': o.id,
      'ticket': o.ticket,
      'status': o.status,
      'category': o.category,
      'priority': o.priority,
      'slot': o.slot,
      'visitDate': o.visitDate,
      'description': o.description,
      'uid': o.uid,
      'customer': o.customer,
      'createdAt': o.createdAt,
      'updatedAt': o.updatedAt,
      'resolvedAt': ?o.resolvedAt,
      'rejectionReason': ?o.rejectionReason,
      'timeline': o.timeline,
    },
    ComplaintDraft() => {
      'category': o.category,
      'priority': o.priority,
      'slot': o.slot,
      'visitDate': o.visitDate,
      'description': o.description,
    },
    TimelineEvent() => {
      'status': o.status,
      'at': o.at,
      'note': o.note,
      'byAdmin': o.byAdmin,
    },
    InternalNote() => {'text': o.text, 'author': o.author, 'at': o.at},
    AppConfig() => {
      for (final e in o.lists.entries)
        e.key: [for (final option in e.value) option.id].join(', '),
      ...o.docs,
    },
    _ => '$o',
  };

  void _box(String title, [Object? body]) {
    log('┌─ $title');
    if (body != null) {
      final items = body is List ? body.take(_maxItems).toList() : body;
      for (final line in _json.convert(items).split('\n')) {
        log('│ $line');
      }
      if (body is List && body.length > _maxItems) {
        log('│ … ${body.length - _maxItems} more');
      }
    }
    log('└─');
  }

  void _response(String name, Stopwatch time, Object? data) {
    final count = data is List ? ' · ${data.length} items' : '';
    _box('✅ $name · ${time.elapsedMilliseconds} ms$count', data);
  }

  void _error(String name, Stopwatch time, Object error) =>
      _box('❌ $name · ${time.elapsedMilliseconds} ms', '$error');

  Future<T> _call<T>(
    String name,
    Future<T> Function() run, [
    Object? request,
  ]) async {
    _box('🚀 $name', request);
    final time = Stopwatch()..start();
    try {
      final result = await run();
      _response(name, time, result);
      return result;
    } on SignInCancelled {
      _box('🚫 $name · cancelled');
      rethrow;
    } catch (e) {
      _error(name, time, e);
      rethrow;
    }
  }

  /// Live data: the first response shows how long loading took, later ones are
  /// changes pushed by the server.
  ///
  /// Turn off [showUpdates] for large data: Android drops log lines when an
  /// app prints too many at once.
  Stream<T> _live<T>(String name, Stream<T> source, {bool showUpdates = true}) {
    _box('📡 LISTEN $name');
    final time = Stopwatch()..start();
    var first = true;
    return source.transform(
      StreamTransformer.fromHandlers(
        handleData: (data, sink) {
          if (first) {
            _response(name, time, data);
          } else {
            final count = data is List ? ' · ${data.length} items' : '';
            _box('🔄 $name · updated$count', showUpdates ? data : null);
          }
          first = false;
          sink.add(data);
        },
        handleError: (e, stack, sink) {
          _error(name, time, e);
          sink.addError(e, stack);
        },
      ),
    );
  }

  @override
  bool get isDemo => _inner.isDemo;

  @override
  Stream<AuthUser?> authChanges() => _live('auth', _inner.authChanges());

  @override
  Future<void> signIn({bool demoAdmin = false}) =>
      _call('SIGN IN', () => _inner.signIn(demoAdmin: demoAdmin));

  @override
  Future<void> signOut() => _call('SIGN OUT', _inner.signOut);

  @override
  Stream<bool> isAdmin(AuthUser user) =>
      _live('admins/${user.email}', _inner.isAdmin(user));

  @override
  Stream<AppConfig> config() =>
      _live('settings', _inner.config(), showUpdates: false);

  @override
  Future<void> loadStarterSettings() =>
      _call('WRITE starter settings', _inner.loadStarterSettings);

  @override
  Stream<Profile?> profile(String uid) =>
      _live('users/$uid', _inner.profile(uid));

  @override
  Future<void> saveProfile(AuthUser user, Profile profile) => _call(
    'SET users/${user.uid}',
    () => _inner.saveProfile(user, profile),
    profile,
  );

  @override
  Stream<List<Complaint>> myComplaints(String uid) =>
      _live('complaints (uid = $uid)', _inner.myComplaints(uid));

  @override
  Stream<List<Complaint>> allComplaints() =>
      _live('complaints (all)', _inner.allComplaints());

  @override
  Stream<Complaint?> complaint(String id) =>
      _live('complaints/$id', _inner.complaint(id));

  @override
  Future<Complaint?> findByNumber(int number) => _call(
    'GET complaints (number = $number)',
    () => _inner.findByNumber(number),
  );

  @override
  Future<Complaint> createComplaint(
    AuthUser user,
    Profile profile,
    ComplaintDraft draft,
  ) => _call(
    'CREATE complaint',
    () => _inner.createComplaint(user, profile, draft),
    {'uid': user.uid, 'customer': profile, 'draft': draft},
  );

  @override
  Future<void> reopen(Complaint complaint, String note) => _call(
    'UPDATE complaints/${complaint.id} (reopen)',
    () => _inner.reopen(complaint, note),
    {'note': note},
  );

  @override
  Future<void> setStatus(
    Complaint complaint,
    Status status, {
    String note = '',
    String? rejectionReason,
  }) => _call(
    'UPDATE complaints/${complaint.id} (status)',
    () => _inner.setStatus(
      complaint,
      status,
      note: note,
      rejectionReason: rejectionReason,
    ),
    {'status': status, 'note': note, 'rejectionReason': ?rejectionReason},
  );

  @override
  Stream<List<InternalNote>> notes(String complaintId) =>
      _live('complaints/$complaintId/notes', _inner.notes(complaintId));

  @override
  Future<void> addNote(String complaintId, String text, String author) => _call(
    'ADD complaints/$complaintId/notes',
    () => _inner.addNote(complaintId, text, author),
    {'text': text, 'author': author},
  );
}
