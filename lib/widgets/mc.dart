import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:maternalcare/constants/app_theme.dart';
import 'package:maternalcare/models/monitoring_model.dart';
import 'package:maternalcare/models/patient_model.dart';

/// Triase labels, mirroring getStatus() in monitoring.html.
enum Triase { merah, kuning, hijau }

extension TriaseX on Triase {
  bool get isDanger => this == Triase.merah;
  bool get isWarn => this == Triase.kuning;

  String get label => switch (this) {
        Triase.merah => 'MERAH',
        Triase.kuning => 'KUNING',
        Triase.hijau => 'HIJAU',
      };

  String get longLabel => switch (this) {
        Triase.merah => 'MERAH • Bahaya',
        Triase.kuning => 'KUNING • Waspada',
        Triase.hijau => 'HIJAU • Normal',
      };

  Color get fg => switch (this) {
        Triase.merah => const Color(0xFFBE123C),
        Triase.kuning => const Color(0xFFB45309),
        Triase.hijau => const Color(0xFF047857),
      };

  Color get bg => switch (this) {
        Triase.merah => AppTheme.dangerBg,
        Triase.kuning => AppTheme.warnBg,
        Triase.hijau => AppTheme.okBg,
      };

  Color get borderColor => switch (this) {
        Triase.merah => AppTheme.dangerBorder,
        Triase.kuning => AppTheme.warnBorder,
        Triase.hijau => AppTheme.okBorder,
      };

  Color get dot => switch (this) {
        Triase.merah => AppTheme.dangerColor,
        Triase.kuning => AppTheme.warnColor,
        Triase.hijau => AppTheme.okColor,
      };
}

const _redFlagSymptoms = [
  'Pusing hebat',
  'Pandangan kabur',
  'Nyeri ulu hati',
  'Gerakan janin berkurang',
];

/// MAP = DBP + (SBP − DBP) / 3 — mean arterial pressure.
double meanArterialPressure(int? sys, int? dia) {
  if (sys == null || dia == null || sys <= 0 || dia <= 0) return 0;
  return dia + (sys - dia) / 3.0;
}

/// Three-tier obstetric triage, mirroring internal/clinical/triage.go.
///
///   MERAH  — hipertensi berat, preeklampsia berat, gawat janin,
///            demam tinggi, hipoksemia, anemia berat.
///   KUNING — hipertensi, hipotensi, subfebris, taki/bradikardia,
///            hipoksemia ringan, laju napas abnormal, anemia, keluhan.
///   HIJAU  — seluruh parameter dalam rentang normal kehamilan.
Triase triaseOf(Monitoring? m) {
  if (m == null) return Triase.hijau;

  final sys = m.bpSystolic ?? 0;
  final dia = m.bpDiastolic ?? 0;
  final hr = m.heartRate ?? 0;
  final temp = m.temperature ?? 0;
  final spo2 = m.spo2 ?? 100;
  final rr = m.respiratoryRate ?? 0;
  final djj = m.djj ?? 0;
  final hb = m.hbLevel ?? 0;
  final map = meanArterialPressure(sys, dia);

  final symptoms = m.symptomsList;
  final hasRedFlag = symptoms.any(_redFlagSymptoms.contains);

  // ---- MERAH ----
  if (sys >= 160 ||
      dia >= 110 ||
      ((sys >= 140 || dia >= 90) && hasRedFlag) ||
      temp >= 38.5 ||
      spo2 < 94 ||
      (djj > 0 && (djj < 110 || djj > 160)) ||
      (hb > 0 && hb < 7) ||
      symptoms.contains('Gerakan janin berkurang')) {
    return Triase.merah;
  }

  // ---- KUNING ----
  if ((sys >= 140 && sys < 160) ||
      (dia >= 90 && dia < 110) ||
      (sys > 0 && sys < 90) ||
      (dia > 0 && dia < 60) ||
      temp >= 37.6 ||
      (hr > 0 && (hr > 100 || hr < 60)) ||
      (spo2 >= 94 && spo2 < 96) ||
      (rr > 0 && (rr > 24 || rr < 12)) ||
      map >= 105 ||
      (map > 0 && map < 65) ||
      (hb > 0 && hb < 11) ||
      symptoms.isNotEmpty) {
    return Triase.kuning;
  }

  return Triase.hijau;
}

/// Small pill badge: dot + label.
class TriaseBadge extends StatelessWidget {
  final Triase triase;
  final bool long;
  const TriaseBadge({super.key, required this.triase, this.long = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: triase.bg,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: triase.borderColor),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(color: triase.dot, shape: BoxShape.circle),
          ),
          const SizedBox(width: 5),
          Text(
            long ? triase.longLabel : triase.label,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w800,
              color: triase.fg,
              letterSpacing: .3,
            ),
          ),
        ],
      ),
    );
  }
}

