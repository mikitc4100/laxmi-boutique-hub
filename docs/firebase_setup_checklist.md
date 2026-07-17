# Firebase setup checklist

## Firebase Console
- [ ] Create a Firebase project for Laxmi Boutique.
- [ ] Register an Android app with package name `com.example.laxmi_boutique`.
- [ ] Register an iOS app with bundle id `com.example.laxmi_boutique`.
- [ ] Download `google-services.json` and place it in `android/app/`.
- [ ] Download `GoogleService-Info.plist` and place it in `ios/Runner/`.
- [ ] Enable Firestore Database.
- [ ] Enable Firebase Storage.
- [ ] Enable Authentication and turn on Phone Number sign-in.
- [ ] Enable Firebase Cloud Messaging.
- [ ] Add the web app if needed later for admin usage.

## Firestore collections
- [ ] `customers`
- [ ] `orders`
- [ ] `designs`
- [ ] `categories`
- [ ] `notifications`

## Firestore security rules
- [ ] Customers may only read documents they own.
- [ ] Owners may read and write all collections.
- [ ] Order access is restricted by customer UID or phone number.

## Storage structure
- [ ] `designs/images/{fileName}`
- [ ] `designs/thumbnails/{fileName}`

## App configuration
- [ ] Replace placeholder values in `lib/firebase_options.dart`.
- [ ] Replace placeholder values in `android/app/google-services.json`.
- [ ] Run `flutter pub get`.
- [ ] Run `flutter run` after the console setup is complete.
