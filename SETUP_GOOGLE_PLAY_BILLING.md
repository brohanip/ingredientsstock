# 📱 Setup Google Play Billing untuk Premium

## Langkah-langkah Setup di Google Play Console

### 1. Buat Product ID di Google Play Console

1. Login ke [Google Play Console](https://play.google.com/console)
2. Pilih aplikasi Anda
3. Buka menu **Monetize** → **Products** → **In-app products**
4. Klik **Create product**
5. Isi detail produk:
   - **Product ID**: `premium_remove_ads` (harus sama dengan di kode)
   - **Name**: Premium Remove Ads
   - **Description**: Upgrade ke Premium untuk menghilangkan iklan
   - **Price**: Rp 30.000 (atau sesuai keinginan)
   - **Status**: Active

### 2. Setup Testing

1. Di Google Play Console, buka **Monetize** → **Products** → **In-app products**
2. Pastikan status produk adalah **Active**
3. Untuk testing, tambahkan email tester di **Settings** → **License testing**
4. Gunakan akun Google yang sama di device untuk testing

### 3. Verifikasi Product ID di Kode

Pastikan Product ID di kode sama dengan di Google Play Console:

**File**: `lib/premium_service.dart`
```dart
static const String _premiumProductId = 'premium_remove_ads';
```

### 4. Testing

#### Testing dengan Akun Tester:
1. Pastikan device menggunakan akun Google yang sudah ditambahkan sebagai tester
2. Build aplikasi dalam mode **Release** atau **Debug** (in-app purchase bisa di-test di debug)
3. Klik tombol "Beli Premium"
4. Akan muncul dialog pembayaran Google Play
5. Untuk testing, pembayaran akan otomatis approved (tidak akan charge)

#### Testing dengan License Testing:
1. Tambahkan email Anda di **License testing** di Google Play Console
2. Gunakan akun tersebut di device
3. Purchase akan otomatis approved tanpa charge

### 5. Production

Setelah testing selesai:
1. Pastikan produk sudah **Active** di Google Play Console
2. Upload aplikasi ke Play Store (Internal Testing, Closed Testing, atau Production)
3. Setelah aplikasi di-approve, in-app purchase akan berfungsi untuk semua user

## ⚠️ Catatan Penting

1. **Product ID harus unik** dan tidak bisa diubah setelah dibuat
2. **Harga bisa diubah** kapan saja di Google Play Console
3. **Status produk harus Active** agar bisa dibeli
4. Untuk **testing**, gunakan akun yang sudah ditambahkan di License testing
5. **Restore Purchase** akan mengembalikan purchase jika user install ulang aplikasi

## 🔍 Troubleshooting

### Purchase tidak muncul:
- Pastikan Product ID sama dengan di Google Play Console
- Pastikan produk statusnya **Active**
- Pastikan aplikasi sudah di-upload ke Play Store (minimal Internal Testing)
- Cek koneksi internet

### Error "Product not found":
- Pastikan Product ID benar
- Pastikan produk sudah di-create di Google Play Console
- Tunggu beberapa menit setelah membuat produk (butuh waktu sync)

### Purchase tidak ter-verify:
- Pastikan kode di `_verifyPurchase` sudah benar
- Untuk production, disarankan verify dengan server backend
- Check log untuk melihat error detail

## 📝 Checklist

- [ ] Product ID dibuat di Google Play Console
- [ ] Product ID di kode sama dengan di Console
- [ ] Produk statusnya **Active**
- [ ] Harga sudah di-set (Rp 30.000)
- [ ] Email tester sudah ditambahkan (untuk testing)
- [ ] Aplikasi sudah di-upload ke Play Store (minimal Internal Testing)
- [ ] Testing purchase berhasil
- [ ] Restore purchase berfungsi

## 🚀 Next Steps

Setelah setup selesai:
1. Test purchase di device
2. Test restore purchase
3. Upload ke Play Store
4. Monitor purchase di Google Play Console

