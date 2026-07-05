# NBFC Demo App

A Flutter-based demo application for an NBFC (Non-Banking Financial Company), showcasing a modern financial services interface with a clean user experience. This project is intended for demonstration, development, and UI evaluation purposes.

---

## Domain Settings

The domain configuration is located in:

```text
lib/services/me_send_service.dart
```

Configure the following variables based on the environment:

| Environment | `sandbox` | `developmentHost` | Domain |
|------------|-----------|-------------------|--------|
| AI Environment | `true` | `false` | `.ai` |
| Production | `false` | `false` | `.net` |
| Development Host | `true` or `false` | `true` | `.co.in` |

### Notes

- When `developmentHost` is set to `true`, it overrides the value of `sandbox`.
- If `developmentHost` is `false`:
  - `sandbox = true` uses the `.ai` domain.
  - `sandbox = false` uses the `.net` domain.
  
---

# Features

* Modern Flutter UI
* Dashboard
* Loan Management Screens
* Customer Profile
* Notifications
* Responsive Design
* Firebase Push Notifications
* Local Notifications
* Smooth Animations

---

# Tech Stack

## Frontend

* Flutter
* Dart

## State Management

* Provider

## Navigation

* Go Router

## Backend Services

* Firebase Core
* Firebase Cloud Messaging
* Flutter Local Notifications

## UI Libraries

* Google Fonts
* Lottie
* Shimmer
* FL Chart

---

# Prerequisites

Install the following before running the project:

* Flutter SDK (latest stable)
* Android Studio
* Android SDK
* Java 17
* VS Code (optional)

Verify your installation:

```bash
flutter doctor
```

---

# Installation

Clone the repository:

```bash
git clone <repository-url>
cd nbfc
```

Install dependencies:

```bash
flutter pub get
```

---

# Firebase Configuration

If Firebase configuration files are not included in the repository, add them before running the application.

## Android

Place:

```text
android/app/google-services.json
```

## iOS

Place:

```text
ios/Runner/GoogleService-Info.plist
```

---

# Running the Application

Run on a connected device or emulator:

```bash
flutter run
```

List available devices:

```bash
flutter devices
```

Run on a specific device:

```bash
flutter run -d <device-id>
```

---

# Build APK

Debug APK:

```bash
flutter build apk --debug
```

Release APK:

```bash
flutter build apk --release
```

Generated APK:

```text
build/app/outputs/flutter-apk/
```

---

# Build App Bundle

```bash
flutter build appbundle
```

Generated AAB:

```text
build/app/outputs/bundle/release/
```

---

# Project Structure

```text
lib/
├── main.dart
├── firebase_options.dart
├── screens/
├── widgets/
├── models/
├── services/
├── providers/
├── utils/
└── routes/
```

---

# Required Files

The following files may not be included in the repository and should be provided if required:

## Firebase

```text
android/app/google-services.json
ios/Runner/GoogleService-Info.plist
```

## Release Signing (Release Builds Only)

```text
android/key.properties
android/app/*.jks
```

---

# Useful Commands

Clean the project:

```bash
flutter clean
```

Install dependencies:

```bash
flutter pub get
```

Analyze project:

```bash
flutter analyze
```

Run tests:

```bash
flutter test
```

---

# Troubleshooting

If dependencies fail:

```bash
flutter clean
flutter pub get
```

Verify Flutter installation:

```bash
flutter doctor
```

If Android build fails, ensure:

* Java 17 is installed
* Android SDK is configured correctly
* Firebase configuration files have been added (if required)

---

# Disclaimer

This project is intended for demonstration and development purposes only. It does not connect to production financial systems and should not be used for real financial transactions.

---

# License

This project is provided for demonstration and evaluation purposes only.

---

# Event Analytics

* loan_amount_page_exited
params: amount, tenure, success

* loan_check_eligibility_clicked
params: amount, tenure, success

* loan_send_otp_page_exited
params: success

* loan_send_otp_clicked
params: success

* loan_verify_otp_clicked
params: success

* loan_personal_details_page_exited
params: success

* loan_personal_details_continue_clicked
params: gender, dob, success

* loan_kyc_page_exited
params: success

* loan_kyc_proceed_clicked
params: success

* loan_pan_verify_clicked
params: success

* loan_aadhaar_otp_send_clicked
params: success

* loan_aadhaar_verify_clicked
params: success

* loan_photo_id_verify_clicked
params: success

* loan_employment_page_exited
params: success

* loan_employment_continue_clicked
params: employment_type, salary, success

* loan_specific_details_page_exited
params: success

* loan_bike_details_submit_clicked (Bike loan path)
params: brand, success

* loan_specific_details_submit_clicked (other loan types)
params: brand, success

* loan_bank_details_submit_clicked
params: success

* loan_offer_accept_clicked
params: none

* loan_offer_modify_amount_clicked
params: none

* loan_review_confirm_clicked
params: success

* loan_review_edit_section_clicked
params: section

* loan_agreement_terms_toggled
params: checked

* loan_agreement_esign_clicked
params: none

* loan_agreement_esign_confirmed
params: success

* loan_success_track_application_clicked
params: none

* loan_success_download_agreement_clicked
params: none

* loan_success_back_to_home_clicked
params: none

* check eligibility button - amount, tenure, success(yes or no)
* send otp button - success(yes or no)
* Personal details save & continue button - gender, dob
* verify pan button - success (yes or no)
* verify aadhaar no. - success (yes or no)
* Photo ID - success (yes or no)
* Employment Income - employment type, salary
* bank details
* accept offer
* bike details(vary as per the the loan type) - brand
* review 
* loan agreement 
* success page

* refer a friend
* share and refer button

* Edit profile
* edit button
