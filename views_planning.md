# Views Planning — Register, Login, Get Profile, Update Profile

## Dokumen Instruksi Implementasi

Dokumen ini adalah panduan lengkap untuk mengimplementasikan 4 halaman view di folder `lib/views/`.
Semua file yang direferensikan sudah ada di proyek. **Jangan membuat file model atau service baru.** Gunakan yang sudah ada.

---

## KONTEKS PROYEK

### Base URL & Dio Client
- Base URL: `https://absensib1.mobileprojp.com`  (dari `lib/services/dio_client.dart`)
- Dio Client sudah dikonfigurasi di `lib/services/dio_client.dart` dengan fungsi `createDioClient()`
- Interceptor sudah otomatis menambahkan header `Authorization: Bearer <token>` dari `TokenStorage`

### Token Storage (`lib/services/token_storage.dart`)
```dart
TokenStorage.saveToken(String token)   // simpan token
TokenStorage.getToken()                // ambil token (nullable)
TokenStorage.clearToken()              // hapus token (logout)
```

### Retrofit Service (`lib/services/auth_service.dart`)
```dart
@RestApi(baseUrl: 'https://absensib1.mobileprojp.com')
abstract class AuthService {
  factory AuthService(Dio dio, {String baseUrl}) = _AuthService;

  @POST('/api/register')
  Future<AuthResponse> register(@Body() Map<String, dynamic> body);

  @POST('/api/login')
  Future<AuthResponse> login(@Body() Map<String, dynamic> body);

  @GET('/api/profile')
  Future<ProfileResponse> getProfile();

  @PUT('/api/profile')
  Future<ProfileResponse> updateProfile(@Body() Map<String, dynamic> body);
}
```

### Model Yang Tersedia

**`lib/models/auth_response.dart`** — Response untuk Register & Login:
```dart
class AuthResponse {
  String? message;
  AuthData? data;     // data.token (String), data.user (UserModel)
}
```

**`lib/models/profile_response.dart`** — Response untuk Get Profile & Update Profile:
```dart
class ProfileResponse {
  String? message;
  UserModel? data;    // langsung UserModel
}
```

**`lib/models/user_model.dart`**:
```dart
class UserModel {
  int? id;
  String? name;
  String? email;
  dynamic emailVerifiedAt;
  DateTime? createdAt;
  DateTime? updatedAt;
}
```

### Dependencies Yang Sudah Tersedia (pubspec.yaml)
- `dio: ^5.9.2`
- `retrofit: ^4.9.2`
- `provider: ^6.1.5+1`
- `image_picker: ^1.2.2`
- `flutter_secure_storage: ^10.3.1`
- `json_annotation: ^4.12.0`

---

## STRUKTUR FILE YANG HARUS DIBUAT

```
lib/views/
├── auth/
│   ├── login_view.dart
│   └── register_view.dart
├── profile/
│   ├── profile_view.dart
│   └── edit_profile_view.dart
└── widgets/
    ├── custom_text_field.dart
    └── profile_avatar.dart
```

Total: **6 file baru** di dalam `lib/views/`.

---

## FILE 1: `lib/views/widgets/custom_text_field.dart`

### Deskripsi
Widget reusable `CustomTextField` berupa `TextFormField` yang dibungkus styling konsisten.

### Parameter (constructor)
| Parameter | Tipe | Wajib | Keterangan |
|---|---|---|---|
| `controller` | `TextEditingController` | Ya | Controller input |
| `label` | `String` | Ya | Label/hint text |
| `icon` | `IconData` | Ya | Ikon prefix |
| `obscureText` | `bool` | Tidak (default: `false`) | Untuk password |
| `keyboardType` | `TextInputType?` | Tidak | Tipe keyboard |
| `validator` | `String? Function(String?)?` | Tidak | Validator form |
| `onToggleObscure` | `VoidCallback?` | Tidak | Callback toggle mata untuk password |
| `isObscured` | `bool` | Tidak (default: `true`) | Status visibility password |

### Spesifikasi UI
- Gunakan `OutlineInputBorder` dengan `borderRadius: 12`
- Warna border default: `Colors.grey.shade300`
- Warna border focus: `Colors.blue.shade600`
- `prefixIcon` menggunakan parameter `icon`
- Jika `obscureText == true`, tambahkan `suffixIcon` berupa `IconButton` dengan icon mata (`Icons.visibility` / `Icons.visibility_off`) yang memanggil `onToggleObscure`
- `filled: true`, `fillColor: Colors.grey.shade50`

---

