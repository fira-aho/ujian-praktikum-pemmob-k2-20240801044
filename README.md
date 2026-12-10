# Reservasi Ruang Diskusi Kampus (Study Room Booking)

- **Nama Lengkap**: [Isi Nama Lengkap]
- **NIM**: 20240801044
- **Kategori NIM**: Genap (akhir `4`, 3 digit terakhir `044`)
- **Kelas**: [Isi Kelas]
- **Paket Soal**: Set B — Study Room Booking

## Ketentuan NIM Genap yang Diimplementasikan
- **AppBar**: `[Judul] (#044)` dengan switch Light / Dark Mode
- **Layout Daftar Ruang**: `ListView.builder` dengan `Card`
- **Navigasi**: `BottomNavigationBar` + `Navigator.pushNamed` (5 halaman inti: Splash, Daftar Ruang, Detail & Form Reservasi, Ringkasan Reservasi, Profil & Pengaturan)
- **Tema**: Ungu (`Colors.deepPurple`) untuk Light & Dark Mode
- **Bahasa Default**: Inggris (`en`), dapat diubah ke Indonesia (`id`)
- **POST API**: NIM (`20240801044`) disertakan pada field `notes`

## Hasil Pengujian (`flutter test`)
```text
00:00 +0: 1. Unit Test Model (RoomBooking.fromJson) parses JSONPlaceholder post format into RoomBooking
00:00 +1: 1. Unit Test Model (RoomBooking.fromJson) parses full RoomBooking JSON format
00:00 +2: 2. Unit Test Ringkasan Reservasi counts booked rooms after booking and cancellation
00:00 +3: 3. Widget Test Antarmuka AppBar displays #044 format for NIM 20240801044
00:01 +4: 3. Widget Test Antarmuka Booking form validates empty booker name
00:01 +5: All tests passed!
```

## Screenshot Aplikasi
- Splash / Onboarding: ![Splash](screenshots/01_splash.png)
- Daftar Ruang (Light Mode): ![Room List Light](screenshots/02_room_list_light.png)
- Daftar Ruang (Dark Mode): ![Room List Dark](screenshots/03_room_list_dark.png)
- Detail Ruang & Form Reservasi: ![Room Detail](screenshots/06_room_detail_booking.png)
- Ringkasan Reservasi Aktif: ![Booking Summary](screenshots/04_booking_summary.png)
- Profil & Pengaturan (Bahasa Indonesia): ![Profile](screenshots/05_profile_id.png)

Laporan lengkap tersedia di [LAPORAN.md](LAPORAN.md).

## Release APK
File hasil build tersedia di `release/app-release.apk`.
