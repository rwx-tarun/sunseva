# SunSeva

![SunSeva: report a solar problem and follow it until it's fixed](screenshots/promo/1-hero.png)

Customers report solar problems and follow them until they're fixed. Admins see
every complaint, contact the customer and update the status. It's one app with
one Google login: the `admins` collection decides which side opens.

## For customers

<table>
<tr>
<td align="center" width="33%"><img src="screenshots/app/01-home.png" alt="Home" width="260"><br><b>Home</b><br>Raise a complaint and see what’s being looked into</td>
<td align="center" width="33%"><img src="screenshots/app/02-pick-problem.png" alt="Pick the problem" width="260"><br><b>Pick the problem</b><br>The list is editable from Firestore</td>
<td align="center" width="33%"><img src="screenshots/app/03-describe.png" alt="Describe it" width="260"><br><b>Describe it</b><br>Say what’s wrong and how urgent it is</td>
</tr>
<tr>
<td align="center" width="33%"><img src="screenshots/app/04-ticket.png" alt="Get a ticket" width="260"><br><b>Get a ticket</b><br>Every complaint gets its own number</td>
<td align="center" width="33%"><img src="screenshots/app/05-track.png" alt="Track progress" width="260"><br><b>Track progress</b><br>Live status, with messages from the team</td>
<td align="center" width="33%"><img src="screenshots/app/06-hindi.png" alt="Hindi and dark mode" width="260"><br><b>Hindi and dark mode</b><br>The whole app in Hindi or English</td>
</tr>
</table>

## For admins

![Every complaint in one place](screenshots/promo/3-admin.png)

<table>
<tr>
<td align="center" width="33%"><img src="screenshots/app/07-overview.png" alt="Overview" width="260"><br><b>Overview</b><br>Today’s counts and what needs attention</td>
<td align="center" width="33%"><img src="screenshots/app/08-complaints.png" alt="All complaints" width="260"><br><b>All complaints</b><br>Search, or filter by status</td>
<td align="center" width="33%"><img src="screenshots/app/09-contact.png" alt="Contact the customer" width="260"><br><b>Contact the customer</b><br>Call, WhatsApp or open the map</td>
</tr>
<tr>
<td align="center" width="33%"><img src="screenshots/app/10-update-status.png" alt="Update the status" width="260"><br><b>Update the status</b><br>Add a message for the customer</td>
<td align="center" width="33%"><img src="screenshots/app/11-notes.png" alt="Internal notes" width="260"><br><b>Internal notes</b><br>Customers never see these</td>
<td align="center" width="33%"><img src="screenshots/app/12-translate.png" alt="Translate" width="260"><br><b>Translate</b><br>Read a Hindi complaint in English, or the reverse</td>
</tr>
</table>

<sub>Promotional artwork with sample data. The app's own screens look slightly different.</sub>

## Features

**Customers**
- Sign in with Google, then report a problem in two steps
- Get a ticket number and watch the status change live
- Reopen a complaint if the problem comes back (within 7 days by default)

**Admins**
- See open, in-progress and resolved-today counts, and what needs attention
- Search by ticket, name or mobile, and filter by status
- Call, WhatsApp or open the customer's address in a map
- Update the status with a message, or reject with a reason
- Keep internal notes that customers can't read

**Both**
- English and Hindi, light and dark
- Problem descriptions translated on the phone with ML Kit
- Categories, labels, rules and banners edited in Firestore, without a release

## Built with

Flutter, Firebase Auth (Google), Cloud Firestore, Google ML Kit translation and
Provider. The typeface is Anek Devanagari
([Open Font License](assets/fonts/OFL.txt)).

## Try it without Firebase

You need [Flutter](https://docs.flutter.dev/get-started/install) with Dart 3.12
or newer. This runs the app with sample data, as a customer or an admin:

```
flutter pub get
cp lib/firebase_options.example.dart lib/firebase_options.dart
flutter run --dart-define=DEMO=true
```

## Run it with your own Firebase

The Firebase files aren't in this repository, so connect a project of your own:

1. Create a Firebase project, turn on **Google** under Authentication, and
   create a Firestore database.
2. Run `flutterfire configure` and choose your project. This creates
   `lib/firebase_options.dart` and the Android and iPhone config files. Git
   ignores all of them.
3. Add your debug key's SHA-1 to the Android app in Firebase, then download a
   new `google-services.json` into `android/app/`.
4. For iPhone, create `ios/Flutter/Firebase.xcconfig` with two values from your
   `GoogleService-Info.plist`:

   ```
   GOOGLE_CLIENT_ID=<CLIENT_ID>
   GOOGLE_REVERSED_CLIENT_ID=<REVERSED_CLIENT_ID>
   ```

5. Publish the security rules:
   `firebase deploy --only firestore --project <your project id>`.
6. Start the app with `flutter run`, sign in, and make yourself an admin.

Android is tested. The iPhone version is set up but hasn't been tested yet.

Before releasing, sign the app with your own release key and add its SHA-1, and
the Play signing key's SHA-1, to Firebase.

## Make someone an admin

In Firestore, add a document to `admins`. Its ID is their Gmail address in
lowercase:

```
admins/name@gmail.com  ->  active: true   (boolean)
```

The app switches straight away. Set `active` to `false` to remove access.

Settings are managed in the Firebase console, in the places listed below. The app
uses its built-in values (`lib/data/defaults.dart`) for anything missing there.

## Change things without a release

| Where | What |
|---|---|
| `categories` | Complaint types: `name.en`, `name.hi`, `icon`, `order`, `active` |
| `statuses` | Label and `color` of each status. Don't rename the document IDs |
| `priorities` | Labels, colours, `default`. The ID `high` is sorted first for admins |
| `timeSlots` | Visit times |
| `rejectionReasons` | Reasons an admin can pick |
| `config/whatsapp` | `template`, with `{name}`, `{ticket}` and `{category}` |
| `config/banner` | `enabled`, `title`, `message` |
| `config/rules` | `maxOpenComplaints`, `reopenDays` |
| `config/features` | `reopen` on or off |
| `config/update` | `minVersion`, `message`, `storeUrl` |
| `config/maintenance` | `enabled`, `message` (admins can still get in) |
| `config/legal` | `privacyUrl`, `termsUrl` |

To hide an entry, set `active: false` instead of deleting it, so old complaints
keep their names. These settings are publicly readable: never put secrets here.

Category icons: `power`, `inverter`, `panel`, `wiring`, `battery`, `meter`,
`cleaning`, `billing`, `install`, `warranty`, `app`, `other`.

Fixed app text is in `lib/l10n/app_en.arb` and `lib/l10n/app_hi.arb`.

## Project layout

| Folder | What's inside |
|---|---|
| `lib/features` | Screens: login, customer, admin, complaint, profile |
| `lib/data` | Models, Firebase and demo data sources, built-in settings |
| `lib/state` | App state: who is signed in, language, live settings |
| `lib/core` | Theme, animations, the sun arc, translation |
| `lib/l10n` | English and Hindi text |
| `firestore.rules` | Who can read and write what |

Debug builds print each Firebase request and response to the console. Release
builds don't, because the logs contain customer details.

## Tests

```
flutter test
```