## FILE 2: `lib/views/widgets/profile_avatar.dart`

### Deskripsi
Widget reusable `ProfileAvatar` yang menampilkan foto profil dalam bentuk lingkaran dengan tombol edit opsional.

### Parameter (constructor)
| Parameter | Tipe | Wajib | Keterangan |
|---|---|---|---|
| `imageFile` | `File?` | Tidak | File gambar lokal (dari ImagePicker) |
| `imageUrl` | `String?` | Tidak | URL gambar dari server |
| `radius` | `double` | Tidak (default: `60`) | Ukuran radius lingkaran |
| `onTap` | `VoidCallback?` | Tidak | Callback saat avatar ditekan |
| `showEditIcon` | `bool` | Tidak (default: `false`) | Tampilkan ikon kamera overlay |

### Spesifikasi UI
- Gunakan `CircleAvatar` sebagai base
- Prioritas tampilan: `imageFile` > `imageUrl` > ikon default (`Icons.person`)
- Jika `showEditIcon == true`, tampilkan `Positioned` di kanan bawah berisi ikon kamera kecil dalam lingkaran biru, bungkus dengan `GestureDetector` yang memanggil `onTap`
- Bungkus semua dengan `Stack` + `GestureDetector`

---

## FILE 3: `lib/views/auth/login_view.dart`

### Deskripsi
Halaman login menggunakan email dan password.

### Nama Class: `LoginView` (StatefulWidget)

### State Variables
```dart
final _formKey = GlobalKey<FormState>();
final _emailController = TextEditingController();
final _passwordController = TextEditingController();
bool _isLoading = false;
bool _isPasswordVisible = false;
```

### Cara Inisialisasi AuthService
```dart
final dio = createDioClient();
final authService = AuthService(dio);
```
Import:
```dart
import 'package:dio/dio.dart';
import '../../services/auth_service.dart';
import '../../services/dio_client.dart';
import '../../services/token_storage.dart';
```

### Alur Login (`_login()`)
1. Validasi form (`_formKey.currentState!.validate()`)
2. Set `_isLoading = true`, panggil `setState`
3. Panggil API:
   ```dart
   final response = await authService.login({
     'email': _emailController.text.trim(),
     'password': _passwordController.text,
   });
   ```
4. **Sukses** (`response.data?.token != null`):
   - Simpan token: `await TokenStorage.saveToken(response.data!.token!);`
   - Navigasi ke `ProfileView` dengan `Navigator.pushReplacement`
5. **Gagal** (catch `DioException`):
   - Ambil pesan error dari `e.response?.data['message']` atau fallback `'Login gagal'`
   - Tampilkan `SnackBar` warna merah dengan pesan error
6. Finally: set `_isLoading = false`

### Layout UI
```
Scaffold (tanpa AppBar, gunakan SafeArea)
└── SingleChildScrollView
    └── Padding (horizontal: 24, vertical: 60)
        └── Form (key: _formKey)
            └── Column (crossAxisAlignment: center)
                ├── Icon (Icons.lock_outline, size: 80, warna biru)
                ├── SizedBox(height: 16)
                ├── Text "Selamat Datang" (fontSize: 28, bold)
                ├── SizedBox(height: 8)
                ├── Text "Silakan masuk ke akun Anda" (fontSize: 14, grey)
                ├── SizedBox(height: 40)
                ├── CustomTextField (email, icon: Icons.email_outlined, keyboardType: emailAddress)
                │   └── validator: cek kosong + regex email sederhana
                ├── SizedBox(height: 16)
                ├── CustomTextField (password, obscureText: true, icon: Icons.lock_outline)
                │   └── validator: cek kosong + min 6 karakter
                ├── SizedBox(height: 24)
                ├── SizedBox(width: double.infinity)
                │   └── ElevatedButton "Masuk"
                │       - Jika _isLoading: tampilkan CircularProgressIndicator putih (size: 20)
                │       - Jika tidak: Text "Masuk"
                │       - Style: backgroundColor biru, foregroundColor putih
                │       - padding vertical: 16
                │       - shape: RoundedRectangleBorder radius 12
                ├── SizedBox(height: 16)
                └── Row (mainAxisAlignment: center)
                    ├── Text "Belum punya akun? "
                    └── GestureDetector → Text "Daftar disini" (warna biru, bold)
                        └── onTap: Navigator.push ke RegisterView
```

### Validasi
- **Email**: tidak boleh kosong, harus mengandung `@` dan `.`
- **Password**: tidak boleh kosong, minimal 6 karakter

