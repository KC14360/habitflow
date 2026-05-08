# Firebase Setup Guide for HabitFlow

## Prerequisites
- A Google account
- Flutter SDK installed
- Firebase CLI installed (`npm install -g firebase-tools`)
- FlutterFire CLI installed (`dart pub global activate flutterfire_cli`)

## Step 1: Create Firebase Project

1. Go to [Firebase Console](https://console.firebase.google.com)
2. Click **"Add Project"**
3. Name it **"HabitFlow"** (or any name you prefer)
4. Disable Google Analytics (optional for MVP)
5. Click **"Create Project"**

## Step 2: Configure Firebase for Flutter

1. Login to Firebase CLI:
   ```bash
   firebase login
   ```

2. Navigate to the project directory:
   ```bash
   cd /Users/macbookpro/Habistats/habitflow
   ```

3. Run FlutterFire configure:
   ```bash
   flutterfire configure
   ```
   - Select your Firebase project
   - Choose platforms: **iOS** and **Android**
   - This will auto-generate `firebase_options.dart`

4. Update `lib/main.dart` to use the generated options:
   ```dart
   import 'firebase_options.dart';
   
   await Firebase.initializeApp(
     options: DefaultFirebaseOptions.currentPlatform,
   );
   ```

## Step 3: Enable Authentication

1. In Firebase Console → **Authentication** → **Sign-in method**
2. Enable **Email/Password**
3. Enable **Google** (optional)
   - For Google Sign-In on iOS, download `GoogleService-Info.plist` and add to `ios/Runner/`
   - For Android, the SHA-1 fingerprint must be added to Firebase project settings

## Step 4: Set Up Firestore

1. In Firebase Console → **Firestore Database**
2. Click **"Create Database"**
3. Start in **test mode** (for development)
4. Choose a region close to your users
5. Once created, go to **Rules** tab and paste the contents of `firestore.rules`

## Step 5: Set Up Cloud Messaging (Optional)

1. In Firebase Console → **Cloud Messaging**
2. For iOS: Upload APNs authentication key
   - Go to Apple Developer → Certificates, Identifiers & Profiles
   - Create an APNs Auth Key
   - Upload to Firebase Console

## Step 6: Run the App

```bash
# Get dependencies
flutter pub get

# Run on iOS Simulator
flutter run -d ios

# Run on Android Emulator
flutter run -d android

# Run on Chrome (web)
flutter run -d chrome
```

## Step 7: Deploy Firestore Rules

```bash
firebase deploy --only firestore:rules
```

## Troubleshooting

### iOS Build Issues
```bash
cd ios
pod install
cd ..
flutter clean
flutter pub get
```

### Android Build Issues
- Ensure `minSdkVersion` is at least 21 in `android/app/build.gradle`
- Add `multiDexEnabled true` if needed

### Firebase Connection Issues
- Verify `firebase_options.dart` exists in `lib/`
- Ensure `google-services.json` is in `android/app/`
- Ensure `GoogleService-Info.plist` is in `ios/Runner/`
