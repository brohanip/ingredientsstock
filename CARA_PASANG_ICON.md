# 📱 Cara Pasang Icon Aplikasi Stock Bahan

## 🎯 Cara Termudah (Menggunakan flutter_launcher_icons)

### Langkah 1: Siapkan Gambar Icon
1. Buat atau siapkan gambar icon dengan spesifikasi:
   - **Format**: PNG
   - **Ukuran**: 1024x1024 pixels (minimal)
   - **Background**: Transparent atau solid color
   - **Desain**: Icon inventory/stock yang jelas dan menarik

### Langkah 2: Letakkan File Icon
1. Copy file icon Anda ke folder: `assets/icon/app_icon.png`
2. Pastikan nama file: `app_icon.png`

### Langkah 3: Aktifkan Konfigurasi
1. Buka file `pubspec.yaml`
2. Cari bagian `# Flutter Launcher Icons Configuration`
3. Hapus tanda `#` (uncomment) pada baris-baris berikut:
   ```yaml
   flutter_launcher_icons:
     android: true
     ios: true
     image_path: "assets/icon/app_icon.png"
     min_sdk_android: 21
   ```

### Langkah 4: Generate Icon
Jalankan perintah di terminal:
```bash
flutter pub get
flutter pub run flutter_launcher_icons
```

Selesai! Icon akan otomatis ter-generate untuk Android dan iOS.

---

## 🎨 Alternatif: Buat Icon Online

Jika belum punya icon, Anda bisa:

1. **Icon Generator Online:**
   - https://www.appicon.co/
   - https://icon.kitchen/
   - https://www.favicon-generator.org/

2. **Desain Icon:**
   - Gunakan Canva, Figma, atau Photoshop
   - Atau download icon gratis dari:
     - https://www.flaticon.com/
     - https://icons8.com/
     - https://www.iconfinder.com/

3. **Saran Desain untuk Stock Bahan:**
   - Icon inventory/warehouse
   - Icon box dengan checklist
   - Icon clipboard dengan list
   - Warna: Biru (#2196F3) sesuai tema aplikasi

---

## 📋 Manual (Tanpa Package)

Jika ingin manual, copy file icon ke:

**Android:**
- `android/app/src/main/res/mipmap-mdpi/ic_launcher.png` (48x48)
- `android/app/src/main/res/mipmap-hdpi/ic_launcher.png` (72x72)
- `android/app/src/main/res/mipmap-xhdpi/ic_launcher.png` (96x96)
- `android/app/src/main/res/mipmap-xxhdpi/ic_launcher.png` (144x144)
- `android/app/src/main/res/mipmap-xxxhdpi/ic_launcher.png` (192x192)

**iOS:**
- `ios/Runner/Assets.xcassets/AppIcon.appiconset/`
- Ukuran: 20x20, 29x29, 40x40, 60x60, 76x76, 83.5x83.5, 1024x1024

---

## ✅ Tips

1. **Ukuran**: Pastikan icon 1024x1024 untuk hasil terbaik
2. **Kontras**: Gunakan warna yang kontras dengan background
3. **Simpel**: Icon harus jelas terlihat di ukuran kecil
4. **Relevan**: Icon harus mewakili fungsi aplikasi (stock/inventory)

---

## 🔄 Setelah Icon Terpasang

1. Uninstall aplikasi lama dari device
2. Build ulang aplikasi:
   ```bash
   flutter clean
   flutter pub get
   flutter run
   ```

Icon baru akan muncul setelah rebuild!

