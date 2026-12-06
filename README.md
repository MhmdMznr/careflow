# Careflow

A responsive Flutter hospital management demo for web, Android, and iOS. The app uses Material 3, custom-painted charts, and shared_preferences for device-local persistence. All records are fictional.

## Run

From this directory, with Flutter installed:

```sh
flutter pub get
flutter run -d chrome
```

The app opens at login. Use these assigned demo accounts:

| Role | Username | Password |
| --- | --- | --- |
| Admin | admin | Admin@123 |
| Doctor | doctor | Doctor@123 |
| Receptionist | receptionist | Reception@123 |
| Patient | patient | Patient@123 |

The patient demo is Olivia Rhye. The role buttons on login fill the corresponding credentials; press Sign in to continue. Use the top-right account menu to sign out. Signup creates a new patient account and a distinct fictional patient profile. Staff roles cannot be selected during signup. New accounts persist on this device, with PBKDF2-HMAC-SHA256 password hashes (100,000 iterations and a random 16-byte salt); raw signup passwords are not stored. Sessions end on sign-out or page refresh.

```sh
flutter devices
flutter run -d <android-device-id>
# On macOS with Xcode, CocoaPods, and an iOS simulator/device:
flutter run -d <ios-device-id>
```

## Build

```sh
flutter build web --release
flutter build apk --release
# macOS with Xcode and your signing configuration:
flutter build ios --release
```

Serve build/web over HTTP; do not open index.html as a local file. The web release was compiled on Windows. Android and iOS project scaffolds are included, but native binaries and device behavior have not been verified. Store distribution requires your own bundle identifiers, signing, icons, and provisioning.

## Included workflows

- Four role-specific demo views and a responsive sidebar/drawer.
- Appointment creation, doctor-slot conflict detection, filtering, status updates, and cancellation.
- Fictional patient registration, electronic medical records, and clinical note updates.
- Doctor on/off-duty status and working-hours notes. Admins can edit every schedule; doctors can edit only the profile linked to their account by doctor ID. Receptionists and patients cannot edit schedules. Legacy saved doctor profiles receive their existing IDs during restoration. Booking uses fixed demo time slots and checks on-duty status and conflicts; working-hours text does not constrain time slots.
- Prescriptions and medical reports authored by admin/doctor views.
- Invoice creation, selectable invoice details, and paid/pending tracking. Payment status is bookkeeping only; there is no payment processor or PDF export.
- Pharmacy item creation, stock dispensing, restocking, and low-stock indicators.
- Live summary totals and department distribution. Weekly visit charts and sparklines are illustrative data.
- Local audit entries and persistent data on the current browser/device.

## Scope

This is an interactive local prototype, not a production hospital system. Login verifies local credentials and selects the assigned role. This client-side demo is not a server-enforced security boundary; built-in demo credentials are public. Data and audit entries live in shared_preferences and can be edited or cleared on the device. It has no multi-user backend, server-enforced authorization, encrypted clinical storage, immutable audit service, backups, or cross-device synchronization. Do not enter real patient information.

For production, connect a backend (for example Firebase Auth plus Firestore with server-enforced access rules, or a Dart API plus PostgreSQL), replace local login with server-verified authenticated identities, enforce doctor assignments and patient ownership on the server, and make bookings transactional. Configure production clinical-data handling and retention before using real records.

## Validation

```sh
flutter analyze
flutter test
```

Widget tests cover desktop rendering, duplicate booking rejection, successful booking persistence and audit creation, patient record scoping, and navigation at a 390 × 844 phone viewport.

The main implementation is in lib/main.dart. Platform projects are under web/, android/, and ios/.

Authentication tests also cover assigned-role login, invalid credentials, password hashing, duplicate usernames and patient identities, signup confirmation, and sign-out.

The web preview uses an uncached bootstrap. If upgrading an older offline-cached build, visit /refresh.html once to retire its Flutter service worker while preserving saved accounts and records. Production builds can use `flutter build web --release --pwa-strategy=none`.