---

## FILE 4: `lib/views/auth/register_view.dart`

### Deskripsi
Halaman pendaftaran akun baru dengan nama, email, password, jenis kelamin, dan foto profil.

### Nama Class: `RegisterView` (StatefulWidget)

### State Variables
```dart
final _formKey = GlobalKey<FormState>();
final _nameController = TextEditingController();
final _emailController = TextEditingController();
final _passwordController = TextEditingController();
bool _isLoading = false;
bool _isPasswordVisible = false;
String _jenisKelamin = 'L';   // default Laki-laki
File? _profileImage;           // dari ImagePicker
```

### Import Tambahan
```dart
import 'dart:convert';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
```

### Fungsi Pilih Foto (`_pickImage()`)
```dart
final picker = ImagePicker();
final picked = await picker.pickImage(source: ImageSource.gallery, imageQuality: 70);
if (picked != null) {
  setState(() { _profileImage = File(picked.path); });
}
```

### Fungsi Konversi ke Base64 (`_imageToBase64()`)
```dart
if (_profileImage == null) return null;
final bytes = await _profileImage!.readAsBytes();
final base64String = base64Encode(bytes);
return 'data:image/png;base64,$base64String';
```

### Alur Register (`_register()`)
1. Validasi form
2. Set `_isLoading = true`
3. Buat body request:
   ```dart
   final body = <String, dynamic>{
     'name': _nameController.text.trim(),
     'email': _emailController.text.trim(),
     'password': _passwordController.text,
     'jenis_kelamin': _jenisKelamin,
   };
   // Tambahkan foto jika ada
   final photoBase64 = await _imageToBase64();
   if (photoBase64 != null) {
     body['profile_photo'] = photoBase64;
   }
   ```
4. Panggil: `final response = await authService.register(body);`
5. **Sukses**: simpan token, navigasi ke `ProfileView`
6. **Gagal**: tampilkan error via SnackBar
7. Finally: set `_isLoading = false`

### Layout UI
```
Scaffold
└── AppBar (title: "Daftar Akun", leading: tombol kembali)
└── SingleChildScrollView
    └── Padding (horizontal: 24, vertical: 24)
        └── Form (key: _formKey)
            └── Column (crossAxisAlignment: center)
                ├── ProfileAvatar (imageFile: _profileImage, showEditIcon: true, onTap: _pickImage, radius: 55)
                ├── SizedBox(height: 8)
                ├── Text "Ketuk untuk pilih foto" (fontSize: 12, grey)
                ├── SizedBox(height: 24)
                ├── CustomTextField (nama, icon: Icons.person_outline)
                │   └── validator: tidak boleh kosong
                ├── SizedBox(height: 16)
                ├── CustomTextField (email, icon: Icons.email_outlined, keyboardType: emailAddress)
                │   └── validator: cek kosong + format email
                ├── SizedBox(height: 16)
                ├── CustomTextField (password, obscureText: true, icon: Icons.lock_outline)
                │   └── validator: cek kosong + min 8 karakter
                ├── SizedBox(height: 16)
                ├── DropdownButtonFormField<String>  ← Jenis Kelamin
                │   - decoration: sama style dengan CustomTextField (border, icon: Icons.wc)
                │   - items: [DropdownMenuItem(value:'L', child: Text('Laki-laki')),
                │             DropdownMenuItem(value:'P', child: Text('Perempuan'))]
                │   - value: _jenisKelamin
                │   - onChanged: (val) => setState(() => _jenisKelamin = val!)
                ├── SizedBox(height: 24)
                ├── SizedBox(width: double.infinity)
                │   └── ElevatedButton "Daftar Sekarang"
                │       - Jika _isLoading: CircularProgressIndicator putih
                │       - Style: sama dengan login (biru, radius 12)
                ├── SizedBox(height: 16)
                └── Row (mainAxisAlignment: center)
                    ├── Text "Sudah punya akun? "
                    └── GestureDetector → Text "Masuk disini" (warna biru, bold)
                        └── onTap: Navigator.pop()
```

### Validasi
- **Nama**: tidak boleh kosong
- **Email**: tidak boleh kosong, format email valid
- **Password**: tidak boleh kosong, minimal 8 karakter, harus ada huruf besar dan angka
- **Jenis Kelamin**: sudah punya default, tidak perlu validasi tambahan

---

## FILE 5: `lib/views/profile/profile_view.dart`

### Deskripsi
Halaman untuk menampilkan data profil user yang sedang login. Data diambil dari API `GET /api/profile`.

