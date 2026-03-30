# MediSync - iOS Health Management App

<div align="center">

![Swift](https://img.shields.io/badge/Swift-5.9+-orange.svg)
![iOS](https://img.shields.io/badge/iOS-16.0+-blue.svg)
![SwiftUI](https://img.shields.io/badge/SwiftUI-Declarative_UI-green.svg)
![Architecture](https://img.shields.io/badge/Architecture-MVVM_+_Clean-purple.svg)
![Security](https://img.shields.io/badge/Security-HIPAA_Aware-red.svg)

**A comprehensive iOS health management application built with SwiftUI, featuring HealthKit integration, AI-powered symptom analysis, secure data handling, and a clean MVVM architecture.**

</div>

---

## Table of Contents

- [About the Project](#about-the-project)
- [Features](#features)
- [App Flow & Screens](#app-flow--screens)
- [Architecture & Design Patterns](#architecture--design-patterns)
- [Tech Stack & Frameworks](#tech-stack--frameworks)
- [Skills Demonstrated](#skills-demonstrated)
- [Data Models](#data-models)
- [Security Implementation](#security-implementation)
- [Design System](#design-system)
- [Networking Layer](#networking-layer)
- [Project Structure](#project-structure)
- [Setup Instructions](#setup-instructions)
- [Testing](#testing)
- [Disclaimer](#disclaimer)

---

## About the Project

**MediSync** is a full-featured iOS health management platform designed to bridge the gap between patients and healthcare providers. It enables users to track health vitals via Apple HealthKit, manage appointments, review prescriptions, analyze symptoms using AI-powered classification, and access telemedicine services -- all within a secure, HIPAA-aware architecture.

### Who Is This For?

- Patients managing chronic conditions who need regular vital monitoring
- Health-conscious individuals wanting a unified view of their health data
- Users seeking AI-assisted symptom analysis before consulting a doctor
- Anyone wanting to manage appointments and prescriptions digitally

---

## Features

### Core Features

| Feature | Description |
|---------|-------------|
| **Dashboard** | Personalized health overview with greeting, upcoming appointment card, vitals summary grid, quick action buttons, and rotating health tips |
| **Health Vitals Tracking** | Monitor 10 vital types: heart rate, blood pressure, blood oxygen, temperature, weight, steps, sleep, glucose, and respiratory rate. Integrates with Apple HealthKit and supports manual entry |
| **Appointment Management** | View upcoming and past appointments, filter by status, search by doctor name, and book new appointments with doctor selection and time slot picking |
| **Prescription Management** | View active prescriptions with medication details, dosage, frequency, refill counts, and pharmacy information |
| **AI Symptom Checker** | Rule-based symptom classification engine that analyzes symptoms across 8 medical categories, assigns severity levels, calculates condition probabilities, and provides actionable recommendations |
| **Telemedicine** | Supports video, chat, and in-person appointment types with meeting URL integration (placeholder UI) |
| **Medical Records** | Access point for historical medical records (placeholder UI) |
| **Settings** | Profile management, HealthKit toggle, biometric authentication toggle, notification preferences, privacy settings, and logout |

### Security Features

| Feature | Implementation |
|---------|---------------|
| **Biometric Authentication** | Face ID, Touch ID, and Optic ID support via LocalAuthentication framework |
| **Keychain Storage** | All credentials and tokens stored using iOS Keychain with `kSecAttrAccessibleWhenUnlockedThisDeviceOnly` |
| **AES-GCM Encryption** | Sensitive data encrypted at rest using CryptoKit with a 256-bit symmetric key |
| **Network Security** | TLS 1.2+ enforcement, HTTPS-only communication, certificate pinning hooks |
| **Token-Based Auth** | Bearer token authentication with automatic injection into API requests |

### Accessibility

- Full VoiceOver support with semantic accessibility labels
- Dynamic Type support for all text
- Color-blind friendly semantic color system
- Custom accessibility descriptions for appointment and health data contexts

---

## App Flow & Screens

```
App Launch
    |
    v
Onboarding (3-step carousel)
    |--- Step 1: Track Your Health (heart icon)
    |--- Step 2: Consult with Doctors (stethoscope icon)
    |--- Step 3: AI Symptom Analysis (brain icon)
    |
    v
Authentication
    |--- Login (email/password + biometric option)
    |--- Register (name, email, phone, gender, password)
    |
    v
Main Tab View (5 tabs)
    |
    |--- Tab 1: Dashboard
    |       |--- Greeting card with patient name
    |       |--- Next appointment preview card
    |       |--- Vitals summary (4-card grid)
    |       |--- Quick actions: Book Appointment, Symptom Check,
    |       |    Medical Records, Telemedicine
    |       |--- Daily health tip card
    |
    |--- Tab 2: Appointments
    |       |--- Segmented filter (Upcoming / Past)
    |       |--- Search bar
    |       |--- Appointment list with status badges
    |       |--- Book appointment sheet
    |
    |--- Tab 3: Health Vitals
    |       |--- HealthKit authorization prompt
    |       |--- 2-column vital card grid (10 vital types)
    |       |--- Vital detail view with trend data
    |       |--- Add vital reading sheet
    |
    |--- Tab 4: Prescriptions
    |       |--- Active prescription list
    |       |--- Medication details with dosage and frequency
    |       |--- Refill count and pharmacy info
    |
    |--- Tab 5: Settings
            |--- Profile section
            |--- HealthKit integration toggle
            |--- Biometric security toggle
            |--- Notification preferences
            |--- About and help links
            |--- Logout
```

---

## Architecture & Design Patterns

### MVVM + Clean Architecture

```
+---------------------------------------+
|         Presentation Layer            |
|   SwiftUI Views + ViewModels          |
|   (AuthView, DashboardView, etc.)     |
+------------------+--------------------+
                   |
+------------------v--------------------+
|           Domain Layer                |
|   Entities, Use Cases, Protocols      |
|   (Patient, LoginUseCase, etc.)       |
+------------------+--------------------+
                   |
+------------------v--------------------+
|            Data Layer                 |
|   Repositories, API Client,          |
|   Persistence (CoreData/SwiftData)    |
+---------------------------------------+
```

### Patterns Used

| Pattern | Where It's Applied |
|---------|--------------------|
| **MVVM** | Every feature screen has a paired ViewModel (`AuthViewModel`, `DashboardViewModel`, `AppointmentListViewModel`) |
| **Repository Pattern** | `AuthRepository`, `AppointmentRepository`, `VitalRepository`, `PrescriptionRepository` abstract data sources behind protocols |
| **Use Case Pattern** | `LoginUseCase`, `LogoutUseCase`, `FetchAppointmentsUseCase`, `BookAppointmentUseCase`, `FetchVitalsUseCase` encapsulate single business operations |
| **Dependency Injection** | `DependencyContainer` centralizes creation and lifecycle of all services, repositories, and use cases |
| **Coordinator Pattern** | `AppCoordinator` manages app-level navigation state (onboarding, auth, tab selection) |
| **Singleton Pattern** | `KeychainManager.shared`, `BiometricAuthManager.shared`, `HealthKitManager.shared`, `CoreMLPredictor.shared` |
| **Actor Isolation** | `APIClientImpl` uses Swift `actor` for thread-safe network operations |
| **Protocol-Oriented Design** | All repositories and services defined as protocols for testability and mocking |

---

## Tech Stack & Frameworks

| Technology | Purpose |
|------------|---------|
| **SwiftUI** | Declarative UI framework for all screens and components |
| **Swift Concurrency** | `async/await`, `@MainActor`, `actor` for safe concurrent code |
| **Combine** | Reactive data binding in ViewModels with `@Published` properties |
| **HealthKit** | Read/write health vitals (heart rate, blood pressure, steps, sleep, etc.) |
| **CoreML** | On-device machine learning for symptom prediction |
| **CryptoKit** | AES-GCM encryption/decryption for sensitive data at rest |
| **LocalAuthentication** | Biometric authentication (Face ID, Touch ID, Optic ID) |
| **Security Framework** | Keychain read/write for tokens, keys, and credentials |
| **CoreData** | Persistent storage with `NSManagedObjectModel` and data stack |
| **SwiftData** | Modern persistence alternative (iOS 17+) |
| **URLSession** | Network communication with async/await API |
| **Foundation** | Date formatting, JSON coding, data manipulation |

---

## Skills Demonstrated

This project showcases the following iOS development skills:

### SwiftUI & UI Development
- Building complex multi-screen apps with `NavigationStack` and `TabView`
- Custom reusable component library (`DSButton`, `DSCard`, `DSTextField`, `DSLoadingView`)
- Responsive layouts with `LazyVGrid`, `ScrollView`, and adaptive spacing
- Sheet presentations, search bars, segmented controls, and form inputs
- Animation and transitions (`.easeInOut` on state changes)
- SwiftUI previews with mock data for rapid iteration

### Swift Language Features
- Swift Concurrency (`async/await`, `@MainActor`, `actor` types)
- Generics and protocol-oriented programming
- Enums with associated values, computed properties, and `CaseIterable`
- Property wrappers (`@State`, `@Binding`, `@Published`, `@EnvironmentObject`)
- Error handling with custom error types and `Result` patterns
- Type-safe coding with `Codable`, `Identifiable`, `Hashable`

### Architecture & Software Design
- Clean Architecture with clear separation of concerns across layers
- MVVM with reactive bindings via Combine
- Dependency injection container for testable, decoupled code
- Repository pattern abstracting data sources behind protocols
- Use case pattern for single-responsibility business logic
- Coordinator pattern for navigation state management

### Security & Data Protection
- Keychain Services API for secure credential storage
- AES-GCM symmetric encryption using CryptoKit
- Biometric authentication with graceful fallback handling
- Secure network configuration (TLS 1.2+, HTTPS enforcement)
- HIPAA-aware data handling patterns for Protected Health Information (PHI)

### Health & ML Integration
- HealthKit authorization and data querying (10 vital types)
- HealthKit data writing for manual vital entries
- CoreML model loading and async prediction API
- Rule-based AI symptom classification across 8 medical categories

### Networking
- Custom API client built on URLSession with async/await
- RESTful endpoint modeling with typed `Endpoint` structs
- Automatic auth token injection from Keychain
- HTTP status code validation and error mapping
- Mock data fallback for development without a backend
- JSON encoding/decoding with ISO8601 dates and snake_case conversion

### Data Persistence
- CoreData stack setup with `NSPersistentContainer`
- SwiftData models with `@Model` macro
- Dual persistence strategy supporting iOS 16 (CoreData) and iOS 17+ (SwiftData)

### Design System
- Centralized color palette with semantic naming and health-specific colors
- Typography scale with 6 categories (Display, Headline, Title, Body, Label, Special)
- Rounded font design using `SF Pro Rounded`
- Monospaced digit font for vital value display
- Reusable UI components with configurable styles and sizes

---

## Data Models

### Patient
Core user profile with personal info, medical data, and emergency contacts.
- Fields: `fullName`, `email`, `phone`, `dateOfBirth`, `gender`, `bloodType`, `allergies`, `emergencyContact`, `insuranceId`
- Enums: `Gender` (male, female, other, preferNotToSay), `BloodType` (A+, A-, B+, B-, AB+, AB-, O+, O-)

### Appointment
Scheduled interactions between patients and doctors.
- Fields: `doctorName`, `specialization`, `scheduledAt`, `duration`, `type`, `status`, `meetingURL`, `location`, `notes`, `rating`
- Types: `.inPerson`, `.video`, `.chat`
- Statuses: `.upcoming`, `.inProgress`, `.completed`, `.cancelled`, `.noShow`

### VitalReading
Individual health metric measurements.
- Fields: `type`, `value`, `unit`, `timestamp`, `source`, `notes`
- 10 Vital Types: Heart Rate, Blood Pressure, Blood Oxygen, Temperature, Weight, Steps, Sleep, Glucose, Respiratory Rate, BMI
- Sources: `.manual`, `.appleWatch`, `.healthKit`, `.device`
- Computed: `isNormal`, `status` (normal/warning/critical based on medical ranges)

### Prescription
Medication orders with detailed drug information.
- Fields: `doctorName`, `issuedAt`, `validUntil`, `medications`, `diagnosis`, `pharmacyName`, `refillsRemaining`
- Medication sub-model: `name`, `dosage`, `frequency`, `duration`, `instructions`, `reminderEnabled`

### SymptomAnalysis
AI-generated analysis results from the symptom checker.
- Fields: `symptoms`, `possibleConditions`, `severity`, `recommendation`, `analyzedAt`
- Severity levels: `.low`, `.moderate`, `.high`, `.critical`
- Condition probabilities with percentage confidence scores
- 8 categories: Respiratory, Digestive, Neurological, Cardiovascular, Musculoskeletal, Dermatological, Psychological, General

### Doctor
Healthcare provider profiles for appointment booking.
- Fields: `fullName`, `specialization`, `qualifications`, `experience`, `rating`, `reviewCount`, `consultationFee`, `languages`, `availableSlots`

---

## Security Implementation

### Keychain Manager
```
Keychain
  |--- Auth Token (encrypted)
  |--- Refresh Token (encrypted)
  |--- User ID
  |--- Biometric Preference
  |--- 256-bit Encryption Key (SecRandomCopyBytes)
```
- All items stored with `kSecAttrAccessibleWhenUnlockedThisDeviceOnly`
- Automatic key generation for first-time encryption setup

### Encryption Pipeline
```
Plain Data --> AES-GCM Encrypt (CryptoKit) --> Combined Blob (nonce + ciphertext + tag) --> Keychain
Keychain --> Combined Blob --> AES-GCM Decrypt --> Plain Data
```

### Biometric Auth Flow
```
Check Device Support --> Evaluate Policy (biometryCurrentSet)
  |--- Face ID available --> Prompt Face ID
  |--- Touch ID available --> Prompt Touch ID
  |--- Optic ID available --> Prompt Optic ID
  |--- Not enrolled --> Show enrollment guidance
  |--- Locked out --> Show lockout message
  |--- Fallback --> Device passcode
```

---

## Design System

### Color Palette

| Category | Colors |
|----------|--------|
| **Primary** | Blue (main actions and links) |
| **Secondary** | Purple (accents and highlights) |
| **Semantic** | Green (success), Orange (warning), Red (error/destructive), Blue (info) |
| **Health Vitals** | Red (heart rate), Purple (blood pressure), Blue (O2), Orange (temperature), Green (weight), Cyan (steps), Indigo (sleep), Pink (glucose) |

### Typography Scale

| Style | Size | Weight | Usage |
|-------|------|--------|-------|
| Display | 36-57pt | Bold, Rounded | Hero text, splash screens |
| Headline | 24-32pt | Semibold, Rounded | Section headers |
| Title | 18-22pt | Medium, Rounded | Card titles, screen titles |
| Body | 13-17pt | Regular | Paragraph text, descriptions |
| Label | 11-14pt | Medium | Tags, captions, metadata |
| Vital Value | 32pt | Bold, Monospaced Digits | Vital reading numbers |

### Component Library

| Component | Variants |
|-----------|----------|
| **DSButton** | Primary, Secondary, Destructive, Outline / Small, Medium, Large / Loading state |
| **DSCard** | Configurable padding, corner radius, shadow |
| **DSTextField** | Icon support, error messages, secure field toggle, focus state |
| **DSLoadingView** | Centered spinner with message |

---

## Networking Layer

### API Client Architecture

- Built on `URLSession` with `async/await`
- Thread-safe via Swift `actor` isolation
- Base URL: `https://api.medsync.com/v1`
- Automatic Bearer token injection from Keychain
- JSON encoding with ISO8601 dates and snake_case keys

### Available Endpoints

| Method | Path | Purpose |
|--------|------|---------|
| POST | `/auth/login` | User login |
| POST | `/auth/register` | User registration |
| POST | `/auth/logout` | User logout |
| GET | `/appointments` | Fetch appointments |
| GET | `/appointments/{id}` | Fetch single appointment |
| POST | `/appointments` | Book appointment |
| GET | `/doctors` | Fetch doctors (with specialization filter) |
| GET | `/vitals` | Fetch vitals (with type and date range filters) |
| GET | `/prescriptions` | Fetch prescriptions |
| GET | `/prescriptions/{id}` | Fetch single prescription |
| GET | `/patients/{id}` | Fetch patient profile |
| PUT | `/patients/{id}` | Update patient profile |

### Error Handling

Custom `NetworkError` enum covers: `invalidURL`, `invalidResponse`, `unauthorized`, `forbidden`, `notFound`, `clientError`, `serverError`, `decodingFailed`, `encodingFailed`, `noInternetConnection`, `timeout`.

---

## Project Structure

```
MediSync/
|
|-- MediSyncApp.swift                          # App entry point with @main
|-- AppCoordinator.swift                       # Navigation & auth state manager
|-- ContentView.swift                          # Root view (onboarding/auth/main routing)
|
|-- Core Domain Entities/
|   |-- CoreDomainEntitiesPatient.swift         # Patient model with Gender, BloodType
|   |-- CoreDomainEntitiesAppointment.swift     # Appointment model with types & statuses
|   |-- CoreDomainEntitiesVitalReading.swift    # VitalReading with 10 vital types
|   |-- CoreDomainEntitiesVitalReading+Colors.swift  # Vital color mapping
|   |-- CoreDomainEntitiesPrescription.swift    # Prescription & Medication models
|   |-- CoreDomainEntitiesSymptomAnalysis.swift # SymptomAnalysis with AI classification
|   |-- CoreDomainTypeAliases.swift             # Use cases and repository protocols
|
|-- Core Services/
|   |-- CoreSecurityKeychainManager.swift       # Keychain CRUD operations
|   |-- CoreSecurityBiometricAuthManager.swift  # Face ID / Touch ID manager
|   |-- SecureStorage.swift                     # AES-GCM encryption wrapper
|   |-- NetworkSecurity.swift                   # TLS and certificate pinning config
|   |-- CoreNetworkAPIClient.swift              # REST API client (actor-based)
|   |-- CoreHealthKitHealthKitManager.swift     # HealthKit read/write manager
|   |-- CoreMLPredictor.swift                   # CoreML model prediction wrapper
|
|-- Core Data/
|   |-- CorePersistenceCoreDataStack.swift      # CoreData NSPersistentContainer setup
|   |-- CorePersistenceSwiftDataModels.swift    # SwiftData @Model definitions
|   |-- CoreDataRepositoryImplementations.swift # Repository pattern implementations
|   |-- CoreDIDependencyContainer.swift         # Dependency injection container
|   |-- Persistence.swift                       # Persistence controller
|
|-- Design System/
|   |-- DSColors.swift                          # Color palette and health-specific colors
|   |-- DesignSystemDSFonts.swift               # Typography scale (Display to Label)
|   |-- DesignSystemDSComponents.swift          # Reusable UI components
|
|-- Feature Screens/
|   |-- FeaturesOnboardingOnboardingView.swift           # 3-step onboarding carousel
|   |-- FeaturesAuthAuthView.swift                       # Login & register forms
|   |-- FeaturesAuthAuthViewModel.swift                  # Auth business logic
|   |-- FeaturesDashboardDashboardView.swift             # Main dashboard
|   |-- FeaturesDashboardDashboardViewModel.swift        # Dashboard data loading
|   |-- FeaturesAppointmentsAppointmentListView.swift    # Appointment list with filters
|   |-- FeaturesAppointmentsAppointmentListViewModel.swift
|   |-- FeaturesAppointmentsBookAppointmentView.swift    # Appointment booking form
|   |-- FeaturesHealthVitalsHealthVitalsView.swift       # Vitals grid display
|   |-- FeaturesHealthVitalsVitalDetailView.swift        # Individual vital trends
|   |-- FeaturesHealthVitalsAddVitalReadingView.swift    # Manual vital entry form
|   |-- FeaturesPrescriptionsPrescriptionListView.swift  # Prescription list
|   |-- FeaturesSymptomCheckerSymptomCheckerView.swift   # AI symptom analysis
|   |-- FeaturesTelemedicineTelemedicineView.swift       # Telemedicine (placeholder)
|   |-- FeaturesMedicalRecordsMedicalRecordsView.swift   # Records (placeholder)
|   |-- FeaturesSettingsSettingsView.swift               # App settings
|   |-- FeaturesMainTabView.swift                        # 5-tab navigation
|   |-- HealthKitPermissionView.swift                    # HealthKit auth prompt
|
|-- Utilities/
|   |-- AccessibilityUtils.swift                # Accessibility label helpers
|
|-- Tests/
|   |-- MediSyncTests/MediSyncTests.swift       # Unit tests
|   |-- MediSyncUITests/MediSyncUITests.swift   # UI tests
|   |-- MediSyncUITests/MediSyncUITestsLaunchTests.swift  # Launch tests
```

---

## Setup Instructions

### Prerequisites

- **Xcode 15.0+**
- **iOS 16.0+** deployment target
- **Swift 5.9+**
- Apple Developer account (required for HealthKit capabilities)

### Steps

1. **Clone the repository**
   ```bash
   git clone https://github.com/preethipenchala/MediSync.git
   cd MediSync
   ```

2. **Open in Xcode**
   ```bash
   open MediSync.xcodeproj
   ```

3. **Configure capabilities** in Xcode:
   - Select the project in the navigator
   - Go to **Signing & Capabilities**
   - Add **HealthKit** capability
   - Add **Keychain Sharing** capability

4. **Build and run**
   - Select a simulator or device
   - Press **Cmd + R**

### Notes
- The app uses **mock data** by default when the backend API is unavailable
- HealthKit features require a physical device or iOS Simulator with Health data
- Biometric auth requires a device with Face ID or Touch ID

---

## Testing

### Running Tests

- **Unit Tests**: `Cmd + U` in Xcode
- **UI Tests**: Select the `MediSyncUITests` scheme, then `Cmd + U`

### Mock Data

All domain entities include static mock factories for previews and testing:

- `Patient.mockPatient` / `Patient.mockPatients`
- `Appointment.mockAppointment` / `Appointment.mockAppointments`
- `Doctor.mockDoctor` / `Doctor.mockDoctors`
- `VitalReading.mockReadings(for:days:)`
- `VitalSummary.mockSummaries`
- `Prescription.mockPrescription` / `Prescription.mockPrescriptions`
- `SymptomAnalysis.mockAnalysis` / `SymptomAnalysis.mockAnalyses`

---

## Disclaimer

**This application is for educational and portfolio demonstration purposes only. It is NOT intended for actual medical use, diagnosis, or treatment. Always consult with qualified healthcare professionals for medical advice.**

---

<div align="center">

Built by [Preethi Penchala](https://github.com/preethipenchala)

</div>
