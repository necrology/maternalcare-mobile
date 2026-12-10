import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:maternalcare/constants/app_theme.dart';
import 'package:maternalcare/models/monitoring_model.dart';
import 'package:maternalcare/providers/patient_provider.dart';
import 'package:maternalcare/widgets/mc.dart';
import 'package:provider/provider.dart';

/// Bottom-sheet style form to record a new ANC visit.
class TambahMonitoringScreen extends StatefulWidget {
  const TambahMonitoringScreen({super.key});

  @override
  State<TambahMonitoringScreen> createState() => _TambahMonitoringScreenState();
}

class _TambahMonitoringScreenState extends State<TambahMonitoringScreen> {
  final _formKey = GlobalKey<FormState>();
  final _sys = TextEditingController();
  final _dia = TextEditingController();
  final _hr = TextEditingController();
  final _temp = TextEditingController();
  final _rr = TextEditingController();
  final _spo2 = TextEditingController();
  final _djj = TextEditingController();
  final _hb = TextEditingController();
  final _tfu = TextEditingController();
  final _week = TextEditingController();
  final _notes = TextEditingController();

  final _symptoms = <String>{};
  DateTime _visitDate = DateTime.now();
  bool _saving = false;
  String? _error;
  String? _patientId;
  bool _started = false;

