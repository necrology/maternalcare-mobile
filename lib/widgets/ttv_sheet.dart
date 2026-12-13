import 'package:flutter/material.dart';
import 'package:maternalcare/constants/app_theme.dart';
import 'package:maternalcare/models/monitoring_model.dart';
import 'package:maternalcare/models/patient_model.dart';
import 'package:maternalcare/providers/patient_provider.dart';
import 'package:maternalcare/widgets/mc.dart';
import 'package:provider/provider.dart';

/// Bottom sheet "Input Tanda-Tanda Vital" — 1:1 with android.html #inputModal.
/// Returns `true` when a record was saved successfully.
Future<bool?> showInputTtvSheet(BuildContext context) {
  return showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: const Color(0x801E293B),
    builder: (_) => const _InputTtvSheet(),
  );
}

class _InputTtvSheet extends StatefulWidget {
  const _InputTtvSheet();

  @override
  State<_InputTtvSheet> createState() => _InputTtvSheetState();
}

const _symptoms = [
  'Pusing hebat',
  'Pandangan kabur',
  'Bengkak kaki/wajah',
  'Nyeri ulu hati',
  'Gerakan janin berkurang',
];

/// Symptoms that are true pre-eclampsia / fetal-distress red flags
/// (rendered in rose, the rest in amber).
const _redFlagSymptoms = {
  'Pusing hebat',
  'Pandangan kabur',
  'Nyeri ulu hati',
  'Gerakan janin berkurang',
};

class _InputTtvSheetState extends State<_InputTtvSheet> {
  final _formKey = GlobalKey<FormState>();
  final _sys = TextEditingController();
  final _dia = TextEditingController();
  final _hr = TextEditingController();
  final _temp = TextEditingController();
  final _rr = TextEditingController(text: '20');
  final _spo2 = TextEditingController(text: '98');
  final _djj = TextEditingController();
  final _notes = TextEditingController();

