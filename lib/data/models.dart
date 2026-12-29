import 'package:flutter/foundation.dart';

/// Text stored in Firestore as `{en: "...", hi: "..."}`.
@immutable
class LocalText {
  const LocalText(this.values);

  final Map<String, String> values;

  /// Accepts a language map, or a plain string typed straight into the console.
  factory LocalText.from(Object? raw) {
    if (raw is String) return LocalText({'en': raw});
    if (raw is Map) {
      return LocalText({
        for (final e in raw.entries)
          if (e.value is String) e.key.toString(): e.value as String,
      });
    }
    return const LocalText({});
  }

  String of(String lang) {
    final exact = values[lang];
    if (exact != null && exact.trim().isNotEmpty) return exact;
    return values['en'] ?? (values.isEmpty ? '' : values.values.first);
  }

  bool get isEmpty => values.values.every((v) => v.trim().isEmpty);
}

/// The status codes are fixed because app logic depends on them. Their labels
/// and colours come from the `statuses` collection.
enum Status {
  open('open'),
  inProgress('in_progress'),
  resolved('resolved'),
  closed('closed'),
  rejected('rejected');

  const Status(this.code);
  final String code;

  static Status parse(Object? code) =>
      values.firstWhere((s) => s.code == code, orElse: () => open);

  bool get isActive => this == open || this == inProgress;

  /// What an admin may move a complaint to from here.
  List<Status> get next => switch (this) {
    open => [inProgress, resolved, rejected],
    inProgress => [resolved, open, rejected],
    resolved => [closed, inProgress],
    closed => [inProgress],
    rejected => [open],
  };
}

/// One editable entry in a list such as categories or priorities.
@immutable
class Option {
  const Option({
    required this.id,
    required this.name,
    this.icon = '',
    this.color = '',
    this.order = 0,
    this.active = true,
    this.isDefault = false,
  });

  final String id;
  final LocalText name;
  final String icon;
  final String color;
  final num order;
  final bool active;
  final bool isDefault;

  factory Option.fromMap(String id, Map<String, dynamic> m) => Option(
    id: id,
    name: LocalText.from(m['name']),
    icon: m['icon'] is String ? m['icon'] as String : '',
    color: m['color'] is String ? m['color'] as String : '',
    order: m['order'] is num ? m['order'] as num : 0,
    active: m['active'] != false,
    isDefault: m['default'] == true,
  );
}

/// Every setting that can be changed from Firestore without an app release.
@immutable
class AppConfig {
  const AppConfig({required this.lists, required this.docs});

  /// Collection name -> sorted options (hidden ones included).
  final Map<String, List<Option>> lists;

  /// `config/{name}` documents.
  final Map<String, Map<String, dynamic>> docs;

  static const listNames = [
    'categories',
    'statuses',
    'priorities',
    'timeSlots',
    'rejectionReasons',
  ];

  List<Option> active(String list) => [
    for (final o in lists[list] ?? const <Option>[])
      if (o.active) o,
  ];

  /// Looks at hidden options too, so old complaints keep their names.
  Option? find(String list, String? id) {
    for (final o in lists[list] ?? const <Option>[]) {
      if (o.id == id) return o;
    }
    return null;
  }

  String label(String list, String? id, String lang) {
    final text = find(list, id)?.name.of(lang) ?? '';
    return text.isEmpty ? (id ?? '').replaceAll('_', ' ') : text;
  }

  String text(String doc, String field) {
    final v = docs[doc]?[field];
    return v == null || v is Map || v is List ? '' : v.toString().trim();
  }

  LocalText local(String doc, String field) =>
      LocalText.from(docs[doc]?[field]);

  bool flag(String doc, String field, {bool orElse = false}) {
    final v = docs[doc]?[field];
    return v is bool ? v : orElse;
  }

  int number(String doc, String field, int orElse) {
    final v = docs[doc]?[field];
    return v is num ? v.toInt() : int.tryParse('$v') ?? orElse;
  }

