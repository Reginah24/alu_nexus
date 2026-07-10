# ALU Nexus Technical Report

## 1. Project Overview

ALU Nexus is a Flutter-based mobile application that connects students with startup opportunities. The app supports three user roles: student, startup representative, and admin. It uses Firebase for authentication and cloud data storage, with Provider used for application state management.

The current implementation focuses on role-based access, opportunity discovery, startup registration, application management, and admin verification of startup accounts.

## 2. Problem Statement

Students often need a centralized place to discover startup opportunities that match their skills, while startups need a structured way to post opportunities and review applicants. At the same time, the platform needs an administrative review step to verify startup accounts before they can publish opportunities.

ALU Nexus addresses these needs by providing a single application with separate workflows for students, startups, and administrators.

## 3. Objectives

- Provide secure authentication for users through Firebase Authentication.
- Allow users to register as students or startup representatives.
- Route users to the correct interface based on their role.
- Let students browse and apply to opportunities.
- Let verified startups post opportunities and manage applicants.
- Let admins review and verify startup registrations.

## 4. Technology Stack

- Frontend: Flutter
- State management: Provider
- Authentication: Firebase Authentication
- Database: Cloud Firestore
- Date formatting: intl
- Design system: Material 3

### Main dependencies

- firebase_core
- firebase_auth
- cloud_firestore
- firebase_storage
- provider
- intl

## 5. System Architecture

The app uses a layered structure:

1. UI layer: screens under lib/screens/
2. State layer: providers under lib/providers/
3. Data layer: services under lib/services/
4. Domain layer: models under lib/models/

The entry point initializes Firebase, registers the providers, and loads an authentication wrapper that decides which screen to display.

```mermaid
flowchart TD
    A[main.dart] --> B[Firebase initializeApp]
    A --> C[MultiProvider]
    C --> D[AuthProvider]
    C --> E[OpportunityProvider]
    C --> F[ApplicationProvider]
    C --> G[StartupProvider]
    C --> H[MaterialApp]
    H --> I[AuthWrapper]
    I --> J[Login Screen]
    I --> K[Student Home]
    I --> L[Startup Home]
    I --> M[Admin Home]
```

## 6. Authentication and Role Routing

Authentication is handled by AuthService and exposed to the UI through AuthProvider.

### Authentication flow

- New users sign up with email, password, full name, and role.
- Firebase Authentication creates the account.
- A corresponding user profile is stored in the Firestore users collection.
- During login, the app authenticates the account and then loads the profile from Firestore.
- The app routes the user by role through AuthWrapper.

### Role handling

- Student users are sent to StudentHomeScreen.
- Startup users are sent to StartupHomeScreen.
- Admin users are sent to AdminHomeScreen.

## 7. Core Modules

### 7.1 Student module

The student experience includes:

- browsing open opportunities
- filtering opportunities by category
- searching opportunities by text
- viewing detailed opportunity information
- submitting an application message
- reviewing submitted applications and their status

### 7.2 Startup module

The startup experience includes:

- registering a startup profile
- waiting for admin verification
- posting opportunities once verified
- setting category, skills, remote/on-site mode, and deadline
- viewing applicants for each opportunity
- accepting or rejecting applications
- closing posted opportunities

### 7.3 Admin module

The admin experience includes:

- viewing all startup registrations
- separating pending and reviewed startups
- verifying startup accounts
- rejecting startup accounts

## 8. Data Model

The app uses four main domain models.

### 8.1 AppUser

Represents the authenticated user profile.

Fields:

- uid
- email
- fullName
- role
- bio
- skills
- profileImageUrl
- createdAt

### 8.2 Startup

Represents a startup account that can be reviewed by an admin.

Fields:

- id
- ownerUid
- name
- description
- industry
- logoUrl
- website
- status
- createdAt

### 8.3 Opportunity

Represents an opportunity posted by a verified startup.

Fields:

- id
- startupId
- startupName
- title
- description
- category
- requiredSkills
- isRemote
- deadline
- createdAt
- isOpen

### 8.4 Application

Represents a student application to an opportunity.

Fields:

- id
- opportunityId
- opportunityTitle
- studentUid
- studentName
- message
- status
- createdAt

## 9. Firestore Collections

The application currently uses these Firestore collections:

- users: stores user profiles and roles
- startups: stores startup registrations and verification status
- opportunities: stores startup-posted opportunities
- applications: stores student applications and review decisions

## 10. Provider Responsibilities

### AuthProvider

Handles sign-up, sign-in, sign-out, auth state changes, and the currently logged-in user.

### StartupProvider

Manages startup data, startup creation, streaming of all startups, streaming the current user’s startup, and startup verification updates.

### OpportunityProvider

Manages opportunity streams, search query filtering, category filtering, opportunity creation, closing, and deletion.

### ApplicationProvider

Manages application streams, application submission, and application status updates.

## 11. Key User Flows

### Student flow

1. Student logs in or signs up.
2. The app loads open opportunities.
3. The student searches or filters opportunities.
4. The student opens an opportunity detail sheet.
5. The student submits an application message.
6. The student tracks application status from the My Applications tab.

### Startup flow

1. Startup user logs in or signs up.
2. If no startup exists, the user registers a startup.
3. The startup remains pending until admin review.
4. After verification, the startup can post opportunities.
5. The startup can inspect applicants and accept or reject them.

### Admin flow

1. Admin logs in.
2. The system loads all startup registrations.
3. Admin reviews pending startups.
4. Admin verifies or rejects each startup.

## 12. Non-Functional Characteristics

- Cross-platform support through Flutter
- Real-time updates through Firestore streams
- Role-based access through authentication and user profiles
- Responsive UI built with Material widgets
- Centralized state updates through Provider

## 13. Current Implementation Notes

- The app uses stream-based listeners for live data updates.
- Role-based routing is handled after the user profile is loaded.
- Startup verification is an explicit gate before opportunity posting.
- Search and category filtering are applied on the client side within the opportunity provider.

## 14. Conclusion

ALU Nexus is a role-based recruitment and opportunity platform for an academic startup ecosystem. Its current architecture is simple, maintainable, and well aligned with Firebase services. The separation between models, providers, services, and screens makes the system easy to extend with future features such as notifications, richer profiles, document uploads, and analytics.
