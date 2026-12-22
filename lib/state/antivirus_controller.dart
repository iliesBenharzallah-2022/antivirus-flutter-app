import 'dart:async';
import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../models/security_models.dart';

class AntivirusController extends ChangeNotifier {
  AntivirusController() {
    _seedInitialData();
  }

  final Random _random = Random();

  ThemeMode _themeMode = ThemeMode.dark;
  ThemeMode get themeMode => _themeMode;

  bool _realtimeEnabled = true;
  bool get realtimeEnabled => _realtimeEnabled;

  String _dbVersion = '2026.12.22.04';
  String get dbVersion => _dbVersion;

  DateTime _lastDbUpdate = DateTime.now().subtract(const Duration(hours: 6));
  DateTime get lastDbUpdate => _lastDbUpdate;

  bool _isUpdatingDb = false;
  bool get isUpdatingDb => _isUpdatingDb;

  double _dbUpdateProgress = 0;
  double get dbUpdateProgress => _dbUpdateProgress;

  int _totalBlockedCount = 14;
  int get totalBlockedCount => _totalBlockedCount;

  ScanStatus _scanStatus = ScanStatus.idle;
  ScanStatus get scanStatus => _scanStatus;

  ScanType _selectedScanType = ScanType.quick;
  ScanType get selectedScanType => _selectedScanType;

  String _customTarget = '/storage/emulated/0/Download';
  String get customTarget => _customTarget;

  double _scanProgress = 0;
  double get scanProgress => _scanProgress;

  int _scannedFilesCount = 0;
  int get scannedFilesCount => _scannedFilesCount;

  int _plannedTotalFiles = 0;
  int get plannedTotalFiles => _plannedTotalFiles;

  String _currentScanningFile = '';
  String get currentScanningFile => _currentScanningFile;

  DateTime? _scanStartedAt;
  ScanRecord? _lastCompletedScan;
  ScanRecord? get lastCompletedScan => _lastCompletedScan;

  final List<SignatureRule> _signatures = [];
  List<SignatureRule> get signatures => List.unmodifiable(_signatures);

  final List<DetectedThreat> _currentFindings = [];
  List<DetectedThreat> get currentFindings => List.unmodifiable(_currentFindings);

  final List<QuarantineItem> _quarantine = [];
  List<QuarantineItem> get quarantine => List.unmodifiable(_quarantine);

  final List<ScanRecord> _history = [];
  List<ScanRecord> get history => List.unmodifiable(_history);

  final List<RealtimeEvent> _realtimeEvents = [];
  List<RealtimeEvent> get realtimeEvents => List.unmodifiable(_realtimeEvents);

  List<MockFileEntry> _activeQueue = [];
  int _queueIndex = 0;
  Timer? _scanTimer;

  static const List<String> customTargetPresets = [
    '/storage/emulated/0/Download',
    '/storage/emulated/0/Android/media/WhatsApp',
    '/storage/emulated/0/Documents/APKs',
    '/storage/emulated/0/DCIM/Camera',
    '/sdcard/Bluetooth',
  ];

  int get activeUnresolvedThreats =>
      _currentFindings.where((t) => !t.quarantined && !t.ignored).length;

  int get totalFilesScannedAllTime =>
      _history.fold(0, (sum, r) => sum + r.filesScanned);

  int get totalThreatsDetectedAllTime =>
      _history.fold(0, (sum, r) => sum + r.threatsCount);

  String get protectionHeadline {
    if (_scanStatus == ScanStatus.running) return 'جاري الفحص الآن...';
    if (activeUnresolvedThreats > 0) return 'تم اكتشاف تهديدات تتطلب إجراءً';
    if (!_realtimeEnabled) return 'الحماية الفورية متوقفة';
    return 'جهازك محمي بالكامل';
  }

  String get protectionSubtitle {
    if (_scanStatus == ScanStatus.running) {
      return 'يتم تحليل الملفات ومطابقة البصمات الرقمية';
    }
    if (activeUnresolvedThreats > 0) {
      return 'لديك $activeUnresolvedThreats تهديد نشط — يُنصح بنقله إلى الحجر الصحي';
    }
    if (!_realtimeEnabled) {
      return 'قم بتفعيل المراقبة الفورية لحماية الملفات الجديدة تلقائياً';
    }
    return 'قاعدة التواقيع محدّثة • آخر فحص نظيف ومؤمّن';
  }

  void toggleTheme() {
    _themeMode = _themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    notifyListeners();
  }

