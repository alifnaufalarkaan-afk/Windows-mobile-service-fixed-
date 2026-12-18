# Cara Membuat APK WMS

## Yang perlu dipasang

1. JDK 17 atau lebih baru.
2. Gradle **8.13**.
3. Android SDK Platform **36**.
4. Android SDK Build Tools **36.0.0**.

Bisa memakai Android Studio untuk memasang Android SDK melalui SDK Manager. Pastikan lokasi SDK diset ke `ANDROID_HOME` atau `ANDROID_SDK_ROOT`.

## Build di Linux

Buka terminal pada folder hasil ekstrak `WMS-Android`, lalu jalankan:

```bash
java -version
gradle --version
printf '%s\n' "$ANDROID_HOME"
./build-wms.sh
```

Skrip akan membangun Core terlebih dahulu, menaruh APK Core yang benar ke dalam assets Services, lalu membangun Services.

## APK hasil build

Setelah build berhasil, file ada di:

```text
dist/WMS-Services-debug.apk
dist/WMS-Core-debug.apk
```

Pasang **WMS-Services-debug.apk terlebih dahulu**. Buka WMS Services, lalu pilih Install WMS Core. Android mungkin meminta izin "Allow from this source" untuk WMS Services dan akan menampilkan konfirmasi instalasi Core.

`WMS-Core-debug.apk` juga disediakan terpisah untuk pemeriksaan atau pemulihan manual. Jalur normal pengguna tetap melalui installer di dalam WMS Services.

## Jika build gagal

Jangan mengubah nama package secara acak. Periksa pesan Gradle terlebih dahulu. Package, namespace, AIDL, dan sertifikat penandatanganan kedua APK harus tetap konsisten.

APK debug hanya untuk pengujian. Untuk distribusi publik, kedua modul harus ditandatangani dengan sertifikat release yang sama dan private keystore harus disimpan secara aman.
