import 'package:flutter/material.dart';
import 'package:maternalcare/constants/app_theme.dart';
import 'package:maternalcare/providers/auth_provider.dart';
import 'package:maternalcare/providers/patient_provider.dart';
import 'package:maternalcare/routes/app_routes.dart';
import 'package:maternalcare/widgets/mc.dart';
import 'package:provider/provider.dart';

/// Patient self-registration ("Daftar pasien") — the only account this app
/// creates. Staff accounts (dokter/bidan/admin) are made on the web dashboard.
///
/// Sends role "pasien", which the API uses to also create the linked patient
/// record (NIK, LMP, blood type, obstetric history) in one transaction.
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  final _nik = TextEditingController();
  final _phone = TextEditingController();
  final _address = TextEditingController();
  final _emergencyName = TextEditingController();
  final _emergencyPhone = TextEditingController();
  final _bloodType = TextEditingController();
  final _gravida = TextEditingController();
  final _para = TextEditingController();

  DateTime? _lmp;
  DateTime? _birthDate;
  bool _obscure = true;
  bool _showClinical = false;

  @override
  void dispose() {
    for (final c in [
      _name, _email, _password, _confirm, _nik, _phone, _address,
      _emergencyName, _emergencyPhone, _bloodType, _gravida, _para,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;
    if (_password.text != _confirm.text) {
      _toast('Konfirmasi kata sandi tidak cocok', error: true);
      return;
    }

    final auth = context.read<AuthProvider>();
    final email = _email.text.trim();
    final ok = await auth.register(
      fullName: _name.text.trim(),
      username: email.split('@').first,
      email: email,
      password: _password.text,
      nik: _blankToNull(_nik.text),
      birthDate: _birthDate == null ? null : _isoDate(_birthDate!),
      phone: _blankToNull(_phone.text),
      address: _blankToNull(_address.text),
      emergencyContact: _blankToNull(_emergencyName.text),
      emergencyPhone: _blankToNull(_emergencyPhone.text),
      bloodType: _blankToNull(_bloodType.text)?.toUpperCase(),
      lmpDate: _lmp,
      gravida: _int(_gravida),
      para: _int(_para),
    );

    if (!mounted) return;
    if (ok) {
      // A previous account's cache must not survive into the new session.
      context.read<PatientProvider>().reset();
      Navigator.of(context).pushReplacementNamed(RouteConstants.home);
    } else {
      _toast(auth.errorMessage ?? 'Pendaftaran gagal', error: true);
    }
  }

  void _toast(String msg, {bool error = false}) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(msg),
          backgroundColor: error ? AppTheme.dangerColor : const Color(0xFF0F172A),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  Future<void> _pickLmp() async {
    Feedback.forTap(context);
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _lmp ?? now.subtract(const Duration(days: 100)),
      firstDate: now.subtract(const Duration(days: 300)),
      lastDate: now,
      helpText: 'Pilih hari pertama haid terakhir (HPHT)',
    );
    if (picked != null) setState(() => _lmp = picked);
  }

  Future<void> _pickBirthDate() async {
    Feedback.forTap(context);
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _birthDate ?? DateTime(now.year - 27, now.month, now.day),
      firstDate: DateTime(1940),
      lastDate: now,
      helpText: 'Pilih tanggal lahir ibu',
    );
    if (picked != null) setState(() => _birthDate = picked);
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      backgroundColor: AppTheme.bg,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 2,
        title: const Text(
          'Daftar Pasien',
          style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppTheme.textSecondary),
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
          children: [
            const Text(
              'Buat akun untuk memantau kehamilan Anda. Tenaga kesehatan '
              '(dokter/bidan) memakai dashboard web.',
              style: TextStyle(fontSize: 12, color: AppTheme.muted, height: 1.4),
            ),
            const SizedBox(height: McSpace.xl),

            // ---------- Account ----------
            const _SectionLabel('Akun'),
            _field(
              controller: _name,
              label: 'Nama Lengkap (Ibu)',
              hint: 'Dewi Kartika Sari',
              validator: (v) => (v == null || v.trim().isEmpty) ? 'Nama wajib diisi' : null,
            ),
            const SizedBox(height: McSpace.lg),
            _field(
              controller: _email,
              label: 'Email',
              hint: 'dewi@email.com',
              keyboard: TextInputType.emailAddress,
              validator: (v) {
                if (v == null || v.trim().isEmpty) return 'Email wajib diisi';
                if (!v.contains('@')) return 'Format email tidak valid';
                return null;
              },
            ),
            const SizedBox(height: McSpace.lg),
            _field(
              controller: _password,
              label: 'Kata Sandi',
              hint: 'Minimal 8 karakter',
              obscure: _obscure,
              suffix: IconButton(
                onPressed: () => setState(() => _obscure = !_obscure),
                icon: Icon(_obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                    size: 18, color: AppTheme.mutedLight),
              ),
              validator: (v) {
                if (v == null || v.isEmpty) return 'Kata sandi wajib diisi';
                if (v.length < 8) return 'Minimal 8 karakter';
                return null;
              },
            ),
            const SizedBox(height: McSpace.lg),
            _field(
              controller: _confirm,
              label: 'Konfirmasi Kata Sandi',
              hint: 'Ulangi kata sandi',
              obscure: _obscure,
              validator: (v) => (v == null || v.isEmpty) ? 'Konfirmasi wajib diisi' : null,
            ),

            // ---------- Clinical (optional) ----------
            const SizedBox(height: McSpace.xl),
            InkWell(
              borderRadius: BorderRadius.circular(10),
              onTap: () {
                Feedback.forTap(context);
                setState(() => _showClinical = !_showClinical);
              },
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    const Expanded(child: _SectionLabel('Data Kehamilan')),
                    const Text(
                      'Opsional — bisa diisi kemudian',
                      style: TextStyle(fontSize: 10, color: AppTheme.mutedLight),
                    ),
                    Icon(_showClinical ? Icons.expand_less : Icons.expand_more,
                        size: 18, color: AppTheme.muted),
                  ],
                ),
              ),
            ),
            if (_showClinical) ...[
              const SizedBox(height: McSpace.md),
              // Date of birth (drives the "Umur Pasien" line on Data Diri)
              const _FieldLabel('Tanggal Lahir Ibu'),
              const SizedBox(height: 5),
              InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: _pickBirthDate,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppTheme.border),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.cake_outlined, size: 16, color: AppTheme.mutedLight),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          _birthDate == null ? 'Pilih tanggal lahir' : formatDateId(_birthDate!),
                          style: TextStyle(
                            fontSize: 13,
                            color: _birthDate == null ? AppTheme.mutedLight : AppTheme.textSecondary,
                            fontWeight: _birthDate == null ? FontWeight.w400 : FontWeight.w600,
                          ),
                        ),
                      ),
                      if (_birthDate != null)
                        IconButton(
                          visualDensity: VisualDensity.compact,
                          onPressed: () => setState(() => _birthDate = null),
                          icon: const Icon(Icons.close, size: 16, color: AppTheme.mutedLight),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: McSpace.lg),
              _field(
                controller: _nik,
                label: 'NIK (opsional)',
                hint: '16 digit — kosongkan bila belum ada',
                keyboard: TextInputType.number,
                validator: (v) {
                  final t = (v ?? '').trim();
                  if (t.isEmpty) return null;
                  if (t.length != 16 || int.tryParse(t) == null) return 'NIK harus 16 digit angka';
                  return null;
                },
              ),
              const SizedBox(height: McSpace.lg),
              _field(
                controller: _phone,
                label: 'Nomor HP',
                hint: '08xx',
                keyboard: TextInputType.phone,
              ),
              const SizedBox(height: McSpace.lg),
              _field(
                controller: _address,
                label: 'Alamat Domisili',
                hint: 'Jl. Melati No. 12, Bandung',
                multiline: true,
              ),
              const SizedBox(height: McSpace.lg),

              // LMP picker
              const _FieldLabel('Hari Pertama Haid Terakhir (HPHT)'),
              const SizedBox(height: 5),
              InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: _pickLmp,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppTheme.border),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.calendar_today_outlined, size: 16, color: AppTheme.mutedLight),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          _lmp == null ? 'Pilih tanggal HPHT' : formatDateId(_lmp!),
                          style: TextStyle(
                            fontSize: 13,
                            color: _lmp == null ? AppTheme.mutedLight : AppTheme.textSecondary,
                            fontWeight: _lmp == null ? FontWeight.w400 : FontWeight.w600,
                          ),
                        ),
                      ),
                      if (_lmp != null)
                        IconButton(
                          visualDensity: VisualDensity.compact,
                          onPressed: () => setState(() => _lmp = null),
                          icon: const Icon(Icons.close, size: 16, color: AppTheme.mutedLight),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: McSpace.lg),

              Row(
                children: [
                  Expanded(
                    child: _field(
                      controller: _gravida,
                      label: 'Gravida (G)',
                      hint: '0',
                      keyboard: TextInputType.number,
                      validator: _countValidator,
                    ),
                  ),
                  const SizedBox(width: McSpace.md),
                  Expanded(
                    child: _field(
                      controller: _para,
                      label: 'Para (P)',
                      hint: '0',
                      keyboard: TextInputType.number,
                      validator: _countValidator,
                    ),
                  ),
                  const SizedBox(width: McSpace.md),
                  Expanded(
                    child: _field(
                      controller: _bloodType,
                      label: 'Gol. Darah',
                      hint: 'O',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: McSpace.lg),
              Row(
                children: [
                  Expanded(
                    child: _field(
                      controller: _emergencyName,
                      label: 'Kontak Darurat (Nama)',
                      hint: 'Budi (Suami)',
                    ),
                  ),
                  const SizedBox(width: McSpace.md),
                  Expanded(
                    child: _field(
                      controller: _emergencyPhone,
                      label: 'No. Kontak Darurat',
                      hint: '08xx',
                      keyboard: TextInputType.phone,
                    ),
                  ),
                ],
              ),
            ],

            const SizedBox(height: McSpace.xxl),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: AppTheme.primaryColor,
                minimumSize: const Size.fromHeight(50),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
              onPressed: auth.isLoading ? null : _register,
              child: auth.isLoading
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                    )
                  : const Text('Daftar',
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text('Sudah punya akun? ',
                    style: TextStyle(fontSize: 12, color: AppTheme.muted)),
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Masuk',
                      style: TextStyle(
                          fontSize: 12, fontWeight: FontWeight.w700, color: AppTheme.primaryColor)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String? _countValidator(String? v) {
    final t = (v ?? '').trim();
    if (t.isEmpty) return null;
    final n = int.tryParse(t);
    if (n == null || n < 0 || n > 20) return '0–20';
    return null;
  }

  int _int(TextEditingController c) => int.tryParse(c.text.trim()) ?? 0;

  static String _isoDate(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  String? _blankToNull(String v) {
    final t = v.trim();
    return t.isEmpty ? null : t;
  }

  Widget _field({
    required TextEditingController controller,
    required String label,
    String? hint,
    TextInputType? keyboard,
    bool obscure = false,
    bool multiline = false,
    Widget? suffix,
    String? Function(String?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _FieldLabel(label),
        const SizedBox(height: 5),
        TextFormField(
          controller: controller,
          keyboardType: keyboard,
          obscureText: obscure,
          maxLines: multiline ? 2 : 1,
          validator: validator,
          style: const TextStyle(fontSize: 13),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(fontSize: 13, color: AppTheme.mutedLight),
            suffixIcon: suffix,
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppTheme.border),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppTheme.border),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppTheme.primaryColor, width: 1.5),
            ),
          ),
        ),
      ],
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text.toUpperCase(),
      style: const TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w800,
        letterSpacing: .5,
        color: AppTheme.textSecondary,
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  final String text;
  const _FieldLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(text,
        style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppTheme.textSecondary));
  }
}