  void setRealtimeEnabled(bool enabled) {
    _realtimeEnabled = enabled;
    _realtimeEvents.insert(
      0,
      RealtimeEvent(
        id: 'rt-${DateTime.now().microsecondsSinceEpoch}',
        title: enabled
            ? 'تم تفعيل المراقبة الفورية للملفات'
            : 'تم إيقاف المراقبة الفورية مؤقتاً',
        filePath: 'نظام الحماية الخلفي',
        blocked: false,
        severity: enabled ? null : ThreatSeverity.medium,
        timestamp: DateTime.now(),
      ),
    );
    notifyListeners();
  }

  void selectScanType(ScanType type) {
    _selectedScanType = type;
    notifyListeners();
  }

  void setCustomTarget(String path) {
    if (path.trim().isEmpty) return;
    _customTarget = path.trim();
    notifyListeners();
  }

  void simulateRealtimeThreat() {
    final samples = [
      (
        name: 'تم حظر ملف APK مشبوه أثناء التنزيل',
        file: '/Download/free_movies_patch_v4.apk',
        threat: 'Android.Trojan.FakeInstaller',
        category: ThreatCategory.trojan,
        severity: ThreatSeverity.high,
        reason: 'محاكاة: محاولة طلب صلاحيات SMS وقراءة جهات الاتصال دون تصريح',
      ),
      (
        name: 'تم اعتراض برنامج تجسس في المرفقات',
        file: '/WhatsApp/Documents/invoice_urgent.pdf.apk',
        threat: 'Spy.Agent.Stealer',
        category: ThreatCategory.spyware,
        severity: ThreatSeverity.critical,
        reason: 'محاكاة: امتداد مزدوج مطابق لتوقيع برامج سرقة الجلسات',
      ),
      (
        name: 'تم إيقاف ملف إعلانات مزعج تلقائياً',
        file: '/Download/battery_turbo_booster.apk',
        threat: 'Adware.PopPush.X',
        category: ThreatCategory.adware,
        severity: ThreatSeverity.medium,
        reason: 'محاكاة: نشاط إعلاني خلفي مفرط وتحويل متصفح غير مصرح',
      ),
    ];

    final pick = samples[_random.nextInt(samples.length)];
    final now = DateTime.now();

    if (_realtimeEnabled) {
      _totalBlockedCount++;
      final hash = _generateMockSha256();
      _quarantine.insert(
        0,
        QuarantineItem(
          id: 'q-${now.microsecondsSinceEpoch}',
          fileName: pick.file.split('/').last,
          originalPath: '/storage/emulated/0${pick.file}',
          threatName: pick.threat,
          category: pick.category,
          severity: pick.severity,
          sha256: hash,
          sizeKb: 1420 + _random.nextInt(6400),
          reason: pick.reason,
          quarantinedAt: now,
        ),
      );
      _realtimeEvents.insert(
        0,
        RealtimeEvent(
          id: 'rt-${now.microsecondsSinceEpoch}',
          title: '${pick.name} وعزله بالحجر الصحي',
          filePath: '/storage/emulated/0${pick.file}',
          severity: pick.severity,
          blocked: true,
          timestamp: now,
        ),
      );
    } else {
      _realtimeEvents.insert(
        0,
        RealtimeEvent(
          id: 'rt-${now.microsecondsSinceEpoch}',
          title: 'رُصد ملف مشبوه لكن الحماية الفورية متوقفة',
          filePath: '/storage/emulated/0${pick.file}',
          severity: pick.severity,
          blocked: false,
          timestamp: now,
        ),
      );
    }

    notifyListeners();
  }

  void startScan({ScanType? type}) {
    if (type != null) {
      _selectedScanType = type;
    }
    _scanTimer?.cancel();
    _currentFindings.clear();
    _scanStartedAt = DateTime.now();
    _activeQueue = _buildMockQueue(_selectedScanType, _customTarget);
    _queueIndex = 0;
    _scannedFilesCount = 0;
    _plannedTotalFiles = _selectedScanType == ScanType.full
        ? 4820
        : _selectedScanType == ScanType.quick
            ? 1240
            : 310;
    _scanProgress = 0;
    _scanStatus = ScanStatus.running;
    _currentScanningFile = _activeQueue.isNotEmpty ? _activeQueue.first.path : '';
    notifyListeners();

    final tickMs = _selectedScanType == ScanType.full
        ? 220
        : _selectedScanType == ScanType.quick
            ? 190
            : 210;

    _scanTimer = Timer.periodic(Duration(milliseconds: tickMs), (_) {
      if (_scanStatus != ScanStatus.running) return;
      _processNextFile();
    });
  }