/// Shared spacing scale — keeps margins/padding consistent app-wide.
class McSpace {
  McSpace._();
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double xxl = 24;

  /// Standard page gutter (16px horizontal, 16px top, 24px bottom).
  static const EdgeInsets page = EdgeInsets.fromLTRB(lg, md, lg, xxl);

  /// Padding inside a card.
  static const EdgeInsets card = EdgeInsets.all(lg);

  /// Rounded corner radii.
  static const double radiusCard = 16;
  static const double radiusTile = 12;
}

/// Brand tile — a teal rounded square with the lucide heart-pulse mark.
/// Mirrors the canonical markup used on web and the HTML templates:
/// `w-10 h-10 rounded-xl bg-teal-600 text-white shadow-sm` + heart-pulse.
class BrandMark extends StatelessWidget {
  final double size;
  final bool inverted;

  const BrandMark({super.key, this.size = 40, this.inverted = false});

  static const String _heartPulseSvg = '''
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="none"
  stroke="#FFFFFF" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
  <path d="M19 14c1.49-1.46 3-3.21 3-5.5A5.5 5.5 0 0 0 16.5 3c-1.76 0-3 .5-4.5 2-1.5-1.5-2.74-2-4.5-2A5.5 5.5 0 0 0 2 8.5c0 2.3 1.5 4.05 3 5.5l7 7Z"/>
  <path d="M3.22 12H9.5l.5-1 2 4.5 2-7 1.5 3.5h5.27"/>
</svg>''';

  double get _radius => size * 0.3;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(size * 0.22),
      decoration: BoxDecoration(
        color: inverted ? Colors.white.withValues(alpha: .15) : AppTheme.primaryColor,
        borderRadius: BorderRadius.circular(_radius),
        boxShadow: inverted
            ? null
            : const [BoxShadow(color: Color(0x140F172A), blurRadius: 4, offset: Offset(0, 1))],
      ),
      child: SvgPicture.string(
        _heartPulseSvg,
        fit: BoxFit.contain,
        colorFilter: const ColorFilter.mode(Colors.white, BlendMode.srcIn),
      ),
    );
  }
}

/// Rounded white surface with a hairline border and soft shadow.
class McCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? borderColor;
  final double radius;
  final VoidCallback? onTap;

  const McCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(McSpace.lg),
    this.borderColor,
    this.radius = McSpace.radiusCard,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final content = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: borderColor ?? AppTheme.borderSoft),
        boxShadow: const [
          BoxShadow(color: Color(0x0F0F172A), blurRadius: 4, offset: Offset(0, 1)),
        ],
      ),
      child: child,
    );

    if (onTap == null) return content;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(radius),
        onTap: onTap,
        child: content,
      ),
    );
  }
}

/// Compact vital-sign tile (label + value + unit), warns in rose when abnormal.
class VitalTile extends StatelessWidget {
  final String label;
  final String value;
  final String unit;
  final IconData icon;
  final bool warn;

  const VitalTile({
    super.key,
    required this.label,
    required this.value,
    required this.unit,
    required this.icon,
    this.warn = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: warn ? const Color(0xFFFDA4AF) : AppTheme.borderSoft),
        boxShadow: const [
          BoxShadow(color: Color(0x0F0F172A), blurRadius: 4, offset: Offset(0, 1)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.muted,
                  ),
                ),
              ),
              Container(
                width: 26,
                height: 26,
                decoration: BoxDecoration(
                  color: warn ? AppTheme.dangerBg : AppTheme.primarySoft,
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Icon(
                  icon,
                  size: 14,
                  color: warn ? AppTheme.dangerColor : AppTheme.primaryColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Flexible(
                child: Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: warn ? AppTheme.dangerColor : AppTheme.textSecondary,
                  ),
                ),
              ),
              const SizedBox(width: 3),
              Text(
                unit,
                style: const TextStyle(fontSize: 10, color: AppTheme.mutedLight),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Two-letter avatar derived from a patient name.
String initialsOf(String name) {
  final cleaned = name.replaceFirst(RegExp(r'^(Ny\.|Ibu)\s+', caseSensitive: false), '');
  final parts = cleaned.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).take(2);
  return parts.map((p) => p[0]).join().toUpperCase();
}

/// Pregnancy progress helper — weeks + trimester.
int weeksOf(Patient? p) => p?.weeks ?? 0;

String trimesterLabel(int weeks) {
  if (weeks <= 13) return 'Trimester 1';
  if (weeks <= 26) return 'Trimester 2';
  return 'Trimester 3';
}

/// Indonesian short date, e.g. "12 Mei 2026" — shared by registration,
/// profile and dashboard surfaces.
String formatDateId(DateTime d) =>
    '${d.day} ${const ['Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', 'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'][d.month - 1]} ${d.year}';
