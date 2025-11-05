# ⚡ QUICK START - Flutter UKK Project Management

## ✅ PROJECT SUDAH LENGKAP!

**Semua 22 file Flutter sudah dibuat** dengan perbaikan handling response backend:
- Backend mengirim `status: "success"` bukan `success: true`
- Semua service sudah disesuaikan untuk handle response yang benar

---

## 🎯 Langkah Cepat (5 Menit!)

### 1️⃣ Konfigurasi Base URL (30 detik)

**Buka file:** `lib/utils/constants.dart`

**Pilih salah satu sesuai device:**

```dart
// ✅ UNTUK CHROME/WEB (Default - Sudah benar)
static const String baseUrl = 'http://localhost:8000';

// ✅ UNTUK ANDROID EMULATOR (Ganti jika pakai emulator)
// static const String baseUrl = 'http://10.0.2.2:8000';

// ✅ UNTUK HP ANDROID/iOS (Ganti dengan IP komputer)
// static const String baseUrl = 'http://192.168.1.100:8000';
```

---

### 2️⃣ Start Backend PHP (1 menit)

Buka PowerShell terminal, jalankan:

```powershell
cd C:\laragon\www\UKK-api
php -S localhost:8000
```

✅ **Lihat output:**
```
PHP 8.x Development Server (http://localhost:8000) started
```

⚠️ **BIARKAN TERMINAL INI TETAP RUNNING!**

---

### 3️⃣ Run Flutter App (1 menit)

Buka PowerShell terminal BARU (jangan tutup yang PHP!):

```powershell
cd C:\ukk_project_management
flutter run -d chrome
```

✅ **Tunggu build selesai** (~30-60 detik)

Browser akan otomatis terbuka!

---

### 4️⃣ Login & Test! (2 menit)

**Login dengan:**
```
Username: hakazen  (atau akun lain yang ada di database)
Password: (password akun tersebut)
```

**ATAU Register akun baru!**

---

## 🎮 Testing Checklist

### Dashboard ✅
- [ ] Lihat Time Tracking cards
- [ ] Lihat Task Statistics
- [ ] Scroll ke New Tasks
- [ ] Tap task → Lihat detail
- [ ] Pull to refresh

### Tasks ✅
- [ ] Tap bottom nav "Tasks"
- [ ] Filter by status
- [ ] Tap task → Detail
- [ ] Update status task

### Notifications ✅
- [ ] Tap bottom nav "Notifications"
- [ ] Lihat notifikasi
- [ ] Mark as read
- [ ] Filter read/unread

### Profile ✅
- [ ] Tap bottom nav "Profile"
- [ ] Lihat user info
- [ ] Tap "Edit Profile"
- [ ] Save changes
- [ ] Logout

---

## ✅ PERBAIKAN YANG SUDAH DITERAPKAN

### 🐛 Fix: Login Tidak Redirect ke Dashboard

**Masalah Awal:**
- Login berhasil tapi tidak pindah ke dashboard
- Toast "Login successful" muncul tapi tetap di login screen

**Root Cause:**
Backend PHP mengirim response:
```json
{
  "status": "success",  // ← Bukan "success": true
  "message": "Login berhasil",
  "data": {
    "token": "...",
    "user": {...}
  }
}
```

**Solusi yang Diterapkan:**

1. **auth_service.dart** - Handle `status: "success"`:
```dart
// SEBELUM (SALAH):
if (response['success'] == true) { ... }

// SESUDAH (BENAR):
if (response['status'] == 'success') { ... }
```

2. **Semua Services** diupdate:
- `auth_service.dart` ✅
- `api_service.dart` ✅
- Semua screens ✅

3. **Data Parsing** diperbaiki:
```dart
// Ambil data dari response['data']
final data = response['data'];
final token = data['token'];
final userData = data['user'];
```

---

## 📚 FILE YANG SUDAH DIBUAT (22 Files)

### Utils (2 files)
✅ `lib/utils/constants.dart` - API endpoints
✅ `lib/utils/theme.dart` - App theme & colors

### Models (4 files)
✅ `lib/models/user_model.dart`
✅ `lib/models/task_model.dart`
✅ `lib/models/notification_model.dart`
✅ `lib/models/project_model.dart`

### Services (3 files)
✅ `lib/services/storage_service.dart` - SharedPreferences
✅ `lib/services/api_service.dart` - HTTP client
✅ `lib/services/auth_service.dart` - Authentication

### Widgets (4 files)
✅ `lib/widgets/custom_button.dart`
✅ `lib/widgets/custom_text_field.dart`
✅ `lib/widgets/task_card.dart`
✅ `lib/widgets/notification_card.dart`

### Screens (8 files)
✅ `lib/screens/auth/login_screen.dart`
✅ `lib/screens/auth/register_screen.dart`
✅ `lib/screens/home/home_screen.dart`
✅ `lib/screens/task/task_list_screen.dart`
✅ `lib/screens/task/task_detail_screen.dart`
✅ `lib/screens/notification/notification_screen.dart`
✅ `lib/screens/profile/profile_screen.dart`
✅ `lib/screens/profile/edit_profile_screen.dart`

### Main (1 file)
✅ `lib/main.dart` - Entry point dengan auto-login

---

## 🐛 Troubleshooting

### ❌ "Connection refused"
```
✅ Cek PHP server running: http://localhost:8000
✅ Cek baseUrl di lib/utils/constants.dart
```

### ❌ Login berhasil tapi tidak pindah
```
✅ SUDAH DIPERBAIKI! Backend response handling sudah disesuaikan
✅ Restart aplikasi: flutter run -d chrome
```

### ❌ Build error
```powershell
flutter clean
flutter pub get
flutter run -d chrome
```

---

## 🎊 SELESAI!

**Aplikasi Flutter UKK Project Management LENGKAP dengan:**

✅ 22 file Flutter
✅ JWT Authentication  
✅ Response backend handling yang benar (`status: "success"`)
✅ Dashboard dengan time tracking
✅ Task management
✅ Notifications
✅ Profile management
✅ Material Design 3 UI
✅ Auto-login
✅ Pull-to-refresh

**2 Terminal Running:**
1. ✅ Terminal 1: PHP Server (`php -S localhost:8000`)
2. ✅ Terminal 2: Flutter App (`flutter run -d chrome`)

**Happy Coding! 🚀**