  void pauseOrResumeScan() {
    if (_scanStatus == ScanStatus.running) {
      _scanStatus = ScanStatus.paused;
      notifyListeners();
    } else if (_scanStatus == ScanStatus.paused) {
      _scanStatus = ScanStatus.running;
      notifyListeners();
    }
  }

  void cancelScan() {
    if (_scanStatus != ScanStatus.running && _scanStatus != ScanStatus.paused) {
      return;
    }
    _scanTimer?.cancel();
    _scanStatus = ScanStatus.cancelled;
    final elapsed = DateTime.now().difference(_scanStartedAt ?? DateTime.now());
    final record = ScanRecord(
      id: 'scan-${DateTime.now().microsecondsSinceEpoch}',
      type: _selectedScanType,
      targetLabel: _targetLabelFor(_selectedScanType),
      startedAt: _scanStartedAt ?? DateTime.now(),
      duration: elapsed,
      filesScanned: _scannedFilesCount,
      findings: List.of(_currentFindings),
      wasCancelled: true,
    );
    _history.insert(0, record);
    _lastCompletedScan = record;
    notifyListeners();
  }

  void _processNextFile() {
    if (_queueIndex >= _activeQueue.length) {
      _finishScan();
      return;
    }

    final file = _activeQueue[_queueIndex];
    _queueIndex++;
    _currentScanningFile = file.path;

    final progress = _queueIndex / _activeQueue.length;
    _scanProgress = progress;
    _scannedFilesCount = (_plannedTotalFiles * progress).round();

    final matchedThreat = _evaluateFile(file);
    if (matchedThreat != null) {
      _currentFindings.insert(0, matchedThreat);
      _totalBlockedCount++;
    }

    notifyListeners();
  }

  DetectedThreat? _evaluateFile(MockFileEntry file) {
    // Match against signature rules (including user-added custom signatures!)
    for (final sig in _signatures) {
      final hashMatch =
          sig.sha256.isNotEmpty && sig.sha256.toLowerCase() == file.sha256.toLowerCase();
      final patternMatch = sig.pattern.isNotEmpty &&
          file.name.toLowerCase().contains(sig.pattern.toLowerCase());
      if (hashMatch || patternMatch) {
        return DetectedThreat(
          id: 'th-${DateTime.now().microsecondsSinceEpoch}-${_random.nextInt(999)}',
          fileName: file.name,
          filePath: file.path,
          threatName: sig.name,
          category: sig.category,
          severity: sig.severity,
          sha256: file.sha256,
          sizeKb: file.sizeKb,
          detectionMethod: hashMatch ? 'تطابق بصمة SHA-256' : 'مطابقة نمط (${sig.pattern})',
          description: sig.description,
          detectedAt: DateTime.now(),
        );
      }
    }

    // Also evaluate built-in heuristic simulation markers
    if (file.builtInThreatId != null) {
      SignatureRule? rule;
      for (final s in _signatures) {
        if (s.id == file.builtInThreatId) {
          rule = s;
          break;
        }
      }
      if (rule != null) {
        return DetectedThreat(
          id: 'th-${DateTime.now().microsecondsSinceEpoch}-${_random.nextInt(999)}',
          fileName: file.name,
          filePath: file.path,
          threatName: rule.name,
          category: rule.category,
          severity: rule.severity,
          sha256: file.sha256,
          sizeKb: file.sizeKb,
          detectionMethod: 'تحليل سلوكي (Heuristic)',
          description: file.simulatedDetectionReason ?? rule.description,
          detectedAt: DateTime.now(),
        );
      }
    }

    return null;
  }

  void _finishScan() {
    _scanTimer?.cancel();
    _scanProgress = 1.0;
    _scannedFilesCount = _plannedTotalFiles;
    _scanStatus = ScanStatus.completed;
    final elapsed = DateTime.now().difference(_scanStartedAt ?? DateTime.now());
    final record = ScanRecord(
      id: 'scan-${DateTime.now().microsecondsSinceEpoch}',
      type: _selectedScanType,
      targetLabel: _targetLabelFor(_selectedScanType),
      startedAt: _scanStartedAt ?? DateTime.now(),
      duration: elapsed.inSeconds < 1 ? const Duration(seconds: 1) : elapsed,
      filesScanned: _scannedFilesCount,
      findings: List.of(_currentFindings),
    );
    _history.insert(0, record);
    _lastCompletedScan = record;

    _realtimeEvents.insert(
      0,
      RealtimeEvent(
        id: 'rt-${DateTime.now().microsecondsSinceEpoch}',
        title: record.isClean
            ? 'اكتمل ${record.type.labelAr}: الجهاز نظيف'
            : 'اكتمل ${record.type.labelAr}: عُثر على ${record.threatsCount} تهديد',
        filePath: record.targetLabel,
        severity: record.isClean ? null : ThreatSeverity.high,
        blocked: !record.isClean,
        timestamp: DateTime.now(),
      ),
    );

    notifyListeners();
  }

