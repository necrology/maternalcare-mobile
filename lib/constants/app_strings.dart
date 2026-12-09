/// Localized strings (Indonesian) used throughout the app
class AppStrings {
  AppStrings._();

  // App name
  static const String appName = 'MaternalCare';

  // Navigation
  static const String navHome = 'Dashboard';
  static const String navPasien = 'Pasien';
  static const String navMonitoring = 'Monitoring';
  static const String navProfile = 'Profil';

  // Auth screens
  static const String loginTitle = 'Masuk';
  static const String loginEmailHint = 'Email';
  static const String loginPasswordHint = 'Kata Sandi';
  static const String loginButton = 'Masuk';
  static const String loginError = 'Email atau kata sandi salah';
  static const String registerTitle = 'Daftar Akun Baru';
  static const String registerNameHint = 'Nama Lengkap';
  static const String registerEmailHint = 'Email';
  static const String registerPasswordHint = 'Kata Sandi';
  static const String confirmPasswordHint = 'Konfirmasi Kata Sandi';
  static const String registerButton = 'Daftar';

  // Dashboard
  static const String dashboardTitle = 'Dashboard';
  static const String totalPregnant = 'Ibu Hamil Aktif';
  static const String highRisk = 'Risiko Tinggi';
  static const String dueThisMonth = 'HPL Bulan Ini';
  static const String recentPatients = 'Pasien Terakhir';

  // Pasien (Patients)
  static const String pasienTitle = 'Data Pasien';
  static const String tambahPasien = 'Tambah Pasien';
  static const String editPasien = 'Edit Pasien';
  static const String detailPasien = 'Detail Pasien';
  static const String namaLengkap = 'Nama Lengkap';
  static const String nik = 'NIK';
  static const String tanggalLahir = 'Tanggal Lahir';
  static const String noHp = 'No. HP';
  static const String alamat = 'Alamat';
  static const String pendidikan = 'Pendidikan';
  static const String pekerjaan = 'Pekerjaan';
  static const String agama = 'Agama';
  static const String golonganDarah = 'Golongan Darah';
  static const String jenisKelamin = 'Jenis Kelamin';
  static const String wanita = 'Perempuan';
  static const String lakiLaki = 'Laki-laki';
  static const String cariPasien = 'Cari pasien...';
  static const String tidakAdaPasien = 'Belum ada data pasien';

  // Form fields
  static const String tglMenstruasi = 'Hari Pertama Haid Terakhir (HPHT)';
  static const String hpl = 'Tanggal Perkiraan Persalinan (HPL)';
  static const String umurKehamilan = 'Umur Kehamilan';
  static const String saveButton = 'Simpan';
  static const String cancelButton = 'Batal';
  static const String deleteButton = 'Hapus';
  static const String editButton = 'Edit';

  // Monitoring (ANC)
  static const String monitoringTitle = 'Monitoring ANC';
  static const String tambahMonitoring = 'Tambah Kunjungan';
  static const String detailMonitoring = 'Detail Kunjungan';
  static const String tekananDarah = 'Tekanan Darah';
  static const String systolic = 'Sistolik';
  static const String diastolic = 'Diastolik';
  static const String beratBadan = 'Berat Badan (kg)';
  static const String lILA = 'LILA (cm)';
  static const String nadiJantungJanin = 'Nadu Jantung Janin (ctx/min)';
  static const String tinggiFundus = 'Tinggi Fundus Uteri (tfu)';
  static const String keluhansGejala = 'Keluhan / Gejala Tambahan';
  static const String imunisasiTT = 'Imunisasi TT';
  static const String tabletBesi = 'Tablet Zat Besi';
  static const String kunjunganKe = 'Kunjungan ke-';
  static const String noKTP = 'No. KTP';
  static const String kelompokUmur = 'Kelompok Umur';
  static const String paritas = 'Paritas';
  static const String riwayatPernahAbortus = 'Riwayat Pernah Abortus';

  // Validation messages
  static const String requiredField = 'Wajib diisi';
  static const String invalidEmail = 'Format email tidak valid';
  static const String passwordTooShort = 'Kata sandi minimal 6 karakter';
  static const String passwordsNotMatch = 'Kata sandi tidak cocok';
  static const String invalidNik = 'NIK harus 16 digit';
  static const String invalidPhone = 'No. HP tidak valid';

  // Messages
  static const String successSave = 'Data berhasil disimpan';
  static const String successDelete = 'Data berhasil dihapus';
  static const String successLogin = 'Login berhasil';
  static const String errorGeneric = 'Terjadi kesalahan, coba lagi';
  static const String errorNetwork = 'Tidak dapat terhubung ke server';
  static const String confirmDelete = 'Yakin ingin menghapus data ini?';
  static const String yes = 'Ya';
  static const String no = 'Tidak';
  static const String ok = 'OK';
  static const String logout = 'Keluar';
  static const String confirmLogout = 'Yakin ingin keluar?';

  // Status labels
  static const String normal = 'Normal';
  static const String risikoTinggi = 'Risiko Tinggi';
  static const String risikoRendah = 'Risiko Rendah';
  static const String aktif = 'Aktif';
  static const String sudahMelahirkan = 'Sudah Melahirkan';
}
