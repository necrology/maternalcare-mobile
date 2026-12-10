// Smoke test for the MaternalCare patient app.
//
// The default counter test does not apply to this app; verify instead that
// the triage engine produces the expected obstetric categories.

import 'package:flutter_test/flutter_test.dart';
import 'package:maternalcare/models/monitoring_model.dart';
import 'package:maternalcare/widgets/mc.dart';

Monitoring _record({
  int? sys,
  int? dia,
  int? hr,
  double? temp,
  int? rr,
  int? spo2,
  int? djj,
  double? hb,
  String symptoms = '',
}) =>
    Monitoring(
      visitDate: DateTime(2026, 11, 23),
      bpSystolic: sys,
      bpDiastolic: dia,
      heartRate: hr,
      temperature: temp,
      respiratoryRate: rr,
      spo2: spo2,
      djj: djj,
      hbLevel: hb,
      symptoms: symptoms,
    );

void main() {
  test('normal pregnancy vitals are Hijau', () {
    expect(
      triaseOf(_record(sys: 120, dia: 78, hr: 82, temp: 36.6, rr: 20, spo2: 99, djj: 142)),
      Triase.hijau,
    );
  });

  test('hypertension 140-159 with red flag escalates to Merah', () {
    // Pre-eclampsia with severe features: BP >=140/90 + severe headache.
    expect(
      triaseOf(_record(
        sys: 146,
        dia: 96,
        hr: 98,
        temp: 36.9,
        rr: 22,
        spo2: 97,
        djj: 148,
        symptoms: 'Pusing hebat',
      )),
      Triase.merah,
    );
  });

  test('isolated hypertension without red flags is Kuning', () {
    expect(
      triaseOf(_record(sys: 146, dia: 92, hr: 84, temp: 36.8, rr: 20, spo2: 98, djj: 148)),
      Triase.kuning,
    );
  });

  test('fetal heart rate outside 110-160 is Merah (gawat janin)', () {
    expect(
      triaseOf(_record(sys: 120, dia: 78, hr: 82, temp: 36.6, rr: 20, spo2: 99, djj: 104)),
      Triase.merah,
    );
  });

  test('severe anaemia Hb < 7 is Merah, Hb 7-11 is Kuning', () {
    expect(
      triaseOf(_record(sys: 118, dia: 76, hr: 84, temp: 36.6, rr: 18, spo2: 99, djj: 140, hb: 6.2)),
      Triase.merah,
    );
    expect(
      triaseOf(_record(sys: 118, dia: 76, hr: 84, temp: 36.6, rr: 18, spo2: 99, djj: 140, hb: 10.2)),
      Triase.kuning,
    );
  });

  test('MAP is computed as DBP + (SBP - DBP) / 3', () {
    expect(meanArterialPressure(120, 80), closeTo(93.33, 0.01));
  });
}