  String _targetLabelFor(ScanType type) => switch (type) {
    ScanType.quick => 'التطبيقات والتنزيلات والنظام',
    ScanType.full => 'الذاكرة الداخلية والخارجية بالكامل',
    ScanType.custom => _customTarget,
  };

  void quarantineFinding(String threatId) {
    final idx = _currentFindings.indexWhere((t) => t.id == threatId);
    if (idx == -1) return;
    final finding = _currentFindings[idx];
    if (finding.quarantined) return;

    _currentFindings[idx] = finding.copyWith(quarantined: true, ignored: false);
    _quarantine.insert(
      0,
      QuarantineItem(
        id: 'q-${DateTime.now().microsecondsSinceEpoch}-${_random.nextInt(999)}',
        fileName: finding.fileName,
        originalPath: finding.filePath,
        threatName: finding.threatName,
        category: finding.category,
        severity: finding.severity,
        sha256: finding.sha256,
        sizeKb: finding.sizeKb,
        reason: finding.description,
        quarantinedAt: DateTime.now(),
      ),
    );
    _syncHistoryFinding(finding.id, quarantined: true, ignored: false);
    notifyListeners();
  }

  void quarantineAllCurrentFindings() {
    final targets = _currentFindings.where((t) => !t.quarantined && !t.ignored).toList();
    for (final finding in targets) {
      quarantineFinding(finding.id);
    }
  }

  void ignoreFinding(String threatId) {
    final idx = _currentFindings.indexWhere((t) => t.id == threatId);
    if (idx == -1) return;
    _currentFindings[idx] = _currentFindings[idx].copyWith(ignored: true);
    _syncHistoryFinding(threatId, ignored: true);
    notifyListeners();
  }

  void _syncHistoryFinding(String threatId, {bool? quarantined, bool? ignored}) {
    for (var i = 0; i < _history.length; i++) {
      final rec = _history[i];
      final fIdx = rec.findings.indexWhere((f) => f.id == threatId);
      if (fIdx != -1) {
        final updated = List<DetectedThreat>.of(rec.findings);
        updated[fIdx] = updated[fIdx].copyWith(
          quarantined: quarantined,
          ignored: ignored,
        );
        _history[i] = ScanRecord(
          id: rec.id,
          type: rec.type,
          targetLabel: rec.targetLabel,
          startedAt: rec.startedAt,
          duration: rec.duration,
          filesScanned: rec.filesScanned,
          findings: updated,
          wasCancelled: rec.wasCancelled,
        );
        break;
      }
    }
  }

  void restoreQuarantineItem(String itemId) {
    final idx = _quarantine.indexWhere((item) => item.id == itemId);
    if (idx == -1) return;
    final removed = _quarantine.removeAt(idx);
    _realtimeEvents.insert(
      0,
      RealtimeEvent(
        id: 'rt-${DateTime.now().microsecondsSinceEpoch}',
        title: 'تمت استعادة الملف من الحجر الصحي: ${removed.fileName}',
        filePath: removed.originalPath,
        severity: ThreatSeverity.low,
        blocked: false,
        timestamp: DateTime.now(),
      ),
    );
    notifyListeners();
  }

  void deleteQuarantineItem(String itemId) {
    _quarantine.removeWhere((item) => item.id == itemId);
    notifyListeners();
  }

  void deleteAllQuarantineItems() {
    _quarantine.clear();
    notifyListeners();
  }

