# Icon Aplikasi

## Cara Mengganti Icon Aplikasi

### Opsi 1: Menggunakan Gambar Sendiri (Disarankan)

1. Siapkan gambar icon dengan spesifikasi:
   - Format: PNG
   - Ukuran: 1024x1024 pixels
   - Background: Transparent atau solid color
   - Nama file: `app_icon.png`

2. Untuk adaptive icon (Android):
   - Foreground: Icon utama dengan ukuran 1024x1024 pixels
   - Background: Warna solid atau gradient
   - Nama file foreground: `app_icon_foreground.png`

3. Letakkan file di folder ini (`assets/icon/`)

4. Jalankan perintah:
   ```bash
   flutter pub get
   flutter pub run flutter_launcher_icons
   ```

### Opsi 2: Menggunakan Icon Generator Online

1. Kunjungi: https://www.appicon.co/ atau https://icon.kitchen/
2. Upload gambar icon Anda
3. Download icon yang sudah di-generate
4. Extract dan copy ke folder:
   - Android: `android/app/src/main/res/mipmap-*/`
   - iOS: `ios/Runner/Assets.xcassets/AppIcon.appiconset/`

### Spesifikasi Icon:

**Android:**
- mipmap-mdpi: 48x48 px
- mipmap-hdpi: 72x72 px
- mipmap-xhdpi: 96x96 px
- mipmap-xxhdpi: 144x144 px
- mipmap-xxxhdpi: 192x192 px

**iOS:**
- 20x20, 29x29, 40x40, 60x60, 76x76, 83.5x83.5, 1024x1024

### Tips:
- Gunakan warna yang kontras dengan background
- Pastikan icon terlihat jelas di berbagai ukuran
- Hindari detail yang terlalu kecil
- Icon harus mewakili fungsi aplikasi (inventory/stock)

