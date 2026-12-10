import 'package:flutter/material.dart';
import 'package:maternalcare/constants/app_theme.dart';
import 'package:maternalcare/models/patient_model.dart';
import 'package:maternalcare/providers/patient_provider.dart';

import 'package:maternalcare/widgets/mc.dart';
import 'package:provider/provider.dart';

/// Create / edit patient form. Pass a [patient] argument to edit.
class TambahPasienScreen extends StatefulWidget {
  const TambahPasienScreen({super.key});

  @override
  State<TambahPasienScreen> createState() => _TambahPasienScreenState();
}

class _TambahPasienScreenState extends State<TambahPasienScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nik = TextEditingController();
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _address = TextEditingController();
  final _emergencyName = TextEditingController();
  final _emergencyPhone = TextEditingController();

  DateTime? _birthDate;
  DateTime? _lmpDate;
  int _gravida = 1;
  int _para = 0;
  String _bloodType = '';
  bool _hypertension = false;
  bool _diabetes = false;

  Patient? _editing;
  bool _saving = false;
  String? _error;
  bool _initialised = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialised) return;
    _initialised = true;

    final arg = ModalRoute.of(context)?.settings.arguments;
    if (arg is Patient) {
      _editing = arg;
      _nik.text = arg.nik;
      _name.text = arg.fullName;
      _phone.text = arg.phone ?? '';
      _address.text = arg.address ?? '';
      _emergencyName.text = arg.emergencyContact ?? '';
      _emergencyPhone.text = arg.emergencyPhone ?? '';
      _birthDate = arg.birthDate;
      _lmpDate = arg.lmpDate;
      _gravida = arg.gravida;
      _para = arg.para;
      _bloodType = arg.bloodType ?? '';
      _hypertension = arg.hasHypertension;
      _diabetes = arg.hasDiabetes;
    }
  }

  @override
  void dispose() {
    _nik.dispose();
    _name.dispose();
    _phone.dispose();
    _address.dispose();
    _emergencyName.dispose();
    _emergencyPhone.dispose();
    super.dispose();
  }

  Future<void> _pickDate({required bool forLmp}) async {
    final initial = (forLmp ? _lmpDate : _birthDate) ?? DateTime(1995);
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(1940),
      lastDate: DateTime.now(),
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: const ColorScheme.light(primary: AppTheme.primaryColor),
        ),
        child: child!,
      ),
    );
    if (picked == null) return;
    setState(() {
      if (forLmp) {
        _lmpDate = picked;
      } else {
        _birthDate = picked;
      }
    });
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _error = null;
    });

    final patient = Patient(
      nik: _nik.text.trim(),
      fullName: _name.text.trim(),
      birthDate: _birthDate,
      phone: _phone.text.trim(),
      address: _address.text.trim(),
      emergencyContact: _emergencyName.text.trim(),
      emergencyPhone: _emergencyPhone.text.trim(),
      gravida: _gravida,
      para: _para,
      bloodType: _bloodType.isEmpty ? null : _bloodType,
      lmpDate: _lmpDate,
      hasHypertension: _hypertension,
      hasDiabetes: _diabetes,
    );

    final provider = context.read<PatientProvider>();
    final ok = _editing == null
        ? await provider.createPatient(patient)
        : await provider.updatePatient(_editing!.id.toString(), patient);

    if (!mounted) return;
    setState(() => _saving = false);

    if (ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_editing == null ? 'Pasien berhasil ditambahkan' : 'Data pasien diperbarui'),
          backgroundColor: AppTheme.okColor,
        ),
      );
      Navigator.pop(context);
    } else {
      setState(() => _error = provider.errorMessage ?? 'Gagal menyimpan pasien');
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = _editing != null;

    return Scaffold(
      backgroundColor: AppTheme.bg,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 2,
        title: Text(
          isEditing ? 'Ubah Data Pasien' : 'Tambah Pasien',
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppTheme.textSecondary),
        ),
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
            _section('Identitas', [
              _field('NIK', _nik,
                  hint: '16 digit sesuai KTP',
                  keyboard: TextInputType.number,
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) return 'NIK wajib diisi';
                    if (v.trim().length != 16) return 'NIK harus 16 digit';
                    return null;
                  }),
              const SizedBox(height: McSpace.md),
              _field('Nama Lengkap', _name,
                  hint: 'Ny. Dewi Kartika',
                  validator: (v) => (v == null || v.trim().isEmpty) ? 'Nama wajib diisi' : null),
              const SizedBox(height: McSpace.md),
              Row(
                children: [
                  Expanded(child: _dateField('Tanggal Lahir', _birthDate, () => _pickDate(forLmp: false))),
                  const SizedBox(width: 12),
                  Expanded(child: _field('No. Telepon', _phone, hint: '08xxxxxxxxxx', keyboard: TextInputType.phone)),
                ],
              ),
              const SizedBox(height: McSpace.md),
              _field('Alamat', _address, hint: 'Alamat domisili', maxLines: 2),
            ]),
            const SizedBox(height: McSpace.lg),
            _section('Kontak Darurat', [
              Row(
                children: [
                  Expanded(child: _field('Nama Kontak', _emergencyName, hint: 'Suami / keluarga')),
                  const SizedBox(width: 12),
                  Expanded(child: _field('Telepon Kontak', _emergencyPhone, keyboard: TextInputType.phone)),
                ],
              ),
            ]),
            const SizedBox(height: McSpace.lg),
            _section('Data Obstetri', [
              Row(
                children: [
                  Expanded(child: _counter('Gravida', _gravida, (v) => setState(() => _gravida = v))),
                  const SizedBox(width: 12),
                  Expanded(child: _counter('Para', _para, (v) => setState(() => _para = v))),
                ],
              ),
              const SizedBox(height: McSpace.md),
              Row(
                children: [
                  Expanded(child: _bloodTypeDropdown()),
                  const SizedBox(width: 12),
                  Expanded(child: _dateField('HPHT', _lmpDate, () => _pickDate(forLmp: true))),
                ],
              ),
            ]),
            const SizedBox(height: McSpace.lg),
            _section('Riwayat Risiko', [
              Wrap(
                spacing: 10,
                runSpacing: 8,
                children: [
                  _toggle('Hipertensi', _hypertension, AppTheme.dangerColor, AppTheme.dangerBg,
                      AppTheme.dangerBorder, (v) => setState(() => _hypertension = v)),
                  _toggle('Diabetes', _diabetes, AppTheme.warnColor, AppTheme.warnBg,
                      AppTheme.warnBorder, (v) => setState(() => _diabetes = v)),
                ],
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
                  : Text(
                      isEditing ? 'Simpan Perubahan' : 'Simpan Pasien',
                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                    ),
            ),
            const SizedBox(height: 10),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text(
                'Batal',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppTheme.muted),
              ),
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

  Widget _field(
    String label,
    TextEditingController controller, {
    String? hint,
    TextInputType? keyboard,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppTheme.textSecondary)),
        const SizedBox(height: 5),
        TextFormField(
          controller: controller,
          keyboardType: keyboard,
          maxLines: maxLines,
          validator: validator,
          style: const TextStyle(fontSize: 13),
          decoration: _decoration(hint),
        ),
      ],
    );
  }

  Widget _dateField(String label, DateTime? value, VoidCallback onTap) {
    final text = value == null
        ? 'Pilih tanggal'
        : '${value.day.toString().padLeft(2, '0')}/${value.month.toString().padLeft(2, '0')}/${value.year}';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppTheme.textSecondary)),
        const SizedBox(height: 5),
        InkWell(
          onTap: onTap,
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
                    text,
                    style: TextStyle(
                      fontSize: 13,
                      color: value == null ? AppTheme.mutedLight : AppTheme.textSecondary,
                    ),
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

  Widget _counter(String label, int value, ValueChanged<int> onChanged) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppTheme.textSecondary)),
        const SizedBox(height: 5),
        Container(
          decoration: BoxDecoration(
            color: AppTheme.bg,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppTheme.border),
          ),
          child: Row(
            children: [
              IconButton(
                onPressed: value > 0 ? () => onChanged(value - 1) : null,
                icon: const Icon(Icons.remove, size: 16),
                color: AppTheme.muted,
              ),
              Expanded(
                child: Text(
                  '$value',
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: AppTheme.textSecondary),
                ),
              ),
              IconButton(
                onPressed: () => onChanged(value + 1),
                icon: const Icon(Icons.add, size: 16),
                color: AppTheme.primaryColor,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _bloodTypeDropdown() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Gol. Darah',
            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppTheme.textSecondary)),
        const SizedBox(height: 5),
        DropdownButtonFormField<String>(
          initialValue: _bloodType.isEmpty ? null : _bloodType,
          style: const TextStyle(fontSize: 13, color: AppTheme.textSecondary),
          decoration: _decoration('Pilih'),
          items: const [
            DropdownMenuItem(value: '', child: Text('-')),
            DropdownMenuItem(value: 'A', child: Text('A')),
            DropdownMenuItem(value: 'B', child: Text('B')),
            DropdownMenuItem(value: 'AB', child: Text('AB')),
            DropdownMenuItem(value: 'O', child: Text('O')),
          ],
          onChanged: (v) => setState(() => _bloodType = v ?? ''),
        ),
      ],
    );
  }

  Widget _toggle(String label, bool active, Color fg, Color bg, Color border, ValueChanged<bool> onChanged) {
    return InkWell(
      onTap: () => onChanged(!active),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: active ? bg : AppTheme.bg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: active ? border : AppTheme.border),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              active ? Icons.check_circle : Icons.radio_button_unchecked,
              size: 16,
              color: active ? fg : AppTheme.mutedLight,
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: active ? FontWeight.w700 : FontWeight.w600,
                color: active ? fg : AppTheme.muted,
              ),
            ),
          ],
        ),
      ),
    );
  }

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
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppTheme.dangerColor),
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
}
