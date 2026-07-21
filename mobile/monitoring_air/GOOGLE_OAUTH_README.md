# Google OAuth 2.0 Implementation - HydroSmart Mobile App

Implementasi lengkap Google OAuth 2.0 telah ditambahkan ke aplikasi Flutter HydroSmart.

## 📋 Yang Telah Ditambahkan

### 1. **Dependencies Baru** (pubspec.yaml)
```yaml
google_sign_in: ^6.2.0       # Google Sign-In
shared_preferences: ^2.2.2   # Local storage untuk user data
```

### 2. **Fitur Authentication**
- ✅ Login dengan Google OAuth 2.0
- ✅ Penyimpanan user data secara lokal
- ✅ Auto-login jika user sudah authenticated
- ✅ User profile display dengan data Google
- ✅ Logout dengan confirmation dialog
- ✅ Loading states & error handling

### 3. **Struktur File Baru**

```
lib/features/auth/
├── data/
│   ├── models/
│   │   └── user.dart                 # User model
│   └── services/
│       └── auth_service.dart         # Authentication service
└── presentation/
    └── login_screen.dart             # Updated login screen
```

## 🔧 Konfigurasi yang Diperlukan

### Step 1: Dapatkan SHA-1 Fingerprint
```bash
cd android
./gradlew signingReport
```

Copy **SHA-1 fingerprint** dari output (untuk Android debug).

### Step 2: Setup Google Cloud Console
1. Buka [Google Cloud Console](https://console.cloud.google.com/)
2. Buat atau pilih project
3. Buka "APIs & Services" → "Credentials"
4. Setup OAuth consent screen:
   - App name: HydroSmart IoT
   - Scopes: `openid`, `email`, `profile`
5. Buat OAuth 2.0 Client ID for Android:
   - Package name: `com.example.monitoring_air`
   - SHA-1 fingerprint: paste hasil dari Step 1
6. Dapatkan **Client ID** yang digenerate

### Step 3: Instalasi Dependencies
```bash
cd mobile/monitoring_air
flutter pub get
```

## 🚀 Cara Menggunakan

### Login Flow
1. App akan menampilkan splash screen
2. Jika belum login → Login screen muncul
3. Klik "Lanjutkan dengan Google"
4. Pilih Google account
5. Jika sukses → Redirect ke dashboard otomatis
6. User data disimpan lokal

### Logout
Di Profile screen:
1. Scroll ke bawah
2. Klik tombol "Logout"
3. Konfirmasi logout
4. Redirect ke login screen

### Cek User Data
```dart
final authService = AuthService();
final user = authService.getCurrentUser();

print('Email: ${user?.email}');
print('Name: ${user?.displayName}');
print('Photo: ${user?.photoUrl}');
```

## 📁 File yang Dimodifikasi

1. **pubspec.yaml**
   - Tambahan google_sign_in & shared_preferences

2. **lib/main.dart**
   - Initialize AuthService saat app start

3. **lib/features/auth/presentation/login_screen.dart**
   - Implementasi Google OAuth 2.0
   - Loading & error handling

4. **lib/features/splash/presentation/splash_screen.dart**
   - Auto-check login status
   - Route ke dashboard/login sesuai status

5. **lib/features/profile/presentation/profile_screen.dart**
   - Display user info dari Google
   - Implementasi logout

## 🔐 Security Notes

- User data disimpan di device dengan SharedPreferences
- Untuk production, gunakan `flutter_secure_storage` untuk data sensitif
- Always validate user di backend sebelum akses API
- Store & validate Google ID token di backend

## 📚 Dokumentasi Lengkap

Lihat file **OAUTH_SETUP_GUIDE.md** untuk guide setup lengkap dan troubleshooting.

## ⚙️ Troubleshooting

### Error: "Google Sign In Error"
```bash
# Clear cache dan reinstall
flutter clean
flutter pub get
flutter run
```

### Error: "Plugin not found"
```bash
flutter pub upgrade google_sign_in
```

### SHA-1 fingerprint tidak match
- Pastikan menggunakan debug keystore
- Re-run: `./gradlew signingReport`
- Pastikan package name di build.gradle.kts sesuai

## 🧪 Testing

```bash
# Install deps
flutter pub get

# Run app
flutter run

# Test flow:
# 1. Lihat splash screen
# 2. Login dengan Google account
# 3. Verifikasi user data di profile
# 4. Test logout
```

## 📝 Service Methods

```dart
// Sign in dengan Google
final user = await authService.signInWithGoogle();

// Sign out
await authService.signOut();

// Get current user
final user = authService.getCurrentUser();

// Check if logged in
bool isLoggedIn = authService.isLoggedIn();
```

## 🎯 Next Steps

1. Setup Google OAuth 2.0 di Google Cloud Console
2. Dapatkan SHA-1 fingerprint
3. Run `flutter pub get`
4. Test login flow
5. Integrate dengan backend API (optional)
6. Setup for iOS jika diperlukan

---

**Status**: ✅ Implementasi Selesai
**Version**: 1.0.0
**Date**: May 2026
