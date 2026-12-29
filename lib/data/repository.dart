import 'models.dart';

/// Thrown when the person closes the Google account picker.
class SignInCancelled implements Exception {}

/// Everything the app reads or writes. [FirebaseRepository] talks to the real
/// project; [DemoRepository] keeps sample data in memory.
abstract class Repository {
  bool get isDemo;

  Stream<AuthUser?> authChanges();
  Future<void> signIn({bool demoAdmin = false});
  Future<void> signOut();

  /// Live, so switching someone in the console switches their app.
  Stream<bool> isAdmin(AuthUser user);

  Stream<AppConfig> config();

  /// Adds the built-in settings that are missing. Never overwrites.
  /// Has no button in the app: it is only for filling a new Firebase project.
  Future<void> loadStarterSettings();

  /// Emits null when the person has no profile yet.
  Stream<Profile?> profile(String uid);
  Future<void> saveProfile(AuthUser user, Profile profile);

  Stream<List<Complaint>> myComplaints(String uid);

  /// All active complaints, plus the most recently updated others.
  Stream<List<Complaint>> allComplaints();
  Stream<Complaint?> complaint(String id);
  Future<Complaint?> findByNumber(int number);

  Future<Complaint> createComplaint(
    AuthUser user,
    Profile profile,
    ComplaintDraft draft,
  );
  Future<void> reopen(Complaint complaint, String note);
  Future<void> setStatus(
    Complaint complaint,
    Status status, {
    String note = '',
    String? rejectionReason,
  });

  /// Admin-only notes, stored where customers have no read access.
  Stream<List<InternalNote>> notes(String complaintId);
  Future<void> addNote(String complaintId, String text, String author);
}
