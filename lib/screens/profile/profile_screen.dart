import 'package:flutter/material.dart';
import 'package:maternalcare/constants/app_theme.dart';
import 'package:maternalcare/models/patient_model.dart';
import 'package:maternalcare/providers/auth_provider.dart';
import 'package:maternalcare/providers/patient_provider.dart';
import 'package:maternalcare/routes/app_routes.dart';
import 'package:maternalcare/services/notification_service.dart';
import 'package:maternalcare/widgets/change_password_sheet.dart';
import 'package:maternalcare/widgets/mc.dart';
import 'package:provider/provider.dart';

/// "Data Diri" tab — 1:1 with android.html #tab-profile.
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  // Mirrors what is stored on disk. Defaults to false so a toggle never claims
  // a reminder is running before we have actually read the saved state.
  bool _reminderBp = false;
  bool _reminderFe = false;

  @override
  void initState() {
    super.initState();
    // The profile tab only reads the provider cache; fill it when this screen
    // is the first one opened after a fresh login.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final provider = context.read<PatientProvider>();
      if (provider.patients.isEmpty) provider.fetchPatients();
    });
    _loadReminderState();
  }

  /// Reads the persisted toggle state so the switches reflect reality instead
  /// of a hard-coded default that would imply a schedule that never existed.
  Future<void> _loadReminderState() async {
    final service = NotificationService();
    final bp = await service.isEnabled(DailyReminder.bloodPressureReminder);
    final fe = await service.isEnabled(DailyReminder.ironTabletReminder);
    if (!mounted) return;
    setState(() {
      _reminderBp = bp;
      _reminderFe = fe;
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PatientProvider>();
    final patient = provider.selectedPatient ??
        (provider.patients.isNotEmpty ? provider.patients.first : null);

    if (patient == null) {
      // A signed-in account with no linked patient record would otherwise spin
      // forever; offer the only useful action, which is to sign out.
      if (!provider.loaded) {
        return const Center(
          child: CircularProgressIndicator(color: AppTheme.primaryColor),
        );
      }
      // A failed request must not masquerade as "unregistered patient": the
      // patient would be told to contact a midwife over what is really a
      // network problem.
      final failed = provider.errorMessage != null;
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(McSpace.lg, McSpace.lg, McSpace.lg, 96),
        children: [
          McCard(
            padding: const EdgeInsets.all(28),
            child: Column(
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: AppTheme.primarySoft,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Icon(
                    failed ? Icons.cloud_off_outlined : Icons.person_off_outlined,
                    color: AppTheme.primaryColor,
                    size: 26,
                  ),
                ),
                const SizedBox(height: McSpace.lg),
                Text(failed ? 'Tidak dapat memuat data' : 'Belum ada data pasien',
                    style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.textSecondary)),
                const SizedBox(height: 4),
                Text(
                  failed
                      ? 'Periksa koneksi internet Anda lalu coba lagi.'
                      : 'Hubungi bidan atau tenaga kesehatan untuk mendaftarkan data kehamilan Anda.',
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 12, color: AppTheme.muted, height: 1.4),
                ),
                const SizedBox(height: McSpace.lg),
                if (failed) ...[
                  FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: AppTheme.primaryColor,
                      minimumSize: const Size.fromHeight(48),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14)),
                    ),
                    onPressed: () {
                      Feedback.forTap(context);
                      context.read<PatientProvider>().clearError();
                      context.read<PatientProvider>().fetchPatients();
                    },
                    icon: const Icon(Icons.refresh, size: 18),
                    label: const Text('Coba Lagi',
                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                  ),
                  const SizedBox(height: McSpace.sm),
                ],
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(48),
                    side: const BorderSide(color: AppTheme.dangerBorder),
                    shape:
                        RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  onPressed: () {
                    Feedback.forTap(context);
                    context.read<PatientProvider>().reset();
                    context.read<AuthProvider>().logout();
                    Navigator.pushNamedAndRemoveUntil(
                        context, RouteConstants.login, (_) => false);
                  },
                  icon: const Icon(Icons.logout, size: 16, color: AppTheme.dangerColor),
                  label: const Text('Keluar dari Akun',
                      style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.dangerColor)),
                ),
              ],
            ),
          ),
        ],
      );
    }

    final weeks = patient.weeks;
    final progress = (weeks / 40).clamp(0.0, 1.0);
    final age = patient.birthDate != null && patient.birthDate!.year > 1900
        ? DateTime.now().difference(patient.birthDate!).inDays ~/ 365
        : null;
    final bloodType = _clean(patient.bloodType);
    final address = _clean(patient.address);
    final emergencyName = _clean(patient.emergencyContact);
    final emergencyPhone = _clean(patient.emergencyPhone);
    final emergency = [
      ?emergencyName,
      ?emergencyPhone,
    ].join(' · ');

    return RefreshIndicator(
      color: AppTheme.primaryColor,
      onRefresh: () => provider.fetchPatients(),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(McSpace.lg, McSpace.lg, McSpace.lg, 96),
        children: [
          // ---------- Profile header card ----------
          Stack(
            children: [
              McCard(
                padding: const EdgeInsets.all(McSpace.xl),
                radius: 24,
                child: Column(
                  children: [
                    Container(
                      width: 80,
                      height: 80,
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Color(0xFF14B8A6), Color(0xFF059669)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        shape: BoxShape.circle,
                        boxShadow: [BoxShadow(color: Color(0x330F172A), blurRadius: 12, offset: Offset(0, 4))],
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        initialsOf(patient.fullName),
                        style: const TextStyle(
                            fontSize: 24, fontWeight: FontWeight.w800, color: Colors.white),
                      ),
                    ),
                    const SizedBox(height: McSpace.md),
                    Text(
                      patient.fullName,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                          fontSize: 17, fontWeight: FontWeight.w800, color: AppTheme.textSecondary),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Kehamilan G${patient.gravida}P${patient.para} • Gol. Darah ${bloodType ?? '-'}',
                      style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: AppTheme.muted),
                    ),
                    const SizedBox(height: McSpace.lg),

                    // Pregnancy progress
                    Container(
                      padding: const EdgeInsets.all(McSpace.md + 2),
                      decoration: BoxDecoration(
                        color: AppTheme.primarySoft,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppTheme.primaryBorder),
                      ),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text('Progres Kehamilan',
                                  style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: Color(0xFF134E4A))),
                              Text('$weeks / 40 Minggu',
                                  style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w800,
                                      color: AppTheme.primaryHover)),
                            ],
                          ),
                          const SizedBox(height: 6),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(999),
                            child: LinearProgressIndicator(
                              value: progress,
                              minHeight: 10,
                              backgroundColor: const Color(0x99CCFBF1),
                              valueColor: const AlwaysStoppedAnimation(AppTheme.primaryColor),
                            ),
                          ),
                          const SizedBox(height: McSpace.sm),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(trimesterLabel(weeks),
                                  style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w500,
                                      color: Color(0xCC115E59))),
                              Text.rich(
                                TextSpan(
                                  children: [
                                    const TextSpan(
                                      text: 'HPL: ',
                                      style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w500,
                                          color: Color(0xCC115E59)),
                                    ),
                                    TextSpan(
                                      text: patient.hplLabel,
                                      style: const TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w800,
                                          color: Color(0xFF115E59)),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Positioned(
                top: McSpace.lg,
                right: McSpace.lg,
                child: Material(
                  color: AppTheme.primarySoft,
                  borderRadius: BorderRadius.circular(12),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () async {
                      Feedback.forTap(context);
                      final saved = await showEditProfileSheet(context, patient);
                      if (saved == true && context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Data diri pasien diperbarui'),
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                      }
                    },
                    child: const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.edit_outlined, size: 14, color: AppTheme.primaryHover),
                          SizedBox(width: 4),
                          Text('Edit',
                              style: TextStyle(
                                  fontSize: 11, fontWeight: FontWeight.w700, color: AppTheme.primaryHover)),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: McSpace.lg),

          // ---------- Detailed info list ----------
          McCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                _infoRow(Icons.person_outline, 'Nama Lengkap', patient.fullName),
                _divider(),
                _infoRow(Icons.calendar_today_outlined, 'Umur Pasien',
                    age != null ? '$age Tahun' : '-'),
                _divider(),
                _infoRow(Icons.location_on_outlined, 'Alamat Domisili', address ?? '-',
                    multiline: true),
                _divider(),
                _infoRow(
                  Icons.phone_outlined,
                  'Kontak Darurat (Suami / Keluarga)',
                  emergency.isEmpty ? '-' : emergency,
                  iconColor: AppTheme.dangerColor,
                ),
              ],
            ),
          ),
          const SizedBox(height: McSpace.lg),

          // ---------- Daily reminders ----------
          McCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('PENGINGAT HARIAN',
                    style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: .5,
                        color: AppTheme.textSecondary)),
                const SizedBox(height: McSpace.md),
                _reminder(
                  title: 'Ukur Tekanan Darah Pagi',
                  subtitle:
                      'Setiap hari pukul ${DailyReminder.bloodPressureReminder.timeLabel} WIB',
                  value: _reminderBp,
                  onChanged: (v) async {
                    Feedback.forTap(context);
                    final service = NotificationService();
                    if (v) {
                      final granted = await service.requestPermission();
                      if (!granted && mounted) {
                        _toast('Izin notifikasi ditolak — pengingat tidak aktif');
                        return;
                      }
                    }
                    final ok = await service.setEnabled(
                      DailyReminder.bloodPressureReminder,
                      v,
                    );
                    if (!mounted) return;
                    if (!ok) {
                      _toast('Gagal menjadwalkan pengingat');
                      return;
                    }
                    setState(() => _reminderBp = v);
                    _toast(
                        'Pengingat Ukur TD Pagi ${v ? 'diaktifkan' : 'dimatikan'}');
                  },
                ),
                const Divider(height: 20, color: AppTheme.borderSoft),
                _reminder(
                  title: 'Minum Tablet Tambah Darah (Fe)',
                  subtitle:
                      'Setiap malam pukul ${DailyReminder.ironTabletReminder.timeLabel} WIB',
                  value: _reminderFe,
                  onChanged: (v) async {
                    Feedback.forTap(context);
                    final service = NotificationService();
                    if (v) {
                      final granted = await service.requestPermission();
                      if (!granted && mounted) {
                        _toast('Izin notifikasi ditolak — pengingat tidak aktif');
                        return;
                      }
                    }
                    final ok = await service.setEnabled(
                      DailyReminder.ironTabletReminder,
                      v,
                    );
                    if (!mounted) return;
                    if (!ok) {
                      _toast('Gagal menjadwalkan pengingat');
                      return;
                    }
                    setState(() => _reminderFe = v);
                    _toast('Pengingat Tablet Fe ${v ? 'diaktifkan' : 'dimatikan'}');
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: McSpace.lg),

          // ---------- Education / normal ranges ----------
          McCard(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: const [
                    BrandMark(size: 30),
                    SizedBox(width: 8),
                    Text('Panduan Tanda Vital Kehamilan',
                        style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            color: AppTheme.textSecondary)),
                  ],
                ),
                const SizedBox(height: McSpace.sm),
                const Text(
                  'Tekanan darah normal 90/60–139/89 mmHg (MAP 65–105), denyut jantung janin '
                  '110–160 bpm, nadi ibu 60–100 bpm, suhu 36.0–37.5°C, SpO2 ≥96%, laju napas '
                  '12–24 x/menit, dan Hb ≥11 g/dL. Segera hubungi bidan bila ada keluhan '
                  'pusing hebat, pandangan kabur, nyeri ulu hati, atau gerakan janin berkurang.',
                  style: TextStyle(fontSize: 11, height: 1.55, color: AppTheme.muted),
                ),
              ],
            ),
          ),
          const SizedBox(height: McSpace.sm),

          // ---------- Change password ----------
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(48),
              side: const BorderSide(color: AppTheme.border),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            ),
            onPressed: () {
              Feedback.forTap(context);
              showChangePasswordSheet(context);
            },
            icon: const Icon(Icons.lock_outline, size: 16, color: AppTheme.textSecondary),
            label: const Text('Ganti Sandi',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppTheme.textSecondary)),
          ),
          const SizedBox(height: McSpace.md),

          // ---------- Logout ----------
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(48),
              side: const BorderSide(color: AppTheme.dangerBorder),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            ),
            onPressed: () {
              Feedback.forTap(context);
              context.read<PatientProvider>().reset();
              context.read<AuthProvider>().logout();
              Navigator.pushNamedAndRemoveUntil(context, RouteConstants.login, (_) => false);
            },
            icon: const Icon(Icons.logout, size: 16, color: AppTheme.dangerColor),
            label: const Text('Keluar dari Akun',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppTheme.dangerColor)),
          ),
        ],
      ),
    );
  }

  void _toast(String msg) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text(msg, style: const TextStyle(fontSize: 12)),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(milliseconds: 1800),
      ));
  }

  Widget _infoRow(IconData icon, String label, String value,
      {bool multiline = false, Color iconColor = AppTheme.primaryColor}) {
    return Padding(
      padding: const EdgeInsets.all(14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, size: 16, color: iconColor),
          ),
          const SizedBox(width: McSpace.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: const TextStyle(
                        fontSize: 11, fontWeight: FontWeight.w500, color: AppTheme.mutedLight)),
                const SizedBox(height: 1),
                Text(
                  value,
                  maxLines: multiline ? 3 : 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      fontSize: 13, fontWeight: FontWeight.w700, color: AppTheme.textSecondary, height: 1.35),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _reminder({
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title,
                  style: const TextStyle(
                      fontSize: 12, fontWeight: FontWeight.w700, color: AppTheme.textSecondary)),
              const SizedBox(height: 1),
              Text(subtitle, style: const TextStyle(fontSize: 11, color: AppTheme.mutedLight)),
            ],
          ),
        ),
        Switch(
          value: value,
          activeThumbColor: AppTheme.primaryColor,
          onChanged: onChanged,
        ),
      ],
    );
  }

  Widget _divider() =>
      const Divider(height: 1, color: AppTheme.borderSoft, indent: 14, endIndent: 14);
}

