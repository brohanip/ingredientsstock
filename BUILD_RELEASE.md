# 📦 Panduan Build Release untuk Google Play Store

## Langkah 1: Buat Keystore (Hanya Sekali)

Jalankan perintah ini di terminal (di folder project):

```bash
keytool -genkey -v -keystore android/app/upload-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
```

**Isi informasi yang diminta:**
- Password keystore: (buat password yang kuat, simpan baik-baik!)
- Password alias: (bisa sama dengan password keystore)
- Nama lengkap: (nama Anda)
- Nama organisasi: (nama organisasi/company)
- Kota: (nama kota)
- Provinsi: (nama provinsi)
- Kode negara: (ID untuk Indonesia)

**PENTING:** Simpan password keystore dengan baik! Anda akan membutuhkannya setiap kali build release.

## Langkah 2: Buat File key.properties

Buat file `android/key.properties` dengan isi:

```
storePassword=<password-keystore-anda>
keyPassword=<password-alias-anda>
keyAlias=upload
storeFile=upload-keystore.jks
```

Ganti `<password-keystore-anda>` dan `<password-alias-anda>` dengan password yang Anda buat di langkah 1.

## Langkah 3: Update build.gradle.kts

File `android/app/build.gradle.kts` sudah diupdate untuk menggunakan keystore.

## Langkah 4: Build App Bundle

Jalankan perintah:

```bash
flutter build appbundle --release
```

File AAB akan ada di: `build/app/outputs/bundle/release/app-release.aab`

## Langkah 5: Upload ke Google Play Console

1. Buka Google Play Console
2. Pilih aplikasi Anda
3. Masuk ke **Testing** → **Internal testing**
4. Klik **Create new release**
5. Upload file `app-release.aab`
6. Isi release notes
7. Klik **Save** dan **Review release**

## ⚠️ PENTING

- **Jangan commit keystore ke Git!** File `upload-keystore.jks` dan `key.properties` harus ditambahkan ke `.gitignore`
- **Simpan keystore dengan baik!** Jika hilang, Anda tidak bisa update aplikasi di Play Store
- **Jangan share keystore** dengan siapa pun

