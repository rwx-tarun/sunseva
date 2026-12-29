import 'dart:async';

import 'defaults.dart';
import 'models.dart';
import 'repository.dart';

/// Sample data held in memory, for trying the app without Firebase.
class DemoRepository implements Repository {
  DemoRepository({DateTime? now}) {
    _seed(now ?? DateTime.now());
  }

  static const _customer = AuthUser(
    uid: 'demo-customer',
    email: 'customer@example.com',
    name: 'Asha Verma',
  );
  static const _admin = AuthUser(
    uid: 'demo-admin',
    email: 'admin@example.com',
    name: 'Demo Admin',
  );

  final _changes = StreamController<void>.broadcast();
  AuthUser? _user;
  final Map<String, Profile> _profiles = {
    'demo-customer': const Profile(
      name: 'Asha Verma',
      phone: '9000000001',
      address: '14 Lake View Road, Jaipur',
    ),
  };
  final List<Complaint> _complaints = [];
  final Map<String, List<InternalNote>> _notes = {};
  int _next = 1031;

  @override
  bool get isDemo => true;

  Stream<T> _watch<T>(T Function() read) async* {
    yield read();
    await for (final _ in _changes.stream) {
      yield read();
    }
  }

  Future<void> _latency() =>
      Future<void>.delayed(const Duration(milliseconds: 450));

  @override
  Stream<AuthUser?> authChanges() => _watch(() => _user).distinct();

  @override
  Future<void> signIn({bool demoAdmin = false}) async {
    await _latency();
    _user = demoAdmin ? _admin : _customer;
    _changes.add(null);
  }

  @override
  Future<void> signOut() async {
    _user = null;
    _changes.add(null);
  }

  @override
  Stream<bool> isAdmin(AuthUser user) => Stream.value(user.uid == _admin.uid);

  @override
  Stream<AppConfig> config() => Stream.value(
    defaultConfig.copyWith(
      docs: {
        ...defaultDocs,
        'banner': {
          'enabled': true,
          'title': {
            'en': 'Dusty week ahead',
            'hi': 'इस हफ्ते धूल ज़्यादा रहेगी',
          },
          'message': {
            'en': 'A quick rinse in the early morning keeps output up.',
            'hi': 'सुबह-सुबह पैनल धोने से बिजली उत्पादन बना रहता है।',
          },
        },
      },
    ),
  );

  @override
  Future<void> loadStarterSettings() => _latency();

  @override
  Stream<Profile?> profile(String uid) => _watch(() => _profiles[uid]);

  @override
  Future<void> saveProfile(AuthUser user, Profile profile) async {
    await _latency();
    _profiles[user.uid] = profile;
    _changes.add(null);
  }

  List<Complaint> _sorted(Iterable<Complaint> items) =>
      items.toList()..sort((a, b) => b.createdAt.compareTo(a.createdAt));

  @override
  Stream<List<Complaint>> myComplaints(String uid) =>
      _watch(() => _sorted(_complaints.where((c) => c.uid == uid)));

  @override
  Stream<List<Complaint>> allComplaints() => _watch(() => _sorted(_complaints));

  Complaint? _byId(String id) {
    for (final c in _complaints) {
      if (c.id == id) return c;
    }
    return null;
  }

  @override
  Stream<Complaint?> complaint(String id) => _watch(() => _byId(id));

  @override
  Future<Complaint?> findByNumber(int number) async {
    for (final c in _complaints) {
      if (c.number == number) return c;
    }
    return null;
  }

  @override
  Future<Complaint> createComplaint(
    AuthUser user,
    Profile profile,
    ComplaintDraft draft,
  ) async {
    await _latency();
    final now = DateTime.now();
    final c = Complaint(
      id: 'c$_next',
      number: _next++,
      uid: user.uid,
      customer: profile,
      category: draft.category,
      priority: draft.priority,
      slot: draft.slot,
      visitDate: draft.visitDate,
      description: draft.description,
      status: Status.open,
      createdAt: now,
      updatedAt: now,
      timeline: [TimelineEvent(status: Status.open, at: now)],
    );
    _complaints.add(c);
    _changes.add(null);
    return c;
  }

  Future<void> _move(
    Complaint c,
    Status status,
    String note,
    bool byAdmin, [
    String? reason,
  ]) async {
    await _latency();
    final now = DateTime.now();
    final i = _complaints.indexWhere((x) => x.id == c.id);
    _complaints[i] = _complaints[i].copyWith(
      status: status,
      updatedAt: now,
      resolvedAt: status == Status.resolved ? now : null,
      rejectionReason: reason,
      timeline: [
        ..._complaints[i].timeline,
        TimelineEvent(status: status, at: now, note: note, byAdmin: byAdmin),
      ],
    );
    _changes.add(null);
  }