### Nama Class: `ProfileView` (StatefulWidget)

### State Variables
```dart
UserModel? _user;
bool _isLoading = true;
String? _errorMessage;
```

### Lifecycle
Di `initState()`, panggil `_loadProfile()`.

### Alur Load Profile (`_loadProfile()`)
1. Set `_isLoading = true`, `_errorMessage = null`
2. Buat Dio client & AuthService:
   ```dart
   final dio = createDioClient();
   final authService = AuthService(dio);
   ```
3. Panggil: `final response = await authService.getProfile();`
4. **Sukses**: `setState(() { _user = response.data; _isLoading = false; });`
5. **Gagal** (catch `DioException`):
   - Jika `e.response?.statusCode == 401`: panggil `_logout()`
   - Selainnya: set `_errorMessage` dengan pesan error, set `_isLoading = false`

### Alur Logout (`_logout()`)
```dart
await TokenStorage.clearToken();
Navigator.of(context).pushAndRemoveUntil(
  MaterialPageRoute(builder: (_) => const LoginView()),
  (route) => false,
);
```

### Layout UI
```
Scaffold
├── AppBar
│   ├── title: "Profil Saya"
│   └── actions: [IconButton(Icons.logout, onPressed: _logout)]
└── Body:
    ├── Jika _isLoading: Center → CircularProgressIndicator
    ├── Jika _errorMessage != null: Center → Column [Text(error), ElevatedButton("Coba Lagi", _loadProfile)]
    └── Jika _user != null:
        └── SingleChildScrollView
            └── Padding (all: 24)
                └── Column (crossAxisAlignment: center)
                    ├── ProfileAvatar (radius: 55, showEditIcon: false)
                    ├── SizedBox(height: 16)
                    ├── Text(_user!.name ?? '-', fontSize: 22, bold)
                    ├── SizedBox(height: 4)
                    ├── Text(_user!.email ?? '-', fontSize: 14, grey)
                    ├── SizedBox(height: 32)
                    ├── Card berisi ListTile informasi:
                    │   ├── ListTile(leading: Icons.badge, title: "ID", subtitle: _user!.id.toString())
                    │   ├── Divider
                    │   ├── ListTile(leading: Icons.email, title: "Email", subtitle: _user!.email)
                    │   ├── Divider
                    │   ├── ListTile(leading: Icons.calendar_today, title: "Terdaftar Sejak",
                    │   │   subtitle: format _user!.createdAt pakai intl → 'dd MMMM yyyy')
                    │   ├── Divider
                    │   └── ListTile(leading: Icons.verified, title: "Status Email",
                    │       subtitle: _user!.emailVerifiedAt != null ? "Terverifikasi" : "Belum diverifikasi")
                    ├── SizedBox(height: 24)
                    └── SizedBox(width: double.infinity)
                        └── ElevatedButton.icon
                            - icon: Icons.edit
                            - label: "Edit Profil"
                            - onPressed: navigasi ke EditProfileView, passing _user!
                            - Setelah kembali dari EditProfileView, panggil _loadProfile() lagi
                            - Style: biru, radius 12, padding vertical 14
```

### Format Tanggal
Gunakan `intl` yang sudah ada di pubspec:
```dart
import 'package:intl/intl.dart';
// ...
DateFormat('dd MMMM yyyy').format(_user!.createdAt!)
```

---

## FILE 6: `lib/views/profile/edit_profile_view.dart`

### Deskripsi
Halaman untuk mengedit nama profil dan foto profil. Menerima `UserModel` dari `ProfileView`.

### Nama Class: `EditProfileView` (StatefulWidget)
### Constructor: `const EditProfileView({super.key, required this.user})`
### Field: `final UserModel user;`

### State Variables
```dart
final _formKey = GlobalKey<FormState>();
late final TextEditingController _nameController;
bool _isLoading = false;
File? _newProfileImage;
```

### Lifecycle
Di `initState()`:
```dart
_nameController = TextEditingController(text: widget.user.name ?? '');
```

### Fungsi Pilih Foto (`_pickImage()`)
Sama seperti di RegisterView — gunakan ImagePicker dari galeri.

### Alur Simpan (`_saveProfile()`)
1. Validasi form
2. Set `_isLoading = true`
3. Buat Dio client & AuthService
4. **Update nama** (jika berubah):
   ```dart
   if (_nameController.text.trim() != widget.user.name) {
     await authService.updateProfile({
       'name': _nameController.text.trim(),
     });
   }
   ```
