enum ThreatSeverity {
  low,
  medium,
  high,
  critical;

  String get labelAr => switch (this) {
    ThreatSeverity.low => 'منخفض',
    ThreatSeverity.medium => 'متوسط',
    ThreatSeverity.high => 'مرتفع',
    ThreatSeverity.critical => 'خطير',
  };
}

enum ScanType {
  quick,
  full,
  custom;

  String get labelAr => switch (this) {
    ScanType.quick => 'فحص سريع',
    ScanType.full => 'فحص كامل',
    ScanType.custom => 'فحص مخصص',
  };

  String get descriptionAr => switch (this) {
    ScanType.quick => 'يفحص التطبيقات المثبتة ومجلد التنزيلات وملفات النظام الحساسة',
    ScanType.full => 'فحص شامل لجميع ملفات الذاكرة والوسائط وحزم APK والتخزين الخارجي',
    ScanType.custom => 'اختر ملفاً أو مجلداً محدداً لفحصه بالتواقيع والقواعد المخصصة',
  };
}

enum ScanStatus {
  idle,
  running,
  paused,
  completed,
  cancelled,
}

enum ThreatCategory {
  trojan,
  spyware,
  adware,
  ransomware,
  pup,
  custom;

  String get labelAr => switch (this) {
    ThreatCategory.trojan => 'طروادة',
    ThreatCategory.spyware => 'تجسس',
    ThreatCategory.adware => 'إعلانات ضارة',
    ThreatCategory.ransomware => 'فدية',
    ThreatCategory.pup => 'برنامج غير مرغوب',
    ThreatCategory.custom => 'توقيع مخصص',
  };
}

class SignatureRule {
  final String id;
  final String name;
  final ThreatCategory category;
  final ThreatSeverity severity;
  final String sha256;
  final String pattern;
  final String description;
  final bool isCustom;
  final DateTime addedAt;

  const SignatureRule({
    required this.id,
    required this.name,
    required this.category,
    required this.severity,
    required this.sha256,
    required this.pattern,
    required this.description,
    this.isCustom = false,
    required this.addedAt,
  });
}

class MockFileEntry {
  final String name;
  final String path;
  final int sizeKb;
  final String sha256;
  final String? builtInThreatId;
  final String? simulatedDetectionReason;

  const MockFileEntry({
    required this.name,
    required this.path,
    required this.sizeKb,
    required this.sha256,
    this.builtInThreatId,
    this.simulatedDetectionReason,
  });
}

class DetectedThreat {
  final String id;
  final String fileName;
  final String filePath;
  final String threatName;
  final ThreatCategory category;
  final ThreatSeverity severity;
  final String sha256;
  final int sizeKb;
  final String detectionMethod;
  final String description;
  final DateTime detectedAt;
  final bool quarantined;
  final bool ignored;

  const DetectedThreat({
    required this.id,
    required this.fileName,
    required this.filePath,
    required this.threatName,
    required this.category,
    required this.severity,
    required this.sha256,
    required this.sizeKb,
    required this.detectionMethod,
    required this.description,
    required this.detectedAt,
    this.quarantined = false,
    this.ignored = false,
  });

  DetectedThreat copyWith({
    bool? quarantined,
    bool? ignored,
  }) {
    return DetectedThreat(
      id: id,
      fileName: fileName,
      filePath: filePath,
      threatName: threatName,
      category: category,
      severity: severity,
      sha256: sha256,
      sizeKb: sizeKb,
      detectionMethod: detectionMethod,
      description: description,
      detectedAt: detectedAt,
      quarantined: quarantined ?? this.quarantined,
      ignored: ignored ?? this.ignored,
    );
  }
}

class QuarantineItem {
  final String id;
  final String fileName;
  final String originalPath;
  final String threatName;
  final ThreatCategory category;
  final ThreatSeverity severity;
  final String sha256;
  final int sizeKb;
  final String reason;
  final DateTime quarantinedAt;

  const QuarantineItem({
    required this.id,
    required this.fileName,
    required this.originalPath,
    required this.threatName,
    required this.category,
    required this.severity,
    required this.sha256,
    required this.sizeKb,
    required this.reason,
    required this.quarantinedAt,
  });
}

class ScanRecord {
  final String id;
  final ScanType type;
  final String targetLabel;
  final DateTime startedAt;
  final Duration duration;
  final int filesScanned;
  final List<DetectedThreat> findings;
  final bool wasCancelled;

  const ScanRecord({
    required this.id,
    required this.type,
    required this.targetLabel,
    required this.startedAt,
    required this.duration,
    required this.filesScanned,
    required this.findings,
    this.wasCancelled = false,
  });

  int get threatsCount => findings.length;
  bool get isClean => findings.isEmpty && !wasCancelled;
}

class RealtimeEvent {
  final String id;
  final String title;
  final String filePath;
  final ThreatSeverity? severity;
  final bool blocked;
  final DateTime timestamp;

  const RealtimeEvent({
    required this.id,
    required this.title,
    required this.filePath,
    this.severity,
    required this.blocked,
    required this.timestamp,
  });
}
