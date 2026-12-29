import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

import 'defaults.dart';
import 'models.dart';
import 'repository.dart';

class FirebaseRepository implements Repository {
  final _auth = FirebaseAuth.instance;
  final _db = FirebaseFirestore.instance;
  Future<void>? _googleReady;

  static const _recentLimit = 200;

  CollectionReference<Map<String, dynamic>> get _complaints =>
      _db.collection('complaints');

  @override
  bool get isDemo => false;

  // Sign-in

  @override
  Stream<AuthUser?> authChanges() => _auth.authStateChanges().map(
    (u) => u == null
        ? null
        : AuthUser(
            uid: u.uid,
            email: (u.email ?? '').toLowerCase(),
            name: u.displayName ?? '',
            photoUrl: u.photoURL,
          ),
  );

  @override
  Future<void> signIn({bool demoAdmin = false}) async {
    try {
      if (kIsWeb) {
        await _auth.signInWithPopup(GoogleAuthProvider());
        return;
      }
      await (_googleReady ??= GoogleSignIn.instance.initialize());
      final account = await GoogleSignIn.instance.authenticate();
      await _auth.signInWithCredential(
        GoogleAuthProvider.credential(idToken: account.authentication.idToken),
      );
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled) throw SignInCancelled();
      rethrow;
    } on FirebaseAuthException catch (e) {
      if (e.code == 'popup-closed-by-user') throw SignInCancelled();
      rethrow;
    }
  }

  @override
  Future<void> signOut() async {
    if (!kIsWeb) {
      await (_googleReady ??= GoogleSignIn.instance.initialize());
      await GoogleSignIn.instance.signOut();
    }
    await _auth.signOut();
  }

  @override
  Stream<bool> isAdmin(AuthUser user) => _db
      .collection('admins')
      .doc(user.email)
      .snapshots()
      .map((d) => d.data()?['active'] == true);

  // Settings

  @override
  Stream<AppConfig> config() {
    final lists = {...defaultConfig.lists};
    final docs = {...defaultConfig.docs};
    final subs = <StreamSubscription<Object?>>[];
    late final StreamController<AppConfig> out;
    void emit() => out.add(AppConfig(lists: {...lists}, docs: {...docs}));

    out = StreamController<AppConfig>(
      onListen: () {
        for (final name in AppConfig.listNames) {
          subs.add(
            _db.collection(name).snapshots().listen((s) {
              final raw = {for (final d in s.docs) d.id: d.data()};
              // Statuses are always complete: the app logic needs all five.
              if (name == 'statuses') {
                lists[name] = sortedOptions({
                  for (final e in defaultLists[name]!.entries)
                    e.key: {...e.value, ...?raw[e.key]},
                });
              } else {
                lists[name] = raw.isEmpty
                    ? defaultConfig.lists[name]!
                    : sortedOptions(raw);
              }
              emit();
            }, onError: _logConfigError),
          );
        }
        subs.add(
          _db.collection('config').snapshots().listen((s) {
            final raw = {for (final d in s.docs) d.id: d.data()};
            docs
              ..clear()
              ..addAll({
                for (final e in defaultDocs.entries)
                  e.key: {...e.value, ...?raw[e.key]},
              });
            emit();
          }, onError: _logConfigError),
        );
      },
      onCancel: () async {
        for (final s in subs) {
          await s.cancel();
        }
      },
    );
    return out.stream;
  }

  void _logConfigError(Object e) =>
      debugPrint('Settings unavailable, using built-in ones: $e');

  @override
  Future<void> loadStarterSettings() async {
    final batch = _db.batch();
    var writes = 0;
    Future<void> addMissing(
      String collection,
      Map<String, Map<String, dynamic>> docs,
    ) async {
      final existing = await _db
          .collection(collection)
          .get(const GetOptions(source: Source.server));
      final ids = {for (final d in existing.docs) d.id};
      for (final e in docs.entries) {
        if (ids.contains(e.key)) continue;
        batch.set(_db.collection(collection).doc(e.key), e.value);
        writes++;
      }
    }

    for (final e in defaultLists.entries) {
      await addMissing(e.key, e.value);
    }
    await addMissing('config', defaultDocs);
    if (writes > 0) await batch.commit();
  }

  // Profile

  @override
  Stream<Profile?> profile(String uid) => _db
      .collection('users')
      .doc(uid)
      .snapshots()
      .map((d) => d.data() == null ? null : Profile.fromMap(d.data()!));

  @override
  Future<void> saveProfile(AuthUser user, Profile profile) =>
      _db.collection('users').doc(user.uid).set({
        ...profile.toMap(),
        'email': user.email,
        'updatedAt': FieldValue.serverTimestamp(),
      });

  // Complaints

  static DateTime _date(Object? v) =>
      v is Timestamp ? v.toDate() : DateTime.now();

  static Complaint _parse(DocumentSnapshot<Map<String, dynamic>> d) {
    // Server timestamps are null until the write lands; _date covers that.
    final m = d.data()!;
    return Complaint(
      id: d.id,
      number: (m['number'] as num?)?.toInt() ?? 0,
      uid: '${m['uid']}',
      customer: Profile.fromMap(
        Map<String, dynamic>.from(m['customer'] as Map? ?? const {}),
      ),
      category: '${m['category'] ?? ''}',
      priority: '${m['priority'] ?? ''}',
      slot: '${m['slot'] ?? ''}',
      visitDate: _date(m['visitDate']),
      description: '${m['description'] ?? ''}',
      status: Status.parse(m['status']),
      createdAt: _date(m['createdAt']),
      updatedAt: _date(m['updatedAt']),
      resolvedAt: m['resolvedAt'] is Timestamp ? _date(m['resolvedAt']) : null,
      rejectionReason: m['rejectionReason'] as String?,
      timeline: [
        for (final e in m['timeline'] as List? ?? const [])
          TimelineEvent(
            status: Status.parse(e['status']),
            at: _date(e['at']),
            note: '${e['note'] ?? ''}',
            byAdmin: e['byAdmin'] == true,
          ),
      ],
    );
  }

  static List<Complaint> _newestFirst(Iterable<Complaint> items) =>
      items.toList()..sort((a, b) => b.createdAt.compareTo(a.createdAt));

  // Sorted here rather than in the query so no composite index is needed.
  @override
  Stream<List<Complaint>> myComplaints(String uid) => _complaints
      .where('uid', isEqualTo: uid)
      .snapshots()
      .map((s) => _newestFirst(s.docs.map(_parse)));

  @override
  Stream<List<Complaint>> allComplaints() {
    List<Complaint>? active;
    List<Complaint>? recent;
    final subs = <StreamSubscription<Object?>>[];
    late final StreamController<List<Complaint>> out;
    void emit() {
      if (active == null || recent == null) return;
      out.add(
        _newestFirst(
          {
            for (final c in recent!) c.id: c,
            for (final c in active!) c.id: c,
          }.values,
        ),
      );
    }

    out = StreamController<List<Complaint>>(
      onListen: () {
        subs
          ..add(
            _complaints
                .where(
                  'status',
                  whereIn: [Status.open.code, Status.inProgress.code],
                )
                .snapshots()
                .listen((s) {
                  active = s.docs.map(_parse).toList();
                  emit();
                }, onError: out.addError),
          )
          ..add(
            _complaints
                .orderBy('updatedAt', descending: true)
                .limit(_recentLimit)
                .snapshots()
                .listen((s) {
                  recent = s.docs.map(_parse).toList();
                  emit();
                }, onError: out.addError),
          );
      },
      onCancel: () async {
        for (final s in subs) {
          await s.cancel();
        }
      },
    );
    return out.stream;
  }

  @override
  Stream<Complaint?> complaint(String id) =>
      _complaints.doc(id).snapshots().map((d) => d.exists ? _parse(d) : null);

  @override
  Future<Complaint?> findByNumber(int number) async {
    final s = await _complaints
        .where('number', isEqualTo: number)
        .limit(1)
        .get();
    return s.docs.isEmpty ? null : _parse(s.docs.first);
  }

  static Map<String, dynamic> _event(
    Status status, {
    String note = '',
    bool byAdmin = false,
  }) => {
    'status': status.code,
    // Server timestamps aren't allowed inside arrays.
    'at': Timestamp.now(),
    'note': note.trim(),
    'byAdmin': byAdmin,
  };

  @override
  Future<Complaint> createComplaint(
    AuthUser user,
    Profile profile,
    ComplaintDraft draft,
  ) async {
    final counter = _db.collection('counters').doc('complaints');
    final ref = _complaints.doc();
    // The counter and complaint are written together, so ticket numbers stay
    // unique and in order. The security rules check the same thing.
    await _db.runTransaction((tx) async {
      final snap = await tx.get(counter);
      final number = ((snap.data()?['last'] as num?)?.toInt() ?? 1000) + 1;
      tx
        ..set(counter, {'last': number, 'complaintId': ref.id})
        ..set(ref, {
          'number': number,
          'uid': user.uid,
          'customer': profile.toMap(),
          'category': draft.category,
          'priority': draft.priority,
          'slot': draft.slot,
          'visitDate': Timestamp.fromDate(draft.visitDate),
          'description': draft.description.trim(),
          'status': Status.open.code,
          'createdAt': FieldValue.serverTimestamp(),
          'updatedAt': FieldValue.serverTimestamp(),
          'timeline': [_event(Status.open)],
        });
    });
    return _parse(await ref.get());
  }

  @override
  Future<void> reopen(Complaint complaint, String note) =>
      _complaints.doc(complaint.id).update({
        'status': Status.open.code,
        'updatedAt': FieldValue.serverTimestamp(),
        'timeline': FieldValue.arrayUnion([_event(Status.open, note: note)]),
      });

  @override
  Future<void> setStatus(
    Complaint complaint,
    Status status, {
    String note = '',
    String? rejectionReason,
  }) => _complaints.doc(complaint.id).update({
    'status': status.code,
    'updatedAt': FieldValue.serverTimestamp(),
    if (status == Status.resolved) 'resolvedAt': FieldValue.serverTimestamp(),
    'rejectionReason': ?rejectionReason,
    'timeline': FieldValue.arrayUnion([
      _event(status, note: note, byAdmin: true),
    ]),
  });

  CollectionReference<Map<String, dynamic>> _notes(String id) =>
      _complaints.doc(id).collection('notes');

  @override
  Stream<List<InternalNote>> notes(String complaintId) => _notes(complaintId)
      .orderBy('at', descending: true)
      .snapshots()
      .map(
        (s) => [
          for (final d in s.docs)
            InternalNote(
              text: '${d.data()['text'] ?? ''}',
              author: '${d.data()['author'] ?? ''}',
              at: _date(d.data()['at']),
            ),
        ],
      );

  @override
  Future<void> addNote(String complaintId, String text, String author) =>
      _notes(complaintId).add({
        'text': text.trim(),
        'author': author,
        'at': FieldValue.serverTimestamp(),
      });
}