// ---------------------------------------------------------------
// Edit Data Diri sheet — android.html #profileModal
// ---------------------------------------------------------------
Future<bool?> showEditProfileSheet(BuildContext context, Patient patient) {
  return showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: const Color(0x801E293B),
    builder: (_) => _EditProfileSheet(patient: patient),
  );
}

class _EditProfileSheet extends StatefulWidget {
  final Patient patient;
  const _EditProfileSheet({required this.patient});

  @override
  State<_EditProfileSheet> createState() => _EditProfileSheetState();
}

class _EditProfileSheetState extends State<_EditProfileSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _address;
  late final TextEditingController _emergencyContact;
  late final TextEditingController _emergencyPhone;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final p = widget.patient;
    _name = TextEditingController(text: p.fullName);
    _address = TextEditingController(text: p.address ?? '');
    _emergencyContact = TextEditingController(text: p.emergencyContact ?? '');
    _emergencyPhone = TextEditingController(text: p.emergencyPhone ?? '');
  }

  @override
  void dispose() {
    _name.dispose();
    _address.dispose();
    _emergencyContact.dispose();
    _emergencyPhone.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _error = null;
    });

    final provider = context.read<PatientProvider>();
    final updated = Patient(
      id: widget.patient.id,
      nik: widget.patient.nik,
      fullName: _name.text.trim(),
      birthDate: widget.patient.birthDate,
      phone: widget.patient.phone,
      address: _address.text.trim(),
      emergencyContact: _emergencyContact.text.trim(),
      emergencyPhone: _emergencyPhone.text.trim(),
      gravida: widget.patient.gravida,
      para: widget.patient.para,
      hasHypertension: widget.patient.hasHypertension,
      hasDiabetes: widget.patient.hasDiabetes,
      bloodType: widget.patient.bloodType,
      lmpDate: widget.patient.lmpDate,
      hpl: widget.patient.hpl,
      trimester: widget.patient.trimester,
      pregnancyDays: widget.patient.pregnancyDays,
      status: widget.patient.status,
    );

    final ok = await provider.updatePatient(widget.patient.id.toString(), updated);
    if (!mounted) return;
    if (ok) {
      Navigator.of(context).pop(true);
    } else {
      setState(() {
        _saving = false;
        _error = provider.errorMessage ?? 'Gagal menyimpan perubahan';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    // The sheet is drawn edge to edge over the system navigation bar, so the
    // scroll content needs that inset added itself or the save button sits
    // underneath the 3-button bar.
    final bottomInset = media.padding.bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: media.viewInsets.bottom),
      child: Container(
        constraints: BoxConstraints(
          maxHeight: (media.size.height - media.viewInsets.bottom) * .88,
        ),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              margin: const EdgeInsets.only(top: 12, bottom: 8),
              width: 40,
              height: 6,
              decoration: BoxDecoration(
                color: const Color(0xFFE2E8F0),
                borderRadius: BorderRadius.circular(999),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(McSpace.xl, 0, McSpace.lg, McSpace.md),
              child: Row(
                children: [
                  const Expanded(
                    child: Text('Edit Data Diri Pasien',
                        style: TextStyle(
                            fontSize: 15, fontWeight: FontWeight.w700, color: AppTheme.textSecondary)),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(false),
                    visualDensity: VisualDensity.compact,
                    style: IconButton.styleFrom(
                      backgroundColor: const Color(0xFFF1F5F9),
                      foregroundColor: AppTheme.muted,
                    ),
                    icon: const Icon(Icons.close, size: 18),
                  ),
                ],
              ),
            ),
            const Divider(height: 1, color: AppTheme.borderSoft),
            Flexible(
              child: SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(
                    McSpace.xl, McSpace.xl, McSpace.xl, McSpace.xl + bottomInset),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (_error != null) ...[
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                          decoration: BoxDecoration(
                            color: AppTheme.dangerBg,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppTheme.dangerBorder),
                          ),
                          child: Text(_error!,
                              style: const TextStyle(fontSize: 12, color: AppTheme.dangerColor)),
                        ),
                        const SizedBox(height: McSpace.md),
                      ],
                      _label('Nama Lengkap'),
                      TextFormField(
                        controller: _name,
                        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
                        decoration: _dec(),
                        validator: (v) => (v == null || v.trim().isEmpty) ? 'Wajib diisi' : null,
                      ),
                      const SizedBox(height: McSpace.md),
                      _label('Alamat Lengkap'),
                      TextFormField(
                        controller: _address,
                        maxLines: 2,
                        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
                        decoration: _dec(),
                      ),
                      const SizedBox(height: McSpace.md),
                      _label('Kontak Darurat (Nama)'),
                      TextFormField(
                        controller: _emergencyContact,
                        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
                        decoration: _dec(),
                      ),
                      const SizedBox(height: McSpace.md),
                      _label('Nomor Kontak Darurat'),
                      TextFormField(
                        controller: _emergencyPhone,
                        keyboardType: TextInputType.phone,
                        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
                        decoration: _dec(),
                      ),
                      const SizedBox(height: McSpace.xl),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton(
                          style: FilledButton.styleFrom(
                            backgroundColor: AppTheme.primaryColor,
                            minimumSize: const Size.fromHeight(48),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                          ),
                          onPressed: _saving ? null : _save,
                          child: _saving
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                                )
                              : const Text('Simpan Perubahan',
                                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
                        ),
                      ),
                      const SizedBox(height: McSpace.sm),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  InputDecoration _dec() => InputDecoration(
        filled: true,
        fillColor: const Color(0xFFF8FAFC),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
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
      );

  Widget _label(String text) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Text(text,
            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppTheme.textSecondary)),
      );
}

/// Trims a nullable string for display; blank/"." placeholders become null so
/// the UI renders a clean "-" instead of a stray dot.
String? _clean(String? v) {
  if (v == null) return null;
  final t = v.trim();
  if (t.isEmpty || t == '.') return null;
  return t;
}
