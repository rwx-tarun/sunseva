import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_hi.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('hi'),
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'SunSeva'**
  String get appName;

  /// No description provided for @loginTitle.
  ///
  /// In en, this message translates to:
  /// **'Solar trouble?\nWe’ll sort it.'**
  String get loginTitle;

  /// No description provided for @loginBody.
  ///
  /// In en, this message translates to:
  /// **'Report a problem in a minute and follow it until it’s fixed.'**
  String get loginBody;

  /// No description provided for @continueGoogle.
  ///
  /// In en, this message translates to:
  /// **'Continue with Google'**
  String get continueGoogle;

  /// No description provided for @demoCustomer.
  ///
  /// In en, this message translates to:
  /// **'Try as customer'**
  String get demoCustomer;

  /// No description provided for @demoAdmin.
  ///
  /// In en, this message translates to:
  /// **'Try as admin'**
  String get demoAdmin;

  /// No description provided for @demoNote.
  ///
  /// In en, this message translates to:
  /// **'Demo with sample data. Nothing is saved.'**
  String get demoNote;

  /// No description provided for @signInFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t sign in. Check your internet and try again.'**
  String get signInFailed;

  /// No description provided for @privacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
  String get privacy;

  /// No description provided for @terms.
  ///
  /// In en, this message translates to:
  /// **'Terms'**
  String get terms;

  /// No description provided for @setupTitle.
  ///
  /// In en, this message translates to:
  /// **'A few details first'**
  String get setupTitle;

  /// No description provided for @setupBody.
  ///
  /// In en, this message translates to:
  /// **'We use these to call you and find your home.'**
  String get setupBody;

  /// No description provided for @name.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get name;

  /// No description provided for @phone.
  ///
  /// In en, this message translates to:
  /// **'Mobile number'**
  String get phone;

  /// No description provided for @address.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get address;

  /// No description provided for @nameError.
  ///
  /// In en, this message translates to:
  /// **'Enter your name'**
  String get nameError;

  /// No description provided for @phoneError.
  ///
  /// In en, this message translates to:
  /// **'Enter a 10-digit mobile number'**
  String get phoneError;

  /// No description provided for @addressError.
  ///
  /// In en, this message translates to:
  /// **'Enter your address'**
  String get addressError;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @saved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get saved;

  /// No description provided for @saveFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t save. Check your internet and try again.'**
  String get saveFailed;

  /// No description provided for @goodMorning.
  ///
  /// In en, this message translates to:
  /// **'Good morning'**
  String get goodMorning;

  /// No description provided for @goodAfternoon.
  ///
  /// In en, this message translates to:
  /// **'Good afternoon'**
  String get goodAfternoon;

  /// No description provided for @goodEvening.
  ///
  /// In en, this message translates to:
  /// **'Good evening'**
  String get goodEvening;

  /// No description provided for @heroQuestion.
  ///
  /// In en, this message translates to:
  /// **'Is your solar working well?'**
  String get heroQuestion;

  /// No description provided for @raise.
  ///
  /// In en, this message translates to:
  /// **'Raise a complaint'**
  String get raise;

  /// No description provided for @tabHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get tabHome;

  /// No description provided for @tabComplaints.
  ///
  /// In en, this message translates to:
  /// **'Complaints'**
  String get tabComplaints;

  /// No description provided for @tabProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get tabProfile;

  /// No description provided for @tabOverview.
  ///
  /// In en, this message translates to:
  /// **'Overview'**
  String get tabOverview;

  /// No description provided for @activeNow.
  ///
  /// In en, this message translates to:
  /// **'Being looked into'**
  String get activeNow;

  /// No description provided for @nothingActive.
  ///
  /// In en, this message translates to:
  /// **'Nothing pending'**
  String get nothingActive;

  /// No description provided for @nothingActiveBody.
  ///
  /// In en, this message translates to:
  /// **'Complaints you raise will show their progress here.'**
  String get nothingActiveBody;

  /// No description provided for @call.
  ///
  /// In en, this message translates to:
  /// **'Call'**
  String get call;

  /// No description provided for @whatsapp.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp'**
  String get whatsapp;

  /// No description provided for @directions.
  ///
  /// In en, this message translates to:
  /// **'Map'**
  String get directions;

  /// No description provided for @cantOpen.
  ///
  /// In en, this message translates to:
  /// **'No app on this phone can open that.'**
  String get cantOpen;

  /// No description provided for @noComplaints.
  ///
  /// In en, this message translates to:
  /// **'No complaints yet'**
  String get noComplaints;

  /// No description provided for @noComplaintsBody.
  ///
  /// In en, this message translates to:
  /// **'If something isn’t right with your system, tell us here.'**
  String get noComplaintsBody;

  /// No description provided for @loadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t load this'**
  String get loadFailed;

  /// No description provided for @loadFailedBody.
  ///
  /// In en, this message translates to:
  /// **'Check your internet, then try again.'**
  String get loadFailedBody;

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get tryAgain;

  /// No description provided for @stepProblem.
  ///
  /// In en, this message translates to:
  /// **'What’s wrong?'**
  String get stepProblem;

  /// No description provided for @stepDetails.
  ///
  /// In en, this message translates to:
  /// **'Tell us more'**
  String get stepDetails;

  /// No description provided for @stepVisit.
  ///
  /// In en, this message translates to:
  /// **'When can we visit?'**
  String get stepVisit;

  /// No description provided for @describe.
  ///
  /// In en, this message translates to:
  /// **'Describe the problem'**
  String get describe;

  /// No description provided for @describeHint.
  ///
  /// In en, this message translates to:
  /// **'What do you see, and since when?'**
  String get describeHint;

  /// No description provided for @describeError.
  ///
  /// In en, this message translates to:
  /// **'Write at least a few words'**
  String get describeError;

  /// No description provided for @howUrgent.
  ///
  /// In en, this message translates to:
  /// **'How urgent is it?'**
  String get howUrgent;

  /// No description provided for @pickDay.
  ///
  /// In en, this message translates to:
  /// **'Day'**
  String get pickDay;

  /// No description provided for @pickTime.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get pickTime;

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @tomorrow.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow'**
  String get tomorrow;

  /// No description provided for @visitAt.
  ///
  /// In en, this message translates to:
  /// **'We’ll visit at'**
  String get visitAt;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @submit.
  ///
  /// In en, this message translates to:
  /// **'Submit complaint'**
  String get submit;

  /// No description provided for @submitFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t send your complaint. Check your internet and try again.'**
  String get submitFailed;

  /// No description provided for @limitTitle.
  ///
  /// In en, this message translates to:
  /// **'You’ve reached the limit'**
  String get limitTitle;

  /// No description provided for @sentTitle.
  ///
  /// In en, this message translates to:
  /// **'Complaint sent'**
  String get sentTitle;

  /// No description provided for @sentBody.
  ///
  /// In en, this message translates to:
  /// **'Your ticket number is'**
  String get sentBody;

  /// No description provided for @viewComplaint.
  ///
  /// In en, this message translates to:
  /// **'View complaint'**
  String get viewComplaint;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @discardTitle.
  ///
  /// In en, this message translates to:
  /// **'Discard this complaint?'**
  String get discardTitle;

  /// No description provided for @discardBody.
  ///
  /// In en, this message translates to:
  /// **'What you’ve written will be lost.'**
  String get discardBody;

  /// No description provided for @discard.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get discard;

  /// No description provided for @keepWriting.
  ///
  /// In en, this message translates to:
  /// **'Keep writing'**
  String get keepWriting;

  /// No description provided for @progress.
  ///
  /// In en, this message translates to:
  /// **'Progress'**
  String get progress;

  /// No description provided for @visit.
  ///
  /// In en, this message translates to:
  /// **'Preferred visit'**
  String get visit;

  /// No description provided for @priority.
  ///
  /// In en, this message translates to:
  /// **'Priority'**
  String get priority;

  /// No description provided for @raisedOn.
  ///
  /// In en, this message translates to:
  /// **'Raised'**
  String get raisedOn;

  /// No description provided for @customer.
  ///
  /// In en, this message translates to:
  /// **'Customer'**
  String get customer;

  /// No description provided for @reopen.
  ///
  /// In en, this message translates to:
  /// **'Reopen complaint'**
  String get reopen;

  /// No description provided for @reopenHint.
  ///
  /// In en, this message translates to:
  /// **'What’s still not working?'**
  String get reopenHint;

  /// No description provided for @updateStatus.
  ///
  /// In en, this message translates to:
  /// **'Update status'**
  String get updateStatus;

  /// No description provided for @moveTo.
  ///
  /// In en, this message translates to:
  /// **'Move to'**
  String get moveTo;

  /// No description provided for @noteCustomer.
  ///
  /// In en, this message translates to:
  /// **'Message to customer (optional)'**
  String get noteCustomer;

  /// No description provided for @rejectWhy.
  ///
  /// In en, this message translates to:
  /// **'Reason'**
  String get rejectWhy;

  /// No description provided for @internalNotes.
  ///
  /// In en, this message translates to:
  /// **'Internal notes'**
  String get internalNotes;

  /// No description provided for @internalOnly.
  ///
  /// In en, this message translates to:
  /// **'Only admins can see these.'**
  String get internalOnly;

  /// No description provided for @addNote.
  ///
  /// In en, this message translates to:
  /// **'Add a note'**
  String get addNote;

  /// No description provided for @statusUpdated.
  ///
  /// In en, this message translates to:
  /// **'Status updated'**
  String get statusUpdated;

  /// No description provided for @reopened.
  ///
  /// In en, this message translates to:
  /// **'Complaint reopened'**
  String get reopened;

  /// No description provided for @needsAttention.
  ///
  /// In en, this message translates to:
  /// **'Needs attention'**
  String get needsAttention;

  /// No description provided for @allClear.
  ///
  /// In en, this message translates to:
  /// **'All clear'**
  String get allClear;

  /// No description provided for @allClearBody.
  ///
  /// In en, this message translates to:
  /// **'No complaint is waiting on you.'**
  String get allClearBody;

  /// No description provided for @resolvedToday.
  ///
  /// In en, this message translates to:
  /// **'Resolved today'**
  String get resolvedToday;

  /// No description provided for @highPriority.
  ///
  /// In en, this message translates to:
  /// **'High priority'**
  String get highPriority;

  /// No description provided for @search.
  ///
  /// In en, this message translates to:
  /// **'Ticket, name or mobile'**
  String get search;

  /// No description provided for @all.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get all;

  /// No description provided for @noResults.
  ///
  /// In en, this message translates to:
  /// **'No matches'**
  String get noResults;

  /// No description provided for @noResultsBody.
  ///
  /// In en, this message translates to:
  /// **'Try another word or filter. A full ticket number also finds older complaints.'**
  String get noResultsBody;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @editProfile.
  ///
  /// In en, this message translates to:
  /// **'Edit details'**
  String get editProfile;

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOut;

  /// No description provided for @adminBadge.
  ///
  /// In en, this message translates to:
  /// **'Admin'**
  String get adminBadge;

  /// No description provided for @maintenanceTitle.
  ///
  /// In en, this message translates to:
  /// **'Back shortly'**
  String get maintenanceTitle;

  /// No description provided for @maintenanceBody.
  ///
  /// In en, this message translates to:
  /// **'We’re doing some maintenance. Please check again in a while.'**
  String get maintenanceBody;

  /// No description provided for @updateTitle.
  ///
  /// In en, this message translates to:
  /// **'Time to update'**
  String get updateTitle;

  /// No description provided for @updateBody.
  ///
  /// In en, this message translates to:
  /// **'This version no longer works. Update to keep going.'**
  String get updateBody;

  /// No description provided for @updateNow.
  ///
  /// In en, this message translates to:
  /// **'Update now'**
  String get updateNow;

  /// No description provided for @notConnectedTitle.
  ///
  /// In en, this message translates to:
  /// **'Firebase isn’t connected yet'**
  String get notConnectedTitle;

  /// No description provided for @notConnectedBody.
  ///
  /// In en, this message translates to:
  /// **'Run flutterfire configure in the project, then start the app again. Until then, you can look around with sample data.'**
  String get notConnectedBody;

  /// No description provided for @openDemo.
  ///
  /// In en, this message translates to:
  /// **'Open the demo'**
  String get openDemo;

  /// No description provided for @justNow.
  ///
  /// In en, this message translates to:
  /// **'Just now'**
  String get justNow;

  /// No description provided for @greetingName.
  ///
  /// In en, this message translates to:
  /// **'{greeting}, {name}'**
  String greetingName(String greeting, String name);

  /// No description provided for @limitBody.
  ///
  /// In en, this message translates to:
  /// **'You can have {n} complaints open at once. Once one is resolved, you can raise another.'**
  String limitBody(int n);

  /// No description provided for @reopenBody.
  ///
  /// In en, this message translates to:
  /// **'Not fixed? You can reopen this within {n} days of it being resolved.'**
  String reopenBody(int n);

  /// No description provided for @minutesAgo.
  ///
  /// In en, this message translates to:
  /// **'{n} min ago'**
  String minutesAgo(int n);

  /// No description provided for @hoursAgo.
  ///
  /// In en, this message translates to:
  /// **'{n} hr ago'**
  String hoursAgo(int n);

  /// No description provided for @stepOf.
  ///
  /// In en, this message translates to:
  /// **'Step {a} of {b}'**
  String stepOf(int a, int b);

  /// No description provided for @translate.
  ///
  /// In en, this message translates to:
  /// **'See in English'**
  String get translate;

  /// No description provided for @hideTranslation.
  ///
  /// In en, this message translates to:
  /// **'Hide translation'**
  String get hideTranslation;

  /// No description provided for @translating.
  ///
  /// In en, this message translates to:
  /// **'Translating. The first time takes longer.'**
  String get translating;

  /// No description provided for @translatedBy.
  ///
  /// In en, this message translates to:
  /// **'Translated by Google'**
  String get translatedBy;

  /// No description provided for @translateFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t translate. Check your internet and try again.'**
  String get translateFailed;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'hi'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'hi':
      return AppLocalizationsHi();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
