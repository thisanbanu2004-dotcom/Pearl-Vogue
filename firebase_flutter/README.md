# Pearl Vogue — Firebase Integration Guide

## What's connected

| Screen | Firebase Service |
|---|---|
| Splash | **Auth** — auto-routes based on sign-in state |
| Login | **Auth** — email/password + Google Sign-In + password reset |
| Register | **Auth** — creates account + **Firestore** user document |
| Home | **Firestore** — loads products in real time, syncs wishlist |
| Product Detail | **Storage** — loads product image via URL; **Firestore** — wishlist toggle |
| Cart | **Firestore** — cart synced per user (`users/{uid}/cart`) |
| Profile | **Auth** — displays real name/email/photo; **Firestore** — order count |
| Orders | **Firestore** — placed orders saved to `orders` collection |

---

## Step-by-step Firebase Setup

### 1. Create a Firebase project
1. Go to [console.firebase.google.com](https://console.firebase.google.com)
2. Click **Add project** → give it a name (e.g. `pearl-vogue`)
3. Disable Google Analytics if you don't need it → **Create project**

### 2. Enable Authentication
1. In the Firebase console → **Authentication** → **Get started**
2. Enable **Email/Password**
3. Enable **Google** (set your support email)

### 3. Enable Firestore
1. **Firestore Database** → **Create database**
2. Start in **test mode** (change rules before production)
3. Choose a region close to your users

### 4. Enable Firebase Storage
1. **Storage** → **Get started**
2. Start in **test mode**

### 5. Register your apps
- **Android**: Add app → enter package name (e.g. `com.example.pearl_vogue`) → download `google-services.json` → place in `android/app/`
- **iOS**: Add app → enter bundle ID → download `GoogleService-Info.plist` → place in `ios/Runner/`
- **Web**: Add app → copy config values

### 6. Generate firebase_options.dart (recommended)
```bash
# Install FlutterFire CLI once
dart pub global activate flutterfire_cli

# In your project root
flutterfire configure
```
This automatically generates `lib/firebase_options.dart` with your real config.

**OR** manually replace the placeholder values in `lib/firebase_options.dart`.

### 7. Android — add google-services plugin
In `android/build.gradle` (project level):
```gradle
dependencies {
    classpath 'com.google.gms:google-services:4.4.0'
}
```
In `android/app/build.gradle`:
```gradle
apply plugin: 'com.google.gms.google-services'
```

### 8. iOS — add GoogleService-Info.plist
Drag `GoogleService-Info.plist` into Xcode under `Runner/` (check "Copy items if needed").

---

## Firestore Data Structure

```
/products/{productId}
  name, price, image, rating, sizes[], colours[], category, isFavourite

/users/{uid}
  uid, email, displayName, photoUrl, createdAt
  /cart/{productId}
    productId, productName, productImage, productPrice, quantity, selectedSize, selectedColour
  /wishlist/{productId}
    productId, addedAt

/orders/{orderId}
  userId, items[], total, status, createdAt
```

---

## Production Firestore Rules (replace test mode rules)

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Products readable by all, writable only by admins
    match /products/{id} {
      allow read: if true;
      allow write: if false; // manage via Firebase Console or Admin SDK
    }
    // Users can only access their own data
    match /users/{uid}/{document=**} {
      allow read, write: if request.auth != null && request.auth.uid == uid;
    }
    // Orders readable/writable by owner
    match /orders/{orderId} {
      allow read: if request.auth != null && resource.data.userId == request.auth.uid;
      allow create: if request.auth != null;
    }
  }
}
```

---

## Run the app

```bash
flutter pub get
flutter run
```
