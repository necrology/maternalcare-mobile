import 'package:flutter/material.dart';
import 'package:maternalcare/constants/app_theme.dart';
import 'package:maternalcare/services/api_service.dart';
import 'package:maternalcare/widgets/mc.dart';

/// "Ganti Sandi" sheet — lets a patient replace their own password.
///
/// Requires the current password, so a patient who signed in with a temporary
/// password issued by a midwife can set one they will remember. A patient who
/// has forgotten their password cannot use this screen; their midwife resets it
/// from the web dashboard instead.
Future<bool?> showChangePasswordSheet(BuildContext context) {
  return showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: const Color(0x801E293B),
    builder: (_) => const _ChangePasswordSheet(),
  );
}

class _ChangePasswordSheet extends StatefulWidget {
  const _ChangePasswordSheet();

  @override
  State<_ChangePasswordSheet> createState() => _ChangePasswordSheetState();
}

class _ChangePasswordSheetState extends State<_ChangePasswordSheet> {
  final _formKey = GlobalKey<FormState>();
  final _current = TextEditingController();
  final _next = TextEditingController();
  final _confirm = TextEditingController();

  bool _obscure = true;
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _current.dispose();
    _next.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _error = null;
    });

    try {
      final res = await ApiService().put('/auth/password', data: {
        'current_password': _current.text,
        'new_password': _next.text,
      });
      final ok = res.statusCode == 200;
      if (!mounted) return;
      if (ok) {
        Navigator.of(context).pop(true);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Sandi berhasil diubah'),
            backgroundColor: Color(0xFF0F172A),
            behavior: SnackBarBehavior.floating,
          ),
        );
      } else {
        final data = res.data;
        final msg = data is Map ? data['message']?.toString() : null;
        setState(() {
          _saving = false;
          _error = msg ?? 'Gagal mengubah sandi';
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = 'Tidak dapat terhubung ke server';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final bottomInset = media.padding.bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: media.viewInsets.bottom),
      child: Container(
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
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: AppTheme.primaryBorder,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(Icons.lock_outline, size: 20, color: AppTheme.primaryHover),
                  ),
                  const SizedBox(width: McSpace.md),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Ganti Sandi',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: AppTheme.textSecondary,
                          ),
                        ),
                        Text(
                          'Masukkan sandi lama lalu sandi baru',
                          style: TextStyle(fontSize: 11, color: AppTheme.muted),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(false),
                    icon: const Icon(Icons.close, size: 20, color: AppTheme.muted),
                  ),
                ],
              ),
            ),
            Flexible(
              child: SingleChildScrollView(
                // Reserve the system navigation bar so the button is not
                // hidden behind the 3-button bar.
                padding: EdgeInsets.fromLTRB(
                  McSpace.xl,
                  McSpace.sm,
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
                              Icon(Icons.error_outline, size: 16, color: AppTheme.dangerColor),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  _error!,
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: AppTheme.dangerColor,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: McSpace.md),
                      ],
                      _field(
                        controller: _current,
                        label: 'Sandi Saat Ini',
                        hint: 'Sandi yang dipakai masuk',
                        validator: (v) => (v == null || v.isEmpty) ? 'Wajib diisi' : null,
                      ),
                      const SizedBox(height: McSpace.md),
                      _field(
                        controller: _next,
                        label: 'Sandi Baru',
                        hint: 'Minimal 8 karakter',
                        validator: (v) {
                          if (v == null || v.isEmpty) return 'Wajib diisi';
                          if (v.length < 8) return 'Minimal 8 karakter';
                          return null;
                        },
                      ),
                      const SizedBox(height: McSpace.md),
                      _field(
                        controller: _confirm,
                        label: 'Ulangi Sandi Baru',
                        hint: 'Ketik ulang sandi baru',
                        validator: (v) {
                          if (v != _next.text) return 'Sandi tidak sama';
                          return null;
                        },
                      ),
                      const SizedBox(height: McSpace.xl),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton(
                          style: FilledButton.styleFrom(
                            backgroundColor: AppTheme.primaryColor,
                            minimumSize: const Size.fromHeight(50),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                          ),
                          onPressed: _saving ? null : _submit,
                          child: _saving
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                                )
                              : const Text(
                                  'Simpan Sandi Baru',
                                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                                ),
                        ),
                      ),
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

  Widget _field({
    required TextEditingController controller,
    required String label,
    required String hint,
    required String? Function(String?) validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: AppTheme.textSecondary,
          ),
        ),
        const SizedBox(height: 6),
        TextFormField(
          controller: controller,
          obscureText: _obscure,
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(fontSize: 12, color: AppTheme.mutedLight),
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
            suffixIcon: IconButton(
              icon: Icon(
                _obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                size: 18,
                color: AppTheme.mutedLight,
              ),
              onPressed: () => setState(() => _obscure = !_obscure),
            ),
          ),
          validator: validator,
        ),
      ],
    );
  }
}