  Future<int> updateSignatureDatabase() async {
    if (_isUpdatingDb) return 0;
    _isUpdatingDb = true;
    _dbUpdateProgress = 0.08;
    notifyListeners();

    for (var step = 1; step <= 8; step++) {
      await Future<void>.delayed(const Duration(milliseconds: 180));
      _dbUpdateProgress = step / 8;
      notifyListeners();
    }

    final newRuleId = 'sig-upd-${DateTime.now().millisecondsSinceEpoch}';
    final added = 2;
    _signatures.insert(
      0,
      SignatureRule(
        id: newRuleId,
        name: 'Android.Spyware.ClipGrab.${_random.nextInt(90) + 10}',
        category: ThreatCategory.spyware,
        severity: ThreatSeverity.high,
        sha256: _generateMockSha256(),
        pattern: 'clipgrab',
        description: 'قاعدة حديثة لكشف تطبيقات مراقبة الحافظة وسرقة عناوين المحافظ.',
        addedAt: DateTime.now(),
      ),
    );
    _signatures.insert(
      1,
      SignatureRule(
        id: '$newRuleId-b',
        name: 'Android.Ransom.Locker.${_random.nextInt(90) + 10}',
        category: ThreatCategory.ransomware,
        severity: ThreatSeverity.critical,
        sha256: _generateMockSha256(),
        pattern: 'encrypt_vault',
        description: 'توقيع محدّث يرصد برمجيات قفل الشاشة وتشفير ملفات المستخدم.',
        addedAt: DateTime.now(),
      ),
    );

    final parts = _dbVersion.split('.');
    final buildNum = (int.tryParse(parts.last) ?? 4) + 1;
    _dbVersion = '2026.12.22.${buildNum.toString().padLeft(2, '0')}';
    _lastDbUpdate = DateTime.now();
    _isUpdatingDb = false;
    _dbUpdateProgress = 1.0;

    _realtimeEvents.insert(
      0,
      RealtimeEvent(
        id: 'rt-${DateTime.now().microsecondsSinceEpoch}',
        title: 'تم تحديث قاعدة التواقيع إلى $_dbVersion',
        filePath: 'تمت إضافة $added تواقيع جديدة بنجاح',
        blocked: false,
        timestamp: DateTime.now(),
      ),
    );

    notifyListeners();
    return added;
  }

  void addCustomSignature({
    required String name,
    required ThreatCategory category,
    required ThreatSeverity severity,
    required String sha256,
    required String pattern,
    required String description,
  }) {
    _signatures.insert(
      0,
      SignatureRule(
        id: 'sig-custom-${DateTime.now().microsecondsSinceEpoch}',
        name: name.trim(),
        category: category,
        severity: severity,
        sha256: sha256.trim().isEmpty ? _generateMockSha256() : sha256.trim().toLowerCase(),
        pattern: pattern.trim(),
        description: description.trim().isEmpty
            ? 'قاعدة توقيع مخصصة أضافها المستخدم للفحص المحلي التجريبي.'
            : description.trim(),
        isCustom: true,
        addedAt: DateTime.now(),
      ),
    );
    notifyListeners();
  }

  void deleteSignature(String id) {
    _signatures.removeWhere((s) => s.id == id && s.isCustom);
    notifyListeners();
  }

  String generateRandomHash() => _generateMockSha256();

  String _generateMockSha256() {
    const hex = '0123456789abcdef';
    return List.generate(64, (_) => hex[_random.nextInt(hex.length)]).join();
  }

