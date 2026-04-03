class WaterEntry {
  final int amountMl;
  final DateTime timestamp;
  final String label;
  final String icon;

  const WaterEntry({
    required this.amountMl,
    required this.timestamp,
    required this.label,
    required this.icon,
  });

  WaterEntry copyWith({
    int? amountMl,
    DateTime? timestamp,
    String? label,
    String? icon,
  }) {
    return WaterEntry(
      amountMl: amountMl ?? this.amountMl,
      timestamp: timestamp ?? this.timestamp,
      label: label ?? this.label,
      icon: icon ?? this.icon,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is WaterEntry &&
          runtimeType == other.runtimeType &&
          timestamp == other.timestamp &&
          amountMl == other.amountMl;

  @override
  int get hashCode => timestamp.hashCode ^ amountMl.hashCode;
}
