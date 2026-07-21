# Setup Google OAuth 2.0 untuk Flutter App HydroSmart

Panduan lengkap untuk mengintegrasikan Google OAuth 2.0 ke dalam aplikasi Flutter.

## 1. Persiapan di Google Cloud Console

### 1.1 Membuat Project di Google Cloud Console
1. Kunjungi [Google Cloud Console](https://console.cloud.google.com/)
2. Buat project baru atau gunakan project yang sudah ada
3. Di menu hamburger, cari "APIs & Services" → "Credentials"

### 1.2 Setup OAuth Consent Screen
1. Buka "OAuth consent screen" di sidebar kiri
2. Pilih "External" untuk user type
3. Isi form berikut:
   - **App name**: HydroSmart IoT
   - **User support email**: email Anda
   - **Developer contact information**: email Anda
4. Lanjutkan ke langkah berikutnya dan tambahkan scope:
   - `openid`
   - `email`
   - `profile`

### 1.3 Membuat OAuth 2.0 Client ID
1. Di "Credentials", klik "Create Credentials" → "OAuth client ID"
2. Pilih "Android" untuk aplikasi seluler
3. Untuk mendapatkan **SHA-1 Fingerprint**:
   ```bash
   # Navigasi ke folder project Android
   cd android
   
   # Dapatkan SHA-1 untuk debug
   ./gradlew signingReport
   ```
4. Copy **SHA-1 fingerprint** dari output command di atas
5. Masukkan SHA-1 dan package name (`com.example.monitoring_air`)
6. Dapatkan **Client ID** yang digenerate

## 2. Konfigurasi Android

### 2.1 Update `build.gradle` (Project Level)
```gradle
buildscript {
    dependencies {
        // Google Services plugin
        classpath 'com.google.gms:google-services:4.3.15'
    }
}
```

### 2.2 Update `build.gradle.kts` (App Level)
Sudah ditambahkan dependency:
- `google_sign_in: ^6.2.0`
- `shared_preferences: ^2.2.2`

## 3. Konfigurasi iOS (Opsional)

### 3.1 Update `ios/Podfile`
Uncomment atau tambahkan:
```ruby
platform :ios, '11.0'
```

### 3.2 Update `ios/Runner/Info.plist`
Tambahkan:
```xml
<key>GIDClientID</key>
<string>YOUR_IOS_CLIENT_ID</string>
```

## 4. Struktur Kode yang Sudah Ditambahkan

### 4.1 Model User (`lib/features/auth/data/models/user.dart`)
```dart
class User {
  final String id;
  final String email;
  final String? displayName;
  final String? photoUrl;
  
  // Metode untuk konversi JSON
}
```

### 4.2 Auth Service (`lib/features/auth/data/services/auth_service.dart`)
Handles:
- Google Sign-In
- Sign Out
- User persistence dengan SharedPreferences
- Session management

### 4.3 Login Screen yang Diupdate
- Menampilkan loading state saat login
- Handling error dengan SnackBar
- Hanya bisa login dengan Google OAuth 2.0

### 4.4 Splash Screen yang Diupdate
- Mengecek apakah user sudah login
- Jika login, langsung ke dashboard
- Jika belum login, ke halaman login

## 5. Testing

### 5.1 Run Aplikasi
```bash
cd mobile/monitoring_air
flutter pub get
flutter run
```

### 5.2 Test Flow
1. Aplikasi akan menampilkan splash screen
2. Jika belum login, otomatis ke halaman login
3. Klik "Lanjutkan dengan Google"
4. Pilih akun Google
5. Jika berhasil, otomatis ke dashboard
6. User data disimpan secara lokal dengan SharedPreferences

## 6. Menambahkan Logout (Profile Screen)

Untuk menambahkan logout di profile screen, gunakan:
```dart
final authService = AuthService();
await authService.signOut();
Navigator.pushReplacementNamed(context, AppRoutes.login);
```

## 7. Troubleshooting

### Error: "Google Sign In Error"
- Pastikan SHA-1 fingerprint sudah benar di Google Cloud Console
- Pastikan package name sesuai di `build.gradle.kts`
- Clear cache: `flutter clean && flutter pub get`

### Error: "Plugin not found"
```bash
flutter pub get
flutter pub upgrade google_sign_in
```

### Error: "OAuth configuration not found"
- Pastikan sudah setup di Google Cloud Console
- Tunggu beberapa menit agar konfigurasi terefleksi

## 8. Security Notes

- User data disimpan secara lokal di device dengan SharedPreferences
- Untuk production, sebaiknya gunakan secure storage seperti flutter_secure_storage
- Pastikan untuk validasi user di backend sebelum memberikan akses ke API

## 9. Integrasi dengan Backend

Untuk mengirim user info ke backend:
```dart
final user = authService.getCurrentUser();
// Get Google auth token
final googleAuth = await user.authentication;
final idToken = googleAuth.idToken;

// Kirim ke backend untuk validasi
// Backend harus verify token dengan Google
```

## Resources
- [Google Sign-In for Flutter](https://pub.dev/packages/google_sign_in)
- [Google Cloud Console](https://console.cloud.google.com/)
- [OAuth 2.0 Documentation](https://developers.google.com/identity/protocols/oauth2)
