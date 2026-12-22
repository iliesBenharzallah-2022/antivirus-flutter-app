import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:diraa_shield/main.dart';
import 'package:diraa_shield/models/security_models.dart';
import 'package:diraa_shield/state/antivirus_controller.dart';

void main() {
  group('AntivirusController', () {
    test('initializes with seeded protection data', () {
      final controller = AntivirusController();
      addTearDown(controller.dispose);

      expect(controller.realtimeEnabled, isTrue);
      expect(controller.quarantine.length, greaterThanOrEqualTo(2));
      expect(controller.signatures.length, greaterThanOrEqualTo(5));
      expect(controller.history.length, greaterThanOrEqualTo(3));
    });

    test('simulating realtime threat isolates item when enabled', () {
      final controller = AntivirusController();
      addTearDown(controller.dispose);

      final initialQuarantine = controller.quarantine.length;
      final initialBlocked = controller.totalBlockedCount;

      controller.simulateRealtimeThreat();

      expect(controller.quarantine.length, initialQuarantine + 1);
      expect(controller.totalBlockedCount, initialBlocked + 1);
    });

    test('adds and deletes custom signature rules', () {
      final controller = AntivirusController();
      addTearDown(controller.dispose);

      final initialCount = controller.signatures.length;
      controller.addCustomSignature(
        name: 'Custom.Demo.Threat',
        category: ThreatCategory.custom,
        severity: ThreatSeverity.high,
        sha256: '',
        pattern: 'demo_bad',
        description: 'قاعدة اختبار',
      );

      expect(controller.signatures.length, initialCount + 1);
      final added = controller.signatures.first;
      expect(added.isCustom, isTrue);
      expect(added.pattern, 'demo_bad');

      controller.deleteSignature(added.id);
      expect(controller.signatures.length, initialCount);
    });

    test('restore and delete quarantine items update vault', () {
      final controller = AntivirusController();
      addTearDown(controller.dispose);

      final firstId = controller.quarantine.first.id;
      controller.restoreQuarantineItem(firstId);
      expect(controller.quarantine.any((q) => q.id == firstId), isFalse);

      final secondId = controller.quarantine.first.id;
      controller.deleteQuarantineItem(secondId);
      expect(controller.quarantine.any((q) => q.id == secondId), isFalse);
    });

    test('quick scan completes and logs a scan record', () async {
      final controller = AntivirusController();
      addTearDown(controller.dispose);

      final initialHistory = controller.history.length;
      controller.startScan(type: ScanType.quick);
      expect(controller.scanStatus, ScanStatus.running);

      await Future<void>.delayed(const Duration(milliseconds: 2400));

      expect(controller.scanStatus, ScanStatus.completed);
      expect(controller.scanProgress, 1.0);
      expect(controller.history.length, initialHistory + 1);
      expect(controller.currentFindings, isNotEmpty);
    });
  });

  testWidgets('renders Arabic RTL navigation shell and switches tabs',
      (WidgetTester tester) async {
    final controller = AntivirusController();
    addTearDown(controller.dispose);

    await tester.pumpWidget(DiraaShieldApp(controller: controller));
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('دِرع — الحماية الذكية'), findsOneWidget);
    expect(find.text('جهازك محمي بالكامل'), findsOneWidget);

    await tester.tap(find.text('الفحص'));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('مركز الفحص'), findsOneWidget);

    await tester.tap(find.text('الحجر'));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('الحجر الصحي'), findsOneWidget);

    await tester.tap(find.text('السجل'));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('السجل والتقارير'), findsOneWidget);

    await tester.tap(find.text('التواقيع'));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('قاعدة التواقيع'), findsOneWidget);

    // Theme toggle works without error
    await tester.tap(find.byIcon(Icons.light_mode_rounded));
    await tester.pump(const Duration(milliseconds: 100));
    expect(controller.themeMode, ThemeMode.light);
  });
}