  List<MockFileEntry> _buildMockQueue(ScanType type, String customPath) {
    final baseCleanFiles = <MockFileEntry>[
      const MockFileEntry(
        name: 'com.whatsapp.apk',
        path: '/data/app/com.whatsapp/base.apk',
        sizeKb: 64200,
        sha256: 'e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855',
      ),
      const MockFileEntry(
        name: 'IMG_20261221_1422.jpg',
        path: '/storage/emulated/0/DCIM/Camera/IMG_20261221_1422.jpg',
        sizeKb: 3180,
        sha256: '1f8a2b3c4d5e6f708192a3b4c5d6e7f8091a2b3c4d5e6f708192a3b4c5d6e701',
      ),
      const MockFileEntry(
        name: 'bank_statement_dec.pdf',
        path: '/storage/emulated/0/Documents/bank_statement_dec.pdf',
        sizeKb: 840,
        sha256: '2f8a2b3c4d5e6f708192a3b4c5d6e7f8091a2b3c4d5e6f708192a3b4c5d6e702',
      ),
      const MockFileEntry(
        name: 'notes_backup.json',
        path: '/storage/emulated/0/Documents/notes_backup.json',
        sizeKb: 42,
        sha256: '3f8a2b3c4d5e6f708192a3b4c5d6e7f8091a2b3c4d5e6f708192a3b4c5d6e703',
      ),
      const MockFileEntry(
        name: 'libflutter_engine.so',
        path: '/system/lib64/libflutter_engine.so',
        sizeKb: 11200,
        sha256: '4f8a2b3c4d5e6f708192a3b4c5d6e7f8091a2b3c4d5e6f708192a3b4c5d6e704',
      ),
      const MockFileEntry(
        name: 'podcast_ep42.mp3',
        path: '/storage/emulated/0/Music/podcast_ep42.mp3',
        sizeKb: 18400,
        sha256: '5f8a2b3c4d5e6f708192a3b4c5d6e7f8091a2b3c4d5e6f708192a3b4c5d6e705',
      ),
      const MockFileEntry(
        name: 'telegram_cache_09.bin',
        path: '/storage/emulated/0/Android/data/org.telegram/cache_09.bin',
        sizeKb: 950,
        sha256: '6f8a2b3c4d5e6f708192a3b4c5d6e7f8091a2b3c4d5e6f708192a3b4c5d6e706',
      ),
      const MockFileEntry(
        name: 'settings_manifest.xml',
        path: '/system/etc/settings_manifest.xml',
        sizeKb: 18,
        sha256: '7f8a2b3c4d5e6f708192a3b4c5d6e7f8091a2b3c4d5e6f708192a3b4c5d6e707',
      ),
    ];

    final threatFiles = <MockFileEntry>[
      const MockFileEntry(
        name: 'free_vpn_crack_2026.apk',
        path: '/storage/emulated/0/Download/free_vpn_crack_2026.apk',
        sizeKb: 4820,
        sha256: 'a94a8fe5ccb19ba61c4c0873d391e987982fbbd3f1b2c3d4e5f6a7b8c9d0e1f2',
        builtInThreatId: 'sig-1',
        simulatedDetectionReason: 'محاكاة: يحتوي الملف على شيفرة حقن أوامر خلفية وصلاحيات مفرطة.',
      ),
      const MockFileEntry(
        name: 'flash_player_update.apk',
        path: '/storage/emulated/0/Android/media/WhatsApp/flash_player_update.apk',
        sizeKb: 2310,
        sha256: 'b14a7b8059d9c055954c92674ce60032d9c055954c92674ce60032e7f8a9b0c1',
        builtInThreatId: 'sig-2',
        simulatedDetectionReason: 'محاكاة: ينتحل تطبيقاً معروفاً لجمع بيانات الحافظة والإشعارات.',
      ),
      const MockFileEntry(
        name: 'turbo_cleaner_ads.apk',
        path: '/storage/emulated/0/Download/turbo_cleaner_ads.apk',
        sizeKb: 3640,
        sha256: 'c24a7b8059d9c055954c92674ce60032d9c055954c92674ce60032e7f8a9b0d9',
        builtInThreatId: 'sig-3',
        simulatedDetectionReason: 'محاكاة: يعرض إعلانات منبثقة خارج التطبيق ويستهلك البطارية.',
      ),
    ];

    final customPrefix = customPath.endsWith('/')
        ? customPath.substring(0, customPath.length - 1)
        : customPath;

    final queue = <MockFileEntry>[];

    if (type == ScanType.quick) {
      queue.addAll(baseCleanFiles.take(6));
      queue.add(threatFiles.first);
      queue.addAll(baseCleanFiles.skip(6));
    } else if (type == ScanType.full) {
      queue.addAll(baseCleanFiles);
      queue.add(threatFiles[0]);
      queue.add(threatFiles[1]);
      queue.add(threatFiles[2]);
      queue.add(
        const MockFileEntry(
          name: 'system_font_cache.dat',
          path: '/storage/emulated/0/Android/data/system_font_cache.dat',
          sizeKb: 512,
          sha256: '8f8a2b3c4d5e6f708192a3b4c5d6e7f8091a2b3c4d5e6f708192a3b4c5d6e708',
        ),
      );
      queue.add(
        const MockFileEntry(
          name: 'backup_photos_2025.zip',
          path: '/sdcard/Backups/backup_photos_2025.zip',
          sizeKb: 145200,
          sha256: '9f8a2b3c4d5e6f708192a3b4c5d6e7f8091a2b3c4d5e6f708192a3b4c5d6e709',
        ),
      );
    } else {
      // Custom scan places files under chosen folder and includes custom signature test files if any
      for (final file in baseCleanFiles.take(5)) {
        queue.add(
          MockFileEntry(
            name: file.name,
            path: '$customPrefix/${file.name}',
            sizeKb: file.sizeKb,
            sha256: file.sha256,
          ),
        );
      }
      queue.add(
        MockFileEntry(
          name: threatFiles[1].name,
          path: '$customPrefix/${threatFiles[1].name}',
          sizeKb: threatFiles[1].sizeKb,
          sha256: threatFiles[1].sha256,
          builtInThreatId: threatFiles[1].builtInThreatId,
          simulatedDetectionReason: threatFiles[1].simulatedDetectionReason,
        ),
      );
    }

    // If user added a custom signature with a pattern, include a demo file matching it
    SignatureRule? customSig;
    for (final s in _signatures) {
      if (s.isCustom) {
        customSig = s;
        break;
      }
    }
    if (customSig != null && customSig.pattern.isNotEmpty) {
      queue.insert(
        (queue.length ~/ 2).clamp(0, queue.length),
        MockFileEntry(
          name: 'sample_${customSig.pattern}.apk',
          path: '$customPrefix/sample_${customSig.pattern}.apk',
          sizeKb: 1290,
          sha256: customSig.sha256,
        ),
      );
    }

    queue.shuffle(_random);
    return queue;
  }