  final Set<String> _selected = {};
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _sys.dispose();
    _dia.dispose();
    _hr.dispose();
    _temp.dispose();
    _rr.dispose();
    _spo2.dispose();
    _djj.dispose();
    _notes.dispose();
    super.dispose();
  }

  int? _int(TextEditingController c) => int.tryParse(c.text.trim());
  double? _dbl(TextEditingController c) => double.tryParse(c.text.trim().replaceAll(',', '.'));

  /// Live triage preview, mirroring the template's updateLivePreview().
  Monitoring get _draft => Monitoring(
        visitDate: DateTime.now(),
        bpSystolic: _int(_sys),
        bpDiastolic: _int(_dia),
        heartRate: _int(_hr),
        temperature: _dbl(_temp),
        respiratoryRate: _int(_rr),
        spo2: _int(_spo2),
        djj: _int(_djj),
        symptoms: _selected.join(', '),
      );

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _error = null;
    });

    final provider = context.read<PatientProvider>();
    Patient? patient = provider.selectedPatient ??
        (provider.patients.isNotEmpty ? provider.patients.first : null);
    if (patient == null && provider.patients.isEmpty) {
      await provider.fetchPatients();
      patient = provider.patients.isNotEmpty ? provider.patients.first : null;
    }
    if (patient == null) {
      setState(() {
        _saving = false;
        _error = 'Data pasien tidak ditemukan. Coba muat ulang.';
      });
      return;
    }

    final ok = await provider.createMonitoring(patient.id.toString(), _draft);
    if (!mounted) return;
    if (ok) {
      Navigator.of(context).pop(true);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Data tersimpan • Status: ${triaseOf(_draft).label}'),
          backgroundColor: const Color(0xFF0F172A),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } else {
      setState(() {
        _saving = false;
        _error = provider.errorMessage ?? 'Gagal menyimpan data TTV';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final triase = triaseOf(_draft);
    final hasBp = _int(_sys) != null && _int(_dia) != null;
    final media = MediaQuery.of(context);
    // The sheet is drawn edge to edge over the system navigation bar, so the
    // scroll content needs that inset added itself or the last field and the
    // save button sit underneath the 3-button bar.
    final bottomInset = media.padding.bottom;

    return Padding(
      // Lift above the keyboard when it is open.
      padding: EdgeInsets.only(bottom: media.viewInsets.bottom),
      child: Container(
        // Cap the height against the area that is actually usable, so a tall
        // sheet cannot extend behind the navigation bar it was sized past.
        constraints: BoxConstraints(
          maxHeight: (media.size.height - media.viewInsets.bottom) * .9,
        ),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Drag handle
            Container(
              margin: const EdgeInsets.only(top: 12, bottom: 8),
              width: 40,
              height: 6,
              decoration: BoxDecoration(
                color: const Color(0xFFE2E8F0),
                borderRadius: BorderRadius.circular(999),
              ),
            ),

            // Header + live triage preview
            Padding(
              padding: const EdgeInsets.fromLTRB(McSpace.xl, 0, McSpace.lg, McSpace.md),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Input Tanda-Tanda Vital',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Row(
                          children: [
                            const Text(
                              'Estimasi Status:',
                              style: TextStyle(fontSize: 11, color: AppTheme.muted),
                            ),
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: hasBp ? triase.bg : const Color(0xFFF1F5F9),
                                borderRadius: BorderRadius.circular(999),
                                border: Border.all(
                                  color: hasBp ? triase.borderColor : AppTheme.border,
                                ),
                              ),
                              child: Text(
                                hasBp ? triase.label : 'Menunggu input',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
                                  color: hasBp ? triase.fg : AppTheme.muted,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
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

            // Form
            Flexible(
              child: SingleChildScrollView(
                // Reserve the system navigation bar plus the normal gutter, so
                // the last field can scroll clear of the 3-button bar instead
                // of being cut off behind it.
                padding: EdgeInsets.fromLTRB(
                  McSpace.xl,
                  McSpace.xl,
                  McSpace.xl,
                  McSpace.xl + bottomInset,
                ),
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
                          child: Row(
                            children: [
                              const Icon(Icons.error_outline, size: 16, color: AppTheme.dangerColor),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(_error!,
                                    style: const TextStyle(fontSize: 12, color: AppTheme.dangerColor)),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: McSpace.md),
                      ],

                      // Blood pressure
                      const _FormLabel('Tekanan Darah (mmHg)', required_: true),
                      Row(
                        children: [
                          Expanded(child: _suffixField(_sys, 'Sis', hint: '120', min: 60, max: 240)),
                          const SizedBox(width: McSpace.md),
                          Expanded(child: _suffixField(_dia, 'Dia', hint: '80', min: 40, max: 150)),
                        ],
                      ),
                      const SizedBox(height: McSpace.md),

                      // Nadi + suhu
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const _FormLabel('Nadi Ibu (bpm)', required_: true),
                                _field(_hr, hint: '84', min: 40, max: 180),
                              ],
                            ),
                          ),
                          const SizedBox(width: McSpace.md),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const _FormLabel('Suhu Tubuh (°C)', required_: true),
                                _field(_temp, hint: '36.6', min: 34, max: 42, decimal: true),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: McSpace.md),

                      // RR + SpO2
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const _FormLabel('Laju Napas (x/mnt)'),
                                _field(_rr, hint: '20', min: 10, max: 50),
                              ],
                            ),
                          ),
                          const SizedBox(width: McSpace.md),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const _FormLabel('SpO2 (%)'),
                                _field(_spo2, hint: '98', min: 70, max: 100),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: McSpace.md),

                      // DJJ
                      const _FormLabel('Denyut Jantung Janin / DJJ (bpm)', required_: true),
                      _field(_djj, hint: '142 (Normal: 110 - 160)', min: 60, max: 220),
                      const SizedBox(height: McSpace.md),

                      // Symptoms
                      const _FormLabel('Keluhan Penyerta (Opsional)'),
                      const SizedBox(height: 2),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: _symptoms.map((s) {
                          final active = _selected.contains(s);
                          final isRed = _redFlagSymptoms.contains(s);
                          return InkWell(
                            borderRadius: BorderRadius.circular(999),
                            onTap: () {
                              Feedback.forTap(context);
                              setState(() {
                                active ? _selected.remove(s) : _selected.add(s);
                              });
                            },
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 150),
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                              decoration: BoxDecoration(
                                color: active
                                    ? (isRed ? const Color(0xFFFFE4E6) : const Color(0xFFFEF3C7))
                                    : const Color(0xFFF1F5F9),
                                borderRadius: BorderRadius.circular(999),
                                border: Border.all(
                                  color: active
                                      ? (isRed ? const Color(0xFFFDA4AF) : const Color(0xFFFCD34D))
                                      : Colors.transparent,
                                ),
                              ),
                              child: Text(
                                s,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                                  color: active
                                      ? (isRed ? const Color(0xFFBE123C) : const Color(0xFF92400E))
                                      : AppTheme.textSecondary,
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: McSpace.md),

                      // Notes
                      const _FormLabel('Catatan Tambahan'),
                      TextFormField(
                        controller: _notes,
                        maxLines: 2,
                        style: const TextStyle(fontSize: 12),
                        decoration: _decoration('Istirahat cukup, gerakan janin aktif…'),
                      ),
                      const SizedBox(height: McSpace.xl),

                      // Submit
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton(
                          style: FilledButton.styleFrom(
                            backgroundColor: AppTheme.primaryColor,
                            minimumSize: const Size.fromHeight(50),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                          ),
                          onPressed: _saving ? null : _save,
                          child: _saving
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                                )
                              : const Text(
                                  'Simpan Data TTV',
                                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                                ),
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

  // ---------- form helpers ----------

  InputDecoration _decoration(String hint) => InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(fontSize: 12, color: AppTheme.mutedLight),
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

  Widget _field(
    TextEditingController controller, {
    String? hint,
    int? min,
    int? max,
    bool decimal = false,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: TextInputType.numberWithOptions(decimal: decimal),
      onChanged: (_) => setState(() {}),
      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
      decoration: _decoration(hint ?? ''),
      validator: (v) {
        if (v == null || v.trim().isEmpty) return 'Wajib diisi';
        final n = double.tryParse(v.trim().replaceAll(',', '.'));
        if (n == null) return 'Angka tidak valid';
        if (min != null && n < min) return 'Min $min';
        if (max != null && n > max) return 'Maks $max';
        return null;
      },
    );
  }

  Widget _suffixField(
    TextEditingController controller,
    String suffix, {
    String? hint,
    int? min,
    int? max,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: TextInputType.number,
      onChanged: (_) => setState(() {}),
      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
      decoration: _decoration(hint ?? '').copyWith(
        suffixIcon: Padding(
          padding: const EdgeInsets.only(right: 12),
          child: Align(
            alignment: Alignment.centerRight,
            widthFactor: 1,
            child: Text(
              suffix,
              style: const TextStyle(fontSize: 11, color: AppTheme.mutedLight, fontWeight: FontWeight.w500),
            ),
          ),
        ),
      ),
      validator: (v) {
        if (v == null || v.trim().isEmpty) return 'Wajib diisi';
        final n = int.tryParse(v.trim());
        if (n == null) return 'Angka tidak valid';
        if (min != null && n < min) return 'Min $min';
        if (max != null && n > max) return 'Maks $max';
        return null;
      },
    );
  }
}

class _FormLabel extends StatelessWidget {
  final String text;
  final bool required_;
  const _FormLabel(this.text, {this.required_ = false});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          Text(
            text,
            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppTheme.textSecondary),
          ),
          if (required_)
            const Text(' *', style: TextStyle(fontSize: 11, color: AppTheme.dangerColor)),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------
// Emergency contact sheet — android.html #emergencyModal
// ---------------------------------------------------------------
Future<void> showEmergencySheet(BuildContext context) {
  return showDialog<void>(
    context: context,
    barrierColor: const Color(0x801E293B),
    builder: (ctx) => Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        padding: const EdgeInsets.all(McSpace.xl),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: AppTheme.dangerBg,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Icon(Icons.warning_amber_rounded, color: AppTheme.dangerColor, size: 24),
                ),
                const SizedBox(width: McSpace.md),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Panggilan Darurat',
                          style: TextStyle(
                              fontSize: 15, fontWeight: FontWeight.w700, color: AppTheme.textSecondary)),
                      Text('Segera hubungi faskes jika status Bahaya',
                          style: TextStyle(fontSize: 11, color: AppTheme.muted)),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: McSpace.lg),
            InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () {
                Feedback.forTap(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Menghubungi IGD PONEK / Ambulans — 119'),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              },
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppTheme.dangerBg,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppTheme.dangerBorder),
                ),
                child: Row(
                  children: const [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('IGD PONEK / Ambulans',
                              style: TextStyle(
                                  fontSize: 12, fontWeight: FontWeight.w700, color: Color(0xFFBE123C))),
                          Text('Layanan Darurat 119',
                              style: TextStyle(fontSize: 11, color: Color(0xFFE11D48))),
                        ],
                      ),
                    ),
                    Icon(Icons.call, size: 18, color: Color(0xFFE11D48)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: McSpace.sm),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppTheme.borderSoft),
              ),
              child: const Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Kontak Keluarga (Suami)',
                            style: TextStyle(
                                fontSize: 12, fontWeight: FontWeight.w700, color: AppTheme.textSecondary)),
                        Text('Tersimpan di Data Diri pasien',
                            style: TextStyle(fontSize: 11, color: AppTheme.muted)),
                      ],
                    ),
                  ),
                  Icon(Icons.phone_forwarded, size: 18, color: AppTheme.primaryColor),
                ],
              ),
            ),
            const SizedBox(height: McSpace.lg),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFFF1F5F9),
                  foregroundColor: AppTheme.textSecondary,
                  minimumSize: const Size.fromHeight(44),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: () => Navigator.of(ctx).pop(),
                child: const Text('Tutup', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
