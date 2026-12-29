import 'models.dart';

/// Built-in settings. Used until Firestore answers, whenever something is
/// missing there, and as the starter content an admin can load into it.
const Map<String, Map<String, Map<String, dynamic>>> defaultLists = {
  'categories': {
    'low_generation': {
      'name': {'en': 'Low or no power', 'hi': 'कम या बिजली नहीं'},
      'icon': 'power',
      'order': 1,
      'active': true,
    },
    'inverter_fault': {
      'name': {'en': 'Inverter fault', 'hi': 'इन्वर्टर खराबी'},
      'icon': 'inverter',
      'order': 2,
      'active': true,
    },
    'panel_damage': {
      'name': {'en': 'Panel damage', 'hi': 'पैनल टूटा या खराब'},
      'icon': 'panel',
      'order': 3,
      'active': true,
    },
    'wiring': {
      'name': {'en': 'Wiring issue', 'hi': 'वायरिंग की समस्या'},
      'icon': 'wiring',
      'order': 4,
      'active': true,
    },
    'battery': {
      'name': {'en': 'Battery problem', 'hi': 'बैटरी की समस्या'},
      'icon': 'battery',
      'order': 5,
      'active': true,
    },
    'meter': {
      'name': {'en': 'Meter or net metering', 'hi': 'मीटर या नेट मीटरिंग'},
      'icon': 'meter',
      'order': 6,
      'active': true,
    },
    'cleaning': {
      'name': {'en': 'Panel cleaning', 'hi': 'पैनल की सफाई'},
      'icon': 'cleaning',
      'order': 7,
      'active': true,
    },
    'billing': {
      'name': {'en': 'Billing or subsidy', 'hi': 'बिल या सब्सिडी'},
      'icon': 'billing',
      'order': 8,
      'active': true,
    },
    'other': {
      'name': {'en': 'Something else', 'hi': 'कुछ और'},
      'icon': 'other',
      'order': 9,
      'active': true,
    },
  },
  'statuses': {
    'open': {
      'name': {'en': 'Open', 'hi': 'दर्ज'},
      'color': '#C77700',
      'order': 1,
    },
    'in_progress': {
      'name': {'en': 'In progress', 'hi': 'काम जारी'},
      'color': '#2F6FDE',
      'order': 2,
    },
    'resolved': {
      'name': {'en': 'Resolved', 'hi': 'हल हो गई'},
      'color': '#1C8A5B',
      'order': 3,
    },
    'closed': {
      'name': {'en': 'Closed', 'hi': 'बंद'},
      'color': '#64757A',
      'order': 4,
    },
    'rejected': {
      'name': {'en': 'Rejected', 'hi': 'अस्वीकृत'},
      'color': '#C8443B',
      'order': 5,
    },
  },
  'priorities': {
    'low': {
      'name': {'en': 'Low', 'hi': 'कम'},
      'color': '#64757A',
      'order': 1,
      'active': true,
    },
    'medium': {
      'name': {'en': 'Medium', 'hi': 'मध्यम'},
      'color': '#C77700',
      'order': 2,
      'active': true,
      'default': true,
    },
    'high': {
      'name': {'en': 'High', 'hi': 'ज़्यादा'},
      'color': '#C8443B',
      'order': 3,
      'active': true,
    },
  },
  'timeSlots': {
    'morning': {
      'name': {'en': 'Morning, 9 to 12', 'hi': 'सुबह, 9 से 12'},
      'order': 1,
      'active': true,
    },
    'afternoon': {
      'name': {'en': 'Afternoon, 12 to 4', 'hi': 'दोपहर, 12 से 4'},
      'order': 2,
      'active': true,
    },
    'evening': {
      'name': {'en': 'Evening, 4 to 7', 'hi': 'शाम, 4 से 7'},
      'order': 3,
      'active': true,
    },
  },
  'rejectionReasons': {
    'out_of_warranty': {
      'name': {'en': 'Out of warranty', 'hi': 'वारंटी समाप्त'},
      'order': 1,
      'active': true,
    },
    'duplicate': {
      'name': {'en': 'Already reported', 'hi': 'पहले से दर्ज है'},
      'order': 2,
      'active': true,
    },
    'area_not_served': {
      'name': {
        'en': 'We don’t serve this area',
        'hi': 'इस इलाके में सेवा उपलब्ध नहीं',
      },
      'order': 3,
      'active': true,
    },
    'not_our_installation': {
      'name': {'en': 'Not installed by us', 'hi': 'यह सिस्टम हमने नहीं लगाया'},
      'order': 4,
      'active': true,
    },
  },
};

const Map<String, Map<String, dynamic>> defaultDocs = {
  'whatsapp': {
    'template': {
      'en': 'Hello {name}, about your complaint {ticket} ({category}): ',
      'hi': 'नमस्ते {name}, आपकी शिकायत {ticket} ({category}) के बारे में: ',
    },
  },
  'banner': {
    'enabled': false,
    'title': {'en': '', 'hi': ''},
    'message': {'en': '', 'hi': ''},
  },
  'rules': {'maxOpenComplaints': 5, 'reopenDays': 7},
  'features': {'reopen': true},
  'update': {
    'minVersion': '1.0.0',
    'message': {'en': '', 'hi': ''},
    'storeUrl': '',
  },
  'maintenance': {
    'enabled': false,
    'message': {'en': '', 'hi': ''},
  },
  'legal': {'privacyUrl': '', 'termsUrl': ''},
};

List<Option> sortedOptions(Map<String, Map<String, dynamic>> raw) =>
    [for (final e in raw.entries) Option.fromMap(e.key, e.value)]
      ..sort((a, b) => a.order.compareTo(b.order));

final AppConfig defaultConfig = AppConfig(
  lists: {for (final e in defaultLists.entries) e.key: sortedOptions(e.value)},
  docs: defaultDocs,
);
