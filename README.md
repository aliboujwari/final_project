# File Manager - Flutter Mobile Application

A fully functional mobile application for managing files and folders, built with Flutter and Firebase.

## Features

### Week 1: UI Foundation
- **Material Design 3**: Modern UI with Light and Dark mode support.
- **Custom Design System**: Cohesive color palette and typography (Google Fonts).
- **Component Library**: 5+ reusable widgets (FileCard, FolderCard, BreadcrumbBar, etc.).
- **Data Modeling**: Robust models for files and folders with JSON serialization.

### Week 2: State Management & Backend
- **Firebase Auth**: Secure Email/Password authentication.
- **Cloud Firestore**: Real-time data synchronization for file metadata.
- **Firebase Storage**: Secure file uploads and storage.
- **Provider**: Efficient state management for Auth, Files, and Theme.

### Week 3: Advanced Features
- **Search & Filtering**: Real-time search functionality.
- **File Sharing**: Ability to share files and folders with other apps.
- **Performance**: Image caching and optimized list rendering.

## Setup Instructions

1. **Clone the repository**:
   ```bash
   git clone <repository-url>
   ```

2. **Install dependencies**:
   ```bash
   flutter pub get
   ```

3. **Firebase Configuration**:
   - Create a project at [Firebase Console](https://console.firebase.google.com/).
   - Add an Android app and download `google-services.json`.
   - Place `google-services.json` in `android/app/`.
   - Enable Auth, Firestore, and Storage.

4. **Run the app**:
   ```bash
   flutter run
   ```

## Technical Stack
- **Framework**: Flutter
- **Language**: Dart
- **Backend**: Firebase (Auth, Firestore, Storage)
- **State Management**: Provider
- **UI**: Material 3, Google Fonts
