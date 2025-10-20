# Authentication System

This authentication system provides username/password login with auto-login functionality and persistent storage.

## Features

- **Email/Password Authentication**: Users can sign in with their email and password
- **Auto-Login**: Users are automatically signed in on app restart if they previously logged in
- **Persistent Storage**: User credentials and auth data are securely stored
- **Social Login**: Support for Google and Microsoft sign-in (existing functionality)
- **Auth Guards**: Protected routes that require authentication
- **State Management**: Centralized auth state with Riverpod

## API Integration

The system integrates with your authentication API:

### Request Format
```json
{
  "email": "user@example.com",
  "password": "password123",
  "fcmToken": "dxz7e-JqTsGGsSt0OJYl0S:APA91bG_bN9acqThgC17lVfkjGPl_XqQYUhyuXgOfJVcaovDuYt5qL51vkJKHsBGJBlRsZu7-XfVYXJLEC9TPecWyhudpuPY5D_YDvF-4hZrYxJAiWCc11M"
}
```

### Response Format
```json
{
  "extensionId": 1234,
  "secret": "abc123xyz",
  "sipServer": {
    "id": 1,
    "serverUrl": "sip.example.com",
    "ip": "192.168.1.100",
    "location": "New York"
  },
  "user": {
    "id": 1,
    "email": "user@example.com",
    "name": "John Doe"
  }
}
```

## Usage

### 1. Sign In
```dart
final authNotifier = ref.read(authNotifierProvider.notifier);
await authNotifier.signIn(email, password);
```

### 2. Check Auth State
```dart
final authState = ref.watch(authNotifierProvider);
if (authState.isAuthenticated) {
  // User is logged in
  final userData = authState.authData;
}
```

### 3. Sign Out
```dart
final authNotifier = ref.read(authNotifierProvider.notifier);
await authNotifier.signOut();
```

### 4. Auto-Login
The system automatically attempts to sign in users with saved credentials on app startup.

## File Structure

```
lib/features/auth/
├── domain/
│   ├── auth_models.dart          # Data models for API
│   └── user_entity.dart         # User entity (existing)
├── infrastructure/
│   ├── auth_api_service.dart    # API service
│   ├── auth_storage_service.dart # Secure storage
│   ├── auth_repository.dart     # Main repository
│   └── firebase_auth_repository.dart # Firebase auth (existing)
├── application/
│   ├── auth_notifier.dart       # State management
│   └── auth_guard.dart          # Route protection
└── presentation/
    └── pages/
        ├── sign_in_page.dart     # Updated sign-in page
        └── splash_page.dart      # Updated splash page
```

## Configuration

The API is configured to use:
- **Base URL**: `https://99text.com`
- **Endpoint**: `/sip/server/extension/login`
- **Method**: POST
- **Headers**: 
  - `accept: application/json`
  - `Content-Type: application/json`

## Security

- User credentials are stored securely using `flutter_secure_storage`
- FCM tokens are automatically included in authentication requests
- Auto-login attempts are made with saved credentials
- All auth data is cleared on sign out

## Integration

The authentication system is integrated with:
- App routing (protected routes)
- Settings page (user info display and logout)
- Splash screen (auto-login check)
- State management (Riverpod providers)