  int get maxOpen => number('rules', 'maxOpenComplaints', 5);
  int get reopenDays => number('rules', 'reopenDays', 7);
  bool get canReopen => flag('features', 'reopen', orElse: true);
  bool get maintenance => flag('maintenance', 'enabled');

  AppConfig copyWith({
    Map<String, List<Option>>? lists,
    Map<String, Map<String, dynamic>>? docs,
  }) => AppConfig(lists: lists ?? this.lists, docs: docs ?? this.docs);
}

@immutable
class AuthUser {
  const AuthUser({
    required this.uid,
    required this.email,
    this.name = '',
    this.photoUrl,
  });

  final String uid;
  final String email;
  final String name;
  final String? photoUrl;
}

@immutable
class Profile {
  const Profile({
    this.name = '',
    this.phone = '',
    this.address = '',
    this.lang = 'en',
  });

  final String name;

  /// Ten digits, without the country code.
  final String phone;
  final String address;
  final String lang;

  bool get isComplete =>
      name.trim().isNotEmpty && phone.length == 10 && address.trim().isNotEmpty;

  factory Profile.fromMap(Map<String, dynamic> m) => Profile(
    name: '${m['name'] ?? ''}',
    phone: '${m['phone'] ?? ''}',
    address: '${m['address'] ?? ''}',
    lang: '${m['lang'] ?? 'en'}',
  );

  Map<String, dynamic> toMap() => {
    'name': name.trim(),
    'phone': phone,
    'address': address.trim(),
    'lang': lang,
  };

  Profile copyWith({
    String? name,
    String? phone,
    String? address,
    String? lang,
  }) => Profile(
    name: name ?? this.name,
    phone: phone ?? this.phone,
    address: address ?? this.address,
    lang: lang ?? this.lang,
  );
}

@immutable
class TimelineEvent {
  const TimelineEvent({
    required this.status,
    required this.at,
    this.note = '',
    this.byAdmin = false,
  });

  final Status status;
  final DateTime at;
  final String note;
  final bool byAdmin;
}

@immutable
class InternalNote {
  const InternalNote({
    required this.text,
    required this.author,
    required this.at,
  });

  final String text;
  final String author;
  final DateTime at;
}

@immutable
class Complaint {
  const Complaint({
    required this.id,
    required this.number,
    required this.uid,
    required this.customer,
    required this.category,
    required this.priority,
    required this.slot,
    required this.visitDate,
    required this.description,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
    required this.timeline,
    this.resolvedAt,
    this.rejectionReason,
  });

  final String id;
  final int number;
  final String uid;
  final Profile customer;
  final String category;
  final String priority;
  final String slot;
  final DateTime visitDate;
  final String description;
  final Status status;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? resolvedAt;
  final String? rejectionReason;
  final List<TimelineEvent> timeline;

  String get ticket => 'SOL-$number';

  bool reopenableAt(DateTime now, AppConfig config) {
    if (!config.canReopen || resolvedAt == null) return false;
    if (status != Status.resolved && status != Status.closed) return false;
    return now.difference(resolvedAt!) < Duration(days: config.reopenDays);
  }

  Complaint copyWith({
    Status? status,
    DateTime? updatedAt,
    DateTime? resolvedAt,
    String? rejectionReason,
    List<TimelineEvent>? timeline,
  }) => Complaint(
    id: id,
    number: number,
    uid: uid,
    customer: customer,
    category: category,
    priority: priority,
    slot: slot,
    visitDate: visitDate,
    description: description,
    createdAt: createdAt,
    status: status ?? this.status,
    updatedAt: updatedAt ?? this.updatedAt,
    resolvedAt: resolvedAt ?? this.resolvedAt,
    rejectionReason: rejectionReason ?? this.rejectionReason,
    timeline: timeline ?? this.timeline,
  );
}

@immutable
class ComplaintDraft {
  const ComplaintDraft({
    required this.category,
    required this.priority,
    required this.slot,
    required this.visitDate,
    required this.description,
  });

  final String category;
  final String priority;
  final String slot;
  final DateTime visitDate;
  final String description;
}