  @override
  Future<void> reopen(Complaint complaint, String note) =>
      _move(complaint, Status.open, note, false);

  @override
  Future<void> setStatus(
    Complaint complaint,
    Status status, {
    String note = '',
    String? rejectionReason,
  }) => _move(complaint, status, note, true, rejectionReason);

  @override
  Stream<List<InternalNote>> notes(String complaintId) =>
      _watch(() => List.of(_notes[complaintId] ?? const []));

  @override
  Future<void> addNote(String complaintId, String text, String author) async {
    await _latency();
    _notes
        .putIfAbsent(complaintId, () => [])
        .insert(
          0,
          InternalNote(text: text, author: author, at: DateTime.now()),
        );
    _changes.add(null);
  }

  void _seed(DateTime now) {
    const others = [
      Profile(
        name: 'Imran Sheikh',
        phone: '9000000002',
        address: '7 Station Road, Ajmer',
        lang: 'hi',
      ),
      Profile(
        name: 'Meera Nair',
        phone: '9000000003',
        address: '22 Hill Street, Udaipur',
      ),
      Profile(
        name: 'Karan Gill',
        phone: '9000000004',
        address: 'Plot 9, Industrial Area, Kota',
      ),
    ];
    void add(
      int number,
      Profile who,
      String uid,
      String category,
      String priority,
      String text,
      Duration age,
      List<(Status, Duration, String)> steps, {
      String? reason,
    }) {
      final created = now.subtract(age);
      final events = [
        TimelineEvent(status: Status.open, at: created),
        for (final (status, after, note) in steps)
          TimelineEvent(
            status: status,
            at: created.add(after),
            note: note,
            byAdmin: true,
          ),
      ];
      DateTime? resolved;
      for (final e in events) {
        if (e.status == Status.resolved) resolved = e.at;
      }
      _complaints.add(
        Complaint(
          id: 'c$number',
          number: number,
          uid: uid,
          customer: who,
          category: category,
          priority: priority,
          slot: 'morning',
          visitDate: created.add(const Duration(days: 1)),
          description: text,
          status: events.last.status,
          createdAt: created,
          updatedAt: events.last.at,
          resolvedAt: resolved,
          rejectionReason: reason,
          timeline: events,
        ),
      );
    }

    final asha = _profiles['demo-customer']!;
    add(
      1030,
      others[0],
      'demo-2',
      'wiring',
      'high',
      'छत पर वायर से चिंगारी निकल रही है।',
      const Duration(minutes: 38),
      [],
    );
    add(
      1029,
      asha,
      'demo-customer',
      'inverter_fault',
      'high',
      'Inverter shows a red light and beeps every few minutes since morning.',
      const Duration(hours: 20),
      [
        (
          Status.inProgress,
          const Duration(hours: 2),
          'Engineer visit is booked for tomorrow morning.',
        ),
      ],
    );
    add(
      1028,
      others[1],
      'demo-3',
      'low_generation',
      'medium',
      'Generation has dropped by about half compared to last month.',
      const Duration(days: 1, hours: 4),
      [],
    );
    add(
      1027,
      others[2],
      'demo-4',
      'battery',
      'medium',
      'Backup lasts only 40 minutes now.',
      const Duration(days: 2),
      [
        (Status.inProgress, const Duration(hours: 5), ''),
        (
          Status.resolved,
          const Duration(days: 1, hours: 23),
          'Replaced two weak cells.',
        ),
      ],
    );
    add(
      1021,
      asha,
      'demo-customer',
      'cleaning',
      'low',
      'Panels are covered in dust, please arrange a cleaning.',
      const Duration(days: 5),
      [
        (Status.inProgress, const Duration(hours: 8), ''),
        (
          Status.resolved,
          const Duration(days: 2),
          'Panels cleaned and output checked.',
        ),
      ],
    );
    add(
      1014,
      others[1],
      'demo-3',
      'panel_damage',
      'medium',
      'One panel has a crack in the corner.',
      const Duration(days: 9),
      [(Status.rejected, const Duration(days: 1), '')],
      reason: 'out_of_warranty',
    );
    _notes['c1029'] = [
      InternalNote(
        text: 'Carry a spare fuse kit.',
        author: 'Demo Admin',
        at: now.subtract(const Duration(hours: 3)),
      ),
    ];
  }
}