  static const _symptomOptions = [
    'Pusing hebat',
    'Pandangan kabur',
    'Bengkak kaki/wajah',
    'Nyeri ulu hati',
    'Gerakan janin berkurang',
  ];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    final arg = ModalRoute.of(context)?.settings.arguments;
    if (arg is String) _patientId = arg;
    if (arg is int) _patientId = arg.toString();
    if (_patientId == null) {
      _patientId = context.read<PatientProvider>().selectedPatient?.id.toString();
    }
  }

  @override
  void dispose() {
    for (final c in [_sys, _dia, _hr, _temp, _rr, _spo2, _djj, _hb, _tfu, _week, _notes]) {
      c.dispose();
    }
    super.dispose();
  }

  Triase get _preview => triaseOf(Monitoring(
        visitDate: _visitDate,
        bpSystolic: int.tryParse(_sys.text),
        bpDiastolic: int.tryParse(_dia.text),
        heartRate: int.tryParse(_hr.text),
        temperature: double.tryParse(_temp.text),
        respiratoryRate: int.tryParse(_rr.text),
        spo2: int.tryParse(_spo2.text),
        djj: int.tryParse(_djj.text),
        symptoms: _symptoms.join(', '),
      ));

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _visitDate,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now(),
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(colorScheme: const ColorScheme.light(primary: AppTheme.primaryColor)),
        child: child!,
      ),
    );
    if (picked != null) setState(() => _visitDate = picked);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_patientId == null) {
      setState(() => _error = 'Pilih pasien terlebih dahulu');
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });

    final record = Monitoring(
      patientId: int.tryParse(_patientId!) ?? 0,
      visitDate: _visitDate,
      gestationalWeek: int.tryParse(_week.text) ?? 0,
      bpSystolic: int.tryParse(_sys.text),
      bpDiastolic: int.tryParse(_dia.text),
      heartRate: int.tryParse(_hr.text),
      temperature: double.tryParse(_temp.text),
      respiratoryRate: int.tryParse(_rr.text),
      spo2: int.tryParse(_spo2.text),
      djj: int.tryParse(_djj.text),
      hbLevel: double.tryParse(_hb.text),
      uterineHeight: double.tryParse(_tfu.text),
      symptoms: _symptoms.join(', '),
      notes: _notes.text.trim(),
    );

    final ok = await context.read<PatientProvider>().createMonitoring(_patientId!, record);
    if (!mounted) return;
    setState(() => _saving = false);

    if (ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_preview == Triase.merah
              ? 'Tersimpan — peringatan: status BAHAYA'
              : 'Kunjungan berhasil disimpan'),
          backgroundColor: _preview == Triase.merah ? AppTheme.warnColor : AppTheme.okColor,
        ),
      );
      Navigator.pop(context, true);
    } else {
      setState(() => _error = 'Gagal menyimpan kunjungan');
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = _preview;

    return Scaffold(
      backgroundColor: AppTheme.bg,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 2,
        title: const Text(
          'Kunjungan ANC Baru',
          style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppTheme.textSecondary),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Center(child: TriaseBadge(triase: t, long: true)),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
          children: [
            if (_error != null) ...[
              _errorNote(_error!),
              const SizedBox(height: McSpace.md),
            ],
            if (t == Triase.merah)
              _banner('Perhatian: Parameter menunjukkan risiko bahaya. Segera koordinasikan rujukan.')
            else if (t == Triase.kuning)
              _banner('Beberapa nilai di luar rentang ideal — status waspada.')
            else
              const SizedBox.shrink(),
            if (t != Triase.hijau) const SizedBox(height: McSpace.md),

            _section('Informasi Kunjungan', [
              Row(
                children: [
                  Expanded(child: _dateField()),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _num('Usia Kehamilan', _week, hint: '28', suffix: 'mgg'),
                  ),
                ],
              ),
            ]),
            const SizedBox(height: McSpace.lg),
            _section('Tanda-Tanda Vital', [
              Row(
                children: [
                  Expanded(child: _num('Sistolik', _sys, hint: '120', suffix: 'Sis')),
                  const SizedBox(width: 12),
                  Expanded(child: _num('Diastolik', _dia, hint: '80', suffix: 'Dia')),
                ],
              ),
              const SizedBox(height: McSpace.md),
              Row(
                children: [
                  Expanded(child: _num('Nadi', _hr, hint: '84', suffix: 'bpm')),
                  const SizedBox(width: 12),
                  Expanded(child: _num('Suhu', _temp, hint: '36.6', suffix: '°C', decimal: true)),
                ],
              ),
              const SizedBox(height: McSpace.md),
              Row(
                children: [
                  Expanded(child: _num('Napas', _rr, hint: '20', suffix: 'x/m')),
                  const SizedBox(width: 12),
                  Expanded(child: _num('SpO₂', _spo2, hint: '98', suffix: '%')),
                ],
              ),
            ]),
            const SizedBox(height: McSpace.lg),
            _section('Janin & Pemeriksaan', [
              Row(
                children: [
                  Expanded(child: _num('DJJ', _djj, hint: '142', suffix: 'bpm')),
                  const SizedBox(width: 12),
                  Expanded(child: _num('Hb', _hb, hint: '11.5', suffix: 'g/dL', decimal: true)),
                  const SizedBox(width: 12),
                  Expanded(child: _num('TFU', _tfu, hint: '28', suffix: 'cm', decimal: true)),
                ],
              ),
            ]),
            const SizedBox(height: McSpace.lg),
            _section('Keluhan Penyerta', [
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _symptomOptions.map((s) {
                  final active = _symptoms.contains(s);
                  return GestureDetector(
                    onTap: () => setState(() {
                      if (active) {
                        _symptoms.remove(s);
                      } else {
                        _symptoms.add(s);
                      }
                    }),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 150),
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                      decoration: BoxDecoration(
                        color: active ? AppTheme.dangerBg : AppTheme.bg,
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(color: active ? AppTheme.dangerBorder : AppTheme.border),
                      ),
                      child: Text(
                        s,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                          color: active ? AppTheme.dangerColor : AppTheme.muted,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ]),
            const SizedBox(height: McSpace.lg),
            _section('Catatan', [
              TextFormField(
                controller: _notes,
                maxLines: 3,
                style: const TextStyle(fontSize: 13),
                decoration: _decoration('Misal: istirahat cukup, gerakan janin aktif…'),
              ),
            ]),
            const SizedBox(height: McSpace.xxl),
            FilledButton(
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
                  : const Text('Simpan Kunjungan',
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
            ),
          ],
        ),
      ),
    );
  }

  // ---------- Building blocks ----------

  Widget _section(String title, List<Widget> children) => McCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title.toUpperCase(),
              style: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w800,
                letterSpacing: .6,
                color: AppTheme.mutedLight,
              ),
            ),
            const SizedBox(height: McSpace.md),
            ...children,
          ],
        ),
      );

  Widget _num(String label, TextEditingController controller,
      {String? hint, String? suffix, bool decimal = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppTheme.textSecondary)),
        const SizedBox(height: 5),
        TextFormField(
          controller: controller,
          keyboardType: TextInputType.numberWithOptions(decimal: decimal),
          onChanged: (_) => setState(() {}),
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp(decimal ? r'[0-9.]' : r'[0-9]')),
          ],
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
          decoration: _decoration(hint).copyWith(
            suffixText: suffix,
            suffixStyle: const TextStyle(fontSize: 10, color: AppTheme.mutedLight),
          ),
        ),
      ],
    );
  }

  Widget _dateField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Tanggal',
            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppTheme.textSecondary)),
        const SizedBox(height: 5),
        InkWell(
          onTap: _pickDate,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            decoration: BoxDecoration(
              color: AppTheme.bg,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppTheme.border),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    '${_visitDate.day.toString().padLeft(2, '0')}/'
                    '${_visitDate.month.toString().padLeft(2, '0')}/${_visitDate.year}',
                    style: const TextStyle(fontSize: 13, color: AppTheme.textSecondary),
                  ),
                ),
                const Icon(Icons.calendar_today_outlined, size: 16, color: AppTheme.mutedLight),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _banner(String msg) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: _preview == Triase.merah ? AppTheme.dangerBg : AppTheme.warnBg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
              color: _preview == Triase.merah ? AppTheme.dangerBorder : AppTheme.warnBorder),
        ),
        child: Row(
          children: [
            Icon(Icons.warning_amber_rounded,
                size: 16,
                color: _preview == Triase.merah ? AppTheme.dangerColor : AppTheme.warnColor),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                msg,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: _preview == Triase.merah ? AppTheme.dangerColor : AppTheme.warnColor,
                ),
              ),
            ),
          ],
        ),
      );

  Widget _errorNote(String msg) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: AppTheme.dangerBg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppTheme.dangerBorder),
        ),
        child: Row(
          children: [
            const Icon(Icons.error_outline, size: 16, color: AppTheme.dangerColor),
            const SizedBox(width: 8),
            Expanded(child: Text(msg, style: const TextStyle(fontSize: 12, color: AppTheme.dangerColor))),
          ],
        ),
      );

  InputDecoration _decoration(String? hint) => InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(fontSize: 13, color: AppTheme.mutedLight),
        filled: true,
        fillColor: AppTheme.bg,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: AppTheme.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: AppTheme.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppTheme.primaryColor, width: 1.5),
        ),
      );
}
