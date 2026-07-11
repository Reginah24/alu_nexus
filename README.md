# ALU Nexus

**Connecting ALU students with campus startups for internship and opportunity discovery.**

ALU Nexus is a Flutter mobile application that connects ALU students with campus startups. The problem I wanted to solve: startups on campus needed a way to recruit student talent, and students had no centralized place to find internship opportunities. So I built this. Startups post opportunities, students browse and apply, admins verify startup legitimacy before they can post.

---

## Table of Contents

- [Features](#features)
- [Tech Stack](#tech-stack)
- [Screenshots](#screenshots)
- [Architecture](#architecture)
- [Project Structure](#project-structure)
- [Getting Started](#getting-started)
- [Firestore Data Model](#firestore-data-model)
- [Firestore Security Rules](#firestore-security-rules)
- [User Roles](#user-roles)
- [Known Limitations](#known-limitations)
- [Future Improvements](#future-improvements)
- [Acknowledgements](#acknowledgements)

---

## Features

- **Role-based authentication** — Student, Startup Rep, and Admin roles with Firebase Authentication
- **Startup verification workflow** — startups must be reviewed and verified by an admin before they can post opportunities
- **Opportunity discovery** — real-time browsing, free-text search, and category filtering
- **Application management** — students apply with a message; startups accept or reject applicants
- **Real-time updates** — when a startup reviews your application or posts a new opportunity, you see it immediately. No refresh needed, handled by Firestore streams
- **Persistent light/dark theme** — custom blue color scheme, toggleable from any screen, saved locally with SharedPreferences
- **Admin control** — Admin accounts aren't available on the signup screen. I intentionally kept those provisioned manually to prevent someone from just signing up as an admin

---

## Tech Stack

| Layer | Technology |
|---|---|
| Frontend | Flutter |
| State Management | Provider (ChangeNotifier) |
| Authentication | Firebase Authentication (Email/Password) |
| Database | Cloud Firestore |
| Local Storage | SharedPreferences (theme persistence) |
| Date Formatting | intl |
| Design | Material 3 |

### Key dependencies

```yaml
firebase_core: ^4.11.0
firebase_auth: ^6.5.4
cloud_firestore: ^6.6.0
firebase_storage: ^13.4.3
provider: ^6.1.2
intl: ^0.20.2
shared_preferences: ^2.3.3
```

---

## Screenshots

### Authentication
The login screen keeps things simple — email, password, and a link to sign up if you're new. The app's dark theme with the accent blue color comes through right away.

![Login Screen](screenshots/login.png)

### Student Experience
Students can browse all posted opportunities with real-time search and category filters. Once they apply, they can track their applications and see the status change as startups review them.

![Browse Opportunities](screenshots/available_opportunities.png)
![My Applications](screenshots/student_application.png)

### Startup Rep Workflow
After verification, startup reps can post new opportunities directly from the app. The form captures title, description, required skills, category, remote status, and deadline. Once posted, reps can review who applied.

![Startup Dashboard](screenshots/startup_home.png)
![Post Opportunity Modal](screenshots/post_opportunity.png)

### Admin Panel
Admins review startup registrations and verify them manually before they can post opportunities. The verified badge appears once approved.

![Admin Dashboard](screenshots/admin_verification.png)

---

## Architecture

ALU Nexus follows a layered client architecture:

```
Presentation Layer   → lib/screens/   (role-specific Flutter UI)
State Management     → lib/providers/ (ChangeNotifier providers)
Service Layer        → lib/services/  (Firebase Auth & Firestore wrappers)
Domain Layer         → lib/models/    (typed data models)
```

I wrapped Firebase calls in a service layer. This means if I ever switch backends (or need to mock Firebase for testing), I only change one place instead of hunting through screens and providers.

I used Provider with `ChangeNotifier` for state management because it's simple and plays well with Flutter. Here's what each provider handles:

- **AuthProvider** — sign up, sign in, sign out, current user
- **OpportunityProvider** — opportunity streams, search, category filtering, CRUD
- **ApplicationProvider** — application streams, submission, status updates
- **StartupProvider** — startup registration, verification status, streams
- **ThemeProvider** — light/dark theme persistence (local UI state, no backend)

Each provider has a `reset()` method that cleans up stream subscriptions on sign-out. I added this because Firestore would throw permission errors if listeners stayed active after you logged out.

---

## Project Structure

```
lib/
├── main.dart                       # App entry point, Firebase init, MultiProvider, theming
├── firebase_options.dart           # Auto-generated Firebase config
├── models/
│   ├── app_user.dart
│   ├── startup.dart
│   ├── opportunity.dart
│   └── application.dart
├── providers/
│   ├── auth_provider.dart
│   ├── opportunity_provider.dart
│   ├── application_provider.dart
│   ├── startup_provider.dart
│   └── theme_provider.dart
├── services/
│   ├── auth_service.dart
│   └── firestore_service.dart
├── screens/
│   ├── auth/
│   │   ├── auth_wrapper.dart       # Routes users based on role
│   │   ├── login_screen.dart
│   │   └── signup_screen.dart
│   ├── student/
│   │   └── student_home_screen.dart
│   ├── startup/
│   │   └── startup_home_screen.dart
│   └── admin/
│       └── admin_home_screen.dart
└── widgets/
```

---

## Getting Started

### Prerequisites

- Flutter SDK (^3.12.1)
- A Firebase project with Authentication (Email/Password) and Cloud Firestore enabled
- Android emulator or physical device (the app is not supported as a web-only build for grading purposes)

### Setup

1. Clone the repository:
   ```bash
   git clone https://github.com/Reginah24/alu_nexus.git
   cd alu_nexus
   ```

2. Install dependencies:
   ```bash
   flutter pub get
   ```

3. Configure Firebase for your own project using the FlutterFire CLI:
   ```bash
   dart pub global run flutterfire_cli:flutterfire configure
   ```
   This regenerates `lib/firebase_options.dart` and platform config files for your Firebase project.

4. Set Firestore Security Rules (Firebase Console → Firestore Database → Rules):
   ```
   rules_version = '2';
   service cloud.firestore {
     match /databases/{database}/documents {
       match /{document=**} {
         allow read, write: if request.auth != null;
       }
     }
   }
   ```

5. Run the app on an emulator or physical device:
   ```bash
   flutter run
   ```

   > Firestore composite indexes are created automatically the first time a compound query runs — Flutter will print a direct console link in the terminal/DevTools the first time each query executes. Click it and select **Create Index**.

---

## Firestore Data Model

| Collection | Purpose | Key Fields |
|---|---|---|
| `users` | User profiles and roles | `uid`, `email`, `fullName`, `role`, `skills` |
| `startups` | Startup registrations | `ownerUid`, `name`, `industry`, `status` |
| `opportunities` | Posted opportunities | `startupId`, `title`, `category`, `deadline`, `isOpen` |
| `applications` | Student applications | `opportunityId`, `studentUid`, `message`, `status` |

I cached some data (like `startupName` on opportunities, `opportunityTitle` on applications) to cut down on reads when you're browsing lists. Firestore's free tier has read limits, so I optimized for that.

---

## Firestore Security Rules

Right now, any logged-in user can read and write to Firestore. I kept it simple for this assignment, but in production I'd add role-based security rules so students can only edit their own data, startups only edit their own opportunities, etc.

---

## User Roles

| Role | How it's obtained | Capabilities |
|---|---|---|
| **Student** | Self-signup | Browse/search opportunities, apply, track application status |
| **Startup Rep** | Self-signup | Register a startup, post opportunities (once verified), review applicants |
| **Admin** | Provisioned manually via Firestore (`role` field set to `admin`) | Review and verify/reject startup registrations |

Admin signup is locked out on purpose. Only way to become an admin is if someone manually sets your `role` field in Firestore.

---

## Known Limitations

- Firestore Security Rules are currently permissive (any authenticated user), not role-scoped
- No in-app image upload flow yet for startup logos or student profile photos
- Notifications are passive (in-app only), not push-based
- Admin accounts must be provisioned manually; there is no self-service admin invitation flow

## Future Improvements

- Push notifications via Firebase Cloud Messaging
- Skill-based opportunity recommendation ranking
- Bookmarking / saved opportunities
- In-app messaging between startups and applicants
- Granular, role-aware Firestore Security Rules
- Admin analytics dashboard

---

## Acknowledgements

Built by me (Regina) for ALU's Mobile Application Development course. I used AI for brainstorming ideas, debugging tricky Flutter issues, and productivity — but the app design, architecture, and all the core code is mine.