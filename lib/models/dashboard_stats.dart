import 'dart:convert';

/// Aggregated dashboard statistics widget data
class DashboardStats {
  final int totalPregnant;
  final int highRisk;
  final int dueThisMonth;
  final int deliveriesThisMonth;
  final double riskPercentage;
  final List<Map<String, dynamic>> breakdownByTrimester;
  final List<Map<String, dynamic>> monthlyTrend;

  DashboardStats({
    this.totalPregnant = 0,
    this.highRisk = 0,
    this.dueThisMonth = 0,
    this.deliveriesThisMonth = 0,
    this.riskPercentage = 0.0,
    this.breakdownByTrimester = const [],
    this.monthlyTrend = const [],
  });

  factory DashboardStats.fromJson(Map<String, dynamic> json) => DashboardStats(
        totalPregnant: json['total_pregnant'] ?? 0,
        highRisk: json['high_risk'] ?? 0,
        dueThisMonth: json['due_this_month'] ?? 0,
        deliveriesThisMonth: json['deliveries_this_month'] ?? 0,
        riskPercentage: (json['risk_percentage'] ?? 0).toDouble(),
        breakdownByTrimester: json['breakdown_by_trimester'] != null
            ? List<Map<String, dynamic>>.from(json['breakdown_by_trimester'])
            : [],
        monthlyTrend: json['monthly_trend'] != null
            ? List<Map<String, dynamic>>.from(json['monthly_trend'])
            : [],
      );

  factory DashboardStats.fromRawJson(String str) =>
      DashboardStats.fromJson(jsonDecode(str));

  String toJson() => jsonEncode(toJsonMap());

  Map<String, dynamic> toJsonMap() => {
        'total_pregnant': totalPregnant,
        'high_risk': highRisk,
        'due_this_month': dueThisMonth,
        'deliveries_this_month': deliveriesThisMonth,
        'risk_percentage': riskPercentage,
        'breakdown_by_trimester': breakdownByTrimester,
        'monthly_trend': monthlyTrend,
      };

  int get lowRisk => totalPregnant - highRisk;
  double get deliveryRate =>
      totalPregnant > 0 ? (deliveriesThisMonth / totalPregnant * 100) : 0;
}
