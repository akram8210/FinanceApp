# Household Expense Tracker AI

A production-ready cross-platform personal finance application built with Flutter and Firebase.

## Features

- **Dashboard**: Overview of income, expenses, savings, and visual charts
- **Income Management**: Track multiple income sources with reusable templates
- **Expense Tracking**: Manage expenses with categories and payment methods
- **Fixed Monthly Items**: Handle recurring income and expenses
- **Savings Goals**: Track progress towards financial goals
- **Reports**: Monthly and yearly financial reports with export functionality
- **AI Tips**: Rule-based financial insights and recommendations
- **Multi-language Support**: English, Arabic, and Swedish with RTL layout
- **Theme Options**: Light, Dark, and System default themes
- **Responsive Design**: Works on mobile, tablet, and desktop

## Tech Stack

- **Frontend**: Flutter (Dart)
- **Backend**: Firebase (Authentication + Firestore)
- **State Management**: Riverpod
- **UI Framework**: Material Design 3

## Getting Started

### Prerequisites

- Flutter SDK
- Firebase account with a project configured

### Installation

1. Clone the repository
2. Run `flutter pub get` to install dependencies
3. Set up Firebase configuration files (google-services.json for Android, GoogleService-Info.plist for iOS)
4. Run the application with `flutter run`

### Firebase Configuration

1. Create a new Firebase project at [Firebase Console](https://console.firebase.google.com)
2. Add an Android and/or iOS app to your project
3. Download the configuration files:
   - `google-services.json` for Android (place in `android/app/`)
   - `GoogleService-Info.plist` for iOS (place in `ios/Runner/`)
4. Enable Firebase Authentication (Email/Password provider)
5. Set up Firestore database with appropriate security rules

## Project Structure

```
lib/
├── main.dart
├── models/           # Data models
├── providers/        # Riverpod state management
├── screens/          # UI screens
├── services/         # Business logic and API services
├── utils/            # Utility functions
└── widgets/          # Reusable UI components
```

## Security Rules for Firestore

The application expects the following security rules to ensure users can only access their own data:

```
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /users/{userId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
      
      match /incomes/{incomeId} {
        allow read, write: if request.auth != null && request.auth.uid == userId;
      }
      
      match /expenses/{expenseId} {
        allow read, write: if request.auth != null && request.auth.uid == userId;
      }
      
      match /fixedItems/{fixedItemId} {
        allow read, write: if request.auth != null && request.auth.uid == userId;
      }
      
      match /savingsGoals/{goalId} {
        allow read, write: if request.auth != null && request.auth.uid == userId;
        
        match /savingsTransactions/{transactionId} {
          allow read, write: if request.auth != null && request.auth.uid == userId;
        }
      }
      
      match /templates/{templateId} {
        allow read, write: if request.auth != null && request.auth.uid == userId;
      }
      
      match /userSettings/{settingsId} {
        allow read, write: if request.auth != null && request.auth.uid == userId;
      }
    }
  }
}
```

## Contributing

Pull requests are welcome. For major changes, please open an issue first to discuss what you would like to change.

## License

[MIT](https://choosealicense.com/licenses/mit/)