5. **Update foto** (jika ada foto baru):
   - Konversi `_newProfileImage` ke base64 dengan prefix `data:image/png;base64,...`
   - Catatan: `AuthService` saat ini tidak punya endpoint `PUT /api/profile/photo`.
     Endpoint tersebut ada di `AbsensiApiService`. Untuk saat ini, **lewati update foto**
     atau buat request manual via Dio:
     ```dart
     if (_newProfileImage != null) {
       final bytes = await _newProfileImage!.readAsBytes();
       final b64 = 'data:image/png;base64,${base64Encode(bytes)}';
       await dio.put('/api/profile/photo', data: {'profile_photo': b64});
     }
     ```
6. **Sukses**: Tampilkan SnackBar hijau "Profil berhasil diperbarui", lalu `Navigator.pop(context, true)` → value `true` agar `ProfileView` tahu harus reload
7. **Gagal**: Tampilkan SnackBar merah dengan pesan error
8. Finally: `_isLoading = false`

### Layout UI
```
Scaffold
├── AppBar (title: "Edit Profil")
└── SingleChildScrollView
    └── Padding (horizontal: 24, vertical: 24)
        └── Form (key: _formKey)
            └── Column (crossAxisAlignment: center)
                ├── ProfileAvatar
                │   - imageFile: _newProfileImage
                │   - showEditIcon: true
                │   - onTap: _pickImage
                │   - radius: 55
                ├── SizedBox(height: 8)
                ├── Text "Ketuk untuk ganti foto" (fontSize: 12, grey)
                ├── SizedBox(height: 24)
                ├── CustomTextField (nama, icon: Icons.person_outline, controller: _nameController)
                │   └── validator: tidak boleh kosong
                ├── SizedBox(height: 16)
                ├── CustomTextField (email, icon: Icons.email_outlined, DISABLED/readOnly)
                │   └── controller: TextEditingController(text: widget.user.email)
                │   └── Tampilkan sebagai info saja, tidak bisa diedit
                ├── SizedBox(height: 32)
                └── SizedBox(width: double.infinity)
                    └── ElevatedButton "Simpan Perubahan"
                        - Jika _isLoading: CircularProgressIndicator putih
                        - Style: biru, radius 12, padding vertical 14
```

---

## CATATAN PENTING

### 1. Navigasi Antar Halaman
- **Login → Register**: `Navigator.push`
- **Register → Login**: `Navigator.pop`
- **Login → Profile** (setelah sukses): `Navigator.pushReplacement`
- **Register → Profile** (setelah sukses): `Navigator.pushAndRemoveUntil` (hapus semua route)
- **Profile → EditProfile**: `Navigator.push` lalu tunggu result:
  ```dart
  final result = await Navigator.push(context,
    MaterialPageRoute(builder: (_) => EditProfileView(user: _user!)),
  );
  if (result == true) _loadProfile(); // reload data
  ```
- **Profile → Login** (logout): `Navigator.pushAndRemoveUntil` (hapus semua route)

### 2. Error Handling Pattern
Setiap pemanggilan API harus dibungkus try-catch:
```dart
try {
  // panggil API
} on DioException catch (e) {
  final msg = e.response?.data['message'] ?? 'Terjadi kesalahan';
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text(msg), backgroundColor: Colors.red),
  );
} catch (e) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text('Terjadi kesalahan: $e'), backgroundColor: Colors.red),
  );
} finally {
  setState(() { _isLoading = false; });
}
```

### 3. Warna & Tema Konsisten
- Primary color: `Colors.blue.shade600`
- Background Scaffold: `Colors.white`
- Teks judul: `fontSize: 28, fontWeight: bold, color: Colors.black87`
- Teks subtitle: `fontSize: 14, color: Colors.grey.shade600`
- Tombol: `backgroundColor: Colors.blue.shade600`, `foregroundColor: Colors.white`
- Border radius tombol & field: `12`

### 4. Dispose Controllers
Setiap `TextEditingController` harus di-dispose di `dispose()`:
```dart
@override
void dispose() {
  _emailController.dispose();
  _passwordController.dispose();
  super.dispose();
}
```

### 5. Jangan Lupa Import
Setiap file view harus import:
```dart
import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import '../../services/auth_service.dart';
import '../../services/dio_client.dart';
import '../../services/token_storage.dart';
import '../../models/user_model.dart';
```

### 6. Setelah Semua File Dibuat
Tidak perlu menjalankan `build_runner` karena tidak ada file `@JsonSerializable` atau `@RestApi` baru. Semua view adalah file UI biasa.