  void _seedInitialData() {
    final now = DateTime.now();

    _signatures.addAll([
      SignatureRule(
        id: 'sig-1',
        name: 'Android.Trojan.FakeVPN',
        category: ThreatCategory.trojan,
        severity: ThreatSeverity.critical,
        sha256: 'a94a8fe5ccb19ba61c4c0873d391e987982fbbd3f1b2c3d4e5f6a7b8c9d0e1f2',
        pattern: 'fake_vpn',
        description: 'تروجان يتخفى كتطبيق VPN مجاني ويسرق بيانات الاتصال والرسائل.',
        addedAt: now.subtract(const Duration(days: 12)),
      ),
      SignatureRule(
        id: 'sig-2',
        name: 'Android.Spyware.NotifySteal',
        category: ThreatCategory.spyware,
        severity: ThreatSeverity.high,
        sha256: 'b14a7b8059d9c055954c92674ce60032d9c055954c92674ce60032e7f8a9b0c1',
        pattern: 'flash_player_update',
        description: 'برمجية تجسس تقرأ رموز التحقق من الإشعارات وترسلها لخادم خارجي.',
        addedAt: now.subtract(const Duration(days: 8)),
      ),
      SignatureRule(
        id: 'sig-3',
        name: 'Adware.PopPush.Turbo',
        category: ThreatCategory.adware,
        severity: ThreatSeverity.medium,
        sha256: 'c24a7b8059d9c055954c92674ce60032d9c055954c92674ce60032e7f8a9b0d9',
        pattern: 'turbo_cleaner',
        description: 'تطبيق إعلاني مزعج يفتح نوافذ منبثقة فوق التطبيقات الأخرى.',
        addedAt: now.subtract(const Duration(days: 5)),
      ),
      SignatureRule(
        id: 'sig-4',
        name: 'Android.Ransom.CryptoPin',
        category: ThreatCategory.ransomware,
        severity: ThreatSeverity.critical,
        sha256: 'd34a7b8059d9c055954c92674ce60032d9c055954c92674ce60032e7f8a9b0e4',
        pattern: 'cryptopin',
        description: 'برمجية فدية تقفل الجهاز وتغير رمز الدخول مع طلب فدية.',
        addedAt: now.subtract(const Duration(days: 3)),
      ),
      SignatureRule(
        id: 'sig-5',
        name: 'PUP.SMS.PremiumSub',
        category: ThreatCategory.pup,
        severity: ThreatSeverity.low,
        sha256: 'e44a7b8059d9c055954c92674ce60032d9c055954c92674ce60032e7f8a9b0f7',
        pattern: 'sms_bonus',
        description: 'برنامج غير مرغوب يحاول الاشتراك في خدمات مدفوعة عبر الرسائل.',
        addedAt: now.subtract(const Duration(days: 1)),
      ),
    ]);

    _quarantine.addAll([
      QuarantineItem(
        id: 'q-seed-1',
        fileName: 'gift_card_generator.apk',
        originalPath: '/storage/emulated/0/Download/gift_card_generator.apk',
        threatName: 'Android.Trojan.Dropper',
        category: ThreatCategory.trojan,
        severity: ThreatSeverity.critical,
        sha256: '9b74c9897bac770ffc029102a200c5de7f9e1a2b3c4d5e6f708192a3b4c5d6e7',
        sizeKb: 5480,
        reason: 'محاكاة: يحتوي على حمولة مشفّرة تحاول تثبيت حزم خلفية بدون إذن المستخدم.',
        quarantinedAt: now.subtract(const Duration(hours: 9)),
      ),
      QuarantineItem(
        id: 'q-seed-2',
        fileName: 'ringtone_pack_pro.apk',
        originalPath: '/storage/emulated/0/Bluetooth/ringtone_pack_pro.apk',
        threatName: 'Adware.AirPush.B',
        category: ThreatCategory.adware,
        severity: ThreatSeverity.medium,
        sha256: '4a74c9897bac770ffc029102a200c5de7f9e1a2b3c4d5e6f708192a3b4c5d611',
        sizeKb: 1920,
        reason: 'محاكاة: يعرض إعلانات شاشة كاملة ويضيف اختصارات عشوائية.',
        quarantinedAt: now.subtract(const Duration(days: 2)),
      ),
    ]);

    _history.addAll([
      ScanRecord(
        id: 'hist-1',
        type: ScanType.quick,
        targetLabel: 'التطبيقات والتنزيلات والنظام',
        startedAt: now.subtract(const Duration(hours: 4)),
        duration: const Duration(seconds: 18),
        filesScanned: 1240,
        findings: const [],
      ),
      ScanRecord(
        id: 'hist-2',
        type: ScanType.full,
        targetLabel: 'الذاكرة الداخلية والخارجية بالكامل',
        startedAt: now.subtract(const Duration(days: 1, hours: 3)),
        duration: const Duration(seconds: 46),
        filesScanned: 4820,
        findings: [
          DetectedThreat(
            id: 'hist-th-1',
            fileName: 'gift_card_generator.apk',
            filePath: '/storage/emulated/0/Download/gift_card_generator.apk',
            threatName: 'Android.Trojan.Dropper',
            category: ThreatCategory.trojan,
            severity: ThreatSeverity.critical,
            sha256: '9b74c9897bac770ffc029102a200c5de7f9e1a2b3c4d5e6f708192a3b4c5d6e7',
            sizeKb: 5480,
            detectionMethod: 'تطابق بصمة SHA-256',
            description: 'محاكاة: حمولة مخفية داخل تطبيق مولّد بطاقات وهمي.',
            detectedAt: now.subtract(const Duration(days: 1, hours: 3)),
            quarantined: true,
          ),
        ],
      ),
      ScanRecord(
        id: 'hist-3',
        type: ScanType.custom,
        targetLabel: '/storage/emulated/0/Bluetooth',
        startedAt: now.subtract(const Duration(days: 2, hours: 5)),
        duration: const Duration(seconds: 9),
        filesScanned: 310,
        findings: [
          DetectedThreat(
            id: 'hist-th-2',
            fileName: 'ringtone_pack_pro.apk',
            filePath: '/storage/emulated/0/Bluetooth/ringtone_pack_pro.apk',
            threatName: 'Adware.AirPush.B',
            category: ThreatCategory.adware,
            severity: ThreatSeverity.medium,
            sha256: '4a74c9897bac770ffc029102a200c5de7f9e1a2b3c4d5e6f708192a3b4c5d611',
            sizeKb: 1920,
            detectionMethod: 'تحليل سلوكي (Heuristic)',
            description: 'محاكاة: حزمة إعلانات مزعجة واردة عبر البلوتوث.',
            detectedAt: now.subtract(const Duration(days: 2, hours: 5)),
            quarantined: true,
          ),
        ],
      ),
    ]);

    _realtimeEvents.addAll([
      RealtimeEvent(
        id: 'rt-seed-1',
        title: 'تم فحص ملف التنزيل الجديد — آمن',
        filePath: '/storage/emulated/0/Download/course_slides.pdf',
        blocked: false,
        timestamp: now.subtract(const Duration(minutes: 24)),
      ),
      RealtimeEvent(
        id: 'rt-seed-2',
        title: 'تم حظر ملف ضار وعزله في الحجر الصحي',
        filePath: '/storage/emulated/0/Download/gift_card_generator.apk',
        severity: ThreatSeverity.critical,
        blocked: true,
        timestamp: now.subtract(const Duration(hours: 9)),
      ),
      RealtimeEvent(
        id: 'rt-seed-3',
        title: 'تم تحديث قاعدة التواقيع تلقائياً',
        filePath: 'الإصدار $_dbVersion',
        blocked: false,
        timestamp: now.subtract(const Duration(hours: 6)),
      ),
    ]);
  }

  @override
  void dispose() {
    _scanTimer?.cancel();
    super.dispose();
  }
}

String formatRelativeTimeAr(DateTime time) {
  final diff = DateTime.now().difference(time);
  if (diff.inSeconds < 45) return 'الآن';
  if (diff.inMinutes < 60) return 'منذ ${diff.inMinutes} د';
  if (diff.inHours < 24) return 'منذ ${diff.inHours} س';
  if (diff.inDays == 1) return 'أمس';
  return 'منذ ${diff.inDays} أيام';
}

String formatSize(int sizeKb) {
  if (sizeKb < 1024) return '$sizeKb KB';
  return '${(sizeKb / 1024).toStringAsFixed(1)} MB';
}
