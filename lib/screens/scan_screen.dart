import 'package:material_ui/material_ui.dart';

import '../models/security_models.dart';
import '../state/antivirus_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/radar_scanner.dart';
import '../widgets/severity_badge.dart';

class ScanScreen extends StatelessWidget {
  const ScanScreen({
    super.key,
    required this.controller,
    required this.onOpenQuarantine,
    required this.onOpenHistory,
  });

  final AntivirusController controller;
  final VoidCallback onOpenQuarantine;
  final VoidCallback onOpenHistory;

  Future<void> _showCustomTargetDialog(BuildContext context) async {
    final textCtrl = TextEditingController(text: controller.customTarget);
    final selected = await showDialog<String>(
      context: context,
      builder: (context) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: const Text('تحديد ملف أو مجلد للفحص'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('أدخل مساراً تجريبياً أو اختر من المسارات الشائعة:'),
              const SizedBox(height: 12),
              TextField(
                controller: textCtrl,
                textDirection: TextDirection.ltr,
                decoration: const InputDecoration(
                  labelText: 'المسار',
                  prefixIcon: Icon(Icons.folder_outlined),
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: AntivirusController.customTargetPresets
                    .map(
                      (preset) => ActionChip(
                        label: Text(
                          preset.split('/').last,
                          style: const TextStyle(fontSize: 12),
                        ),
                        onPressed: () {
                          textCtrl.text = preset;
                        },
                      ),
                    )
                    .toList(),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('إلغاء'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, textCtrl.text.trim()),
              child: const Text('اعتماد المسار'),
            ),
          ],
        ),
      ),
    );
    textCtrl.dispose();
    if (selected != null && selected.isNotEmpty) {
      controller.setCustomTarget(selected);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isActive = controller.scanStatus == ScanStatus.running ||
        controller.scanStatus == ScanStatus.paused;
    final unresolved = controller.activeUnresolvedThreats;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        // Scan type selector
        SegmentedButton<ScanType>(
          segments: const [
            ButtonSegment(
              value: ScanType.quick,
              label: Text('سريع'),
              icon: Icon(Icons.flash_on_rounded),
            ),
            ButtonSegment(
              value: ScanType.full,
              label: Text('كامل'),
              icon: Icon(Icons.security_rounded),
            ),
            ButtonSegment(
              value: ScanType.custom,
              label: Text('مخصص'),
              icon: Icon(Icons.folder_open_rounded),
            ),
          ],
          selected: {controller.selectedScanType},
          onSelectionChanged: isActive
              ? null
              : (values) => controller.selectScanType(values.first),
        ),
        const SizedBox(height: 12),

        if (controller.selectedScanType == ScanType.custom)
          Card(
            child: ListTile(
              leading: const Icon(Icons.folder_special_rounded),
              title: const Text(
                'المسار المحدد للفحص',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
              ),
              subtitle: Text(
                controller.customTarget,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textDirection: TextDirection.ltr,
                textAlign: TextAlign.right,
              ),
              trailing: TextButton(
                onPressed: isActive ? null : () => _showCustomTargetDialog(context),
                child: const Text('تغيير'),
              ),
            ),
          ),

        const SizedBox(height: 14),

        // Radar Card
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                RadarScanner(
                  progress: controller.scanProgress,
                  status: controller.scanStatus,
                  threatsFound: controller.currentFindings.length,
                ),
                const SizedBox(height: 14),
                Text(
                  controller.selectedScanType.descriptionAr,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                if (controller.currentScanningFile.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      controller.currentScanningFile,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textDirection: TextDirection.ltr,
                      style: theme.textTheme.labelSmall?.copyWith(
                        fontFamily: 'monospace',
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: _MiniMetric(
                        label: 'ملفات مفحوصة',
                        value: '${controller.scannedFilesCount}',
                      ),
                    ),
                    Expanded(
                      child: _MiniMetric(
                        label: 'تهديدات مكتشفة',
                        value: '${controller.currentFindings.length}',
                        highlight: controller.currentFindings.isNotEmpty
                            ? ShieldColors.danger
                            : null,
                      ),
                    ),
                    Expanded(
                      child: _MiniMetric(
                        label: 'التواقيع النشطة',
                        value: '${controller.signatures.length}',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                if (!isActive)
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: () => controller.startScan(),
                      icon: const Icon(Icons.play_arrow_rounded),
                      label: Text(
                        controller.scanStatus == ScanStatus.completed
                            ? 'إعادة تشغيل ${controller.selectedScanType.labelAr}'
                            : 'بدء ${controller.selectedScanType.labelAr}',
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                    ),
                  )
                else
                  Row(
                    children: [
                      Expanded(
                        child: FilledButton.tonalIcon(
                          onPressed: controller.pauseOrResumeScan,
                          icon: Icon(
                            controller.scanStatus == ScanStatus.paused
                                ? Icons.play_arrow_rounded
                                : Icons.pause_rounded,
                          ),
                          label: Text(
                            controller.scanStatus == ScanStatus.paused
                                ? 'استئناف'
                                : 'إيقاف مؤقت',
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: controller.cancelScan,
                          icon: const Icon(
                            Icons.stop_rounded,
                            color: ShieldColors.danger,
                          ),
                          label: const Text(
                            'إلغاء الفحص',
                            style: TextStyle(color: ShieldColors.danger),
                          ),
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ),

        if (controller.scanStatus == ScanStatus.completed) ...[
          const SizedBox(height: 14),
          Card(
            color: (controller.currentFindings.isEmpty
                    ? ShieldColors.safe
                    : ShieldColors.danger)
                .withValues(alpha: 0.12),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  Icon(
                    controller.currentFindings.isEmpty
                        ? Icons.verified_rounded
                        : Icons.report_problem_rounded,
                    color: controller.currentFindings.isEmpty
                        ? ShieldColors.safe
                        : ShieldColors.danger,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      controller.currentFindings.isEmpty
                          ? 'اكتمل الفحص بنجاح — لم يتم العثور على أي تهديدات.'
                          : 'تم رصد ${controller.currentFindings.length} تهديد خلال الفحص التجريبي.',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                  TextButton(
                    onPressed: onOpenHistory,
                    child: const Text('التقرير'),
                  ),
                ],
              ),
            ),
          ),
        ],

        if (controller.currentFindings.isNotEmpty) ...[
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: Text(
                  'التهديدات المكتشفة (${controller.currentFindings.length})',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              if (unresolved > 0)
                FilledButton.icon(
                  onPressed: () {
                    controller.quarantineAllCurrentFindings();
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('تم نقل جميع التهديدات النشطة إلى الحجر الصحي.'),
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                  },
                  style: FilledButton.styleFrom(
                    backgroundColor: ShieldColors.danger,
                    foregroundColor: Colors.white,
                  ),
                  icon: const Icon(Icons.lock_rounded, size: 16),
                  label: const Text('عزل الكل'),
                ),
            ],
          ),
          const SizedBox(height: 10),
          for (final threat in controller.currentFindings) ...[
            _ThreatFindingCard(
              threat: threat,
              onQuarantine: () {
                controller.quarantineFinding(threat.id);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('تم عزل ${threat.fileName} في الحجر الصحي'),
                    action: SnackBarAction(
                      label: 'عرض',
                      onPressed: onOpenQuarantine,
                    ),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              },
              onIgnore: () => controller.ignoreFinding(threat.id),
            ),
            const SizedBox(height: 10),
          ],
        ],
      ],
    );
  }
}

class _MiniMetric extends StatelessWidget {
  const _MiniMetric({
    required this.label,
    required this.value,
    this.highlight,
  });

  final String label;
  final String value;
  final Color? highlight;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Text(
          value,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w800,
            color: highlight,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: theme.textTheme.labelSmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _ThreatFindingCard extends StatelessWidget {
  const _ThreatFindingCard({
    required this.threat,
    required this.onQuarantine,
    required this.onIgnore,
  });

  final DetectedThreat threat;
  final VoidCallback onQuarantine;
  final VoidCallback onIgnore;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    threat.threatName,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                SeverityBadge(severity: threat.severity),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              threat.filePath,
              textDirection: TextDirection.ltr,
              textAlign: TextAlign.right,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'طريقة الكشف: ${threat.detectionMethod} • ${formatSize(threat.sizeKb)}',
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              threat.description,
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: 12),
            if (threat.quarantined)
              const StatusPill(
                label: 'معزول في الحجر الصحي',
                color: ShieldColors.safe,
                icon: Icons.lock_rounded,
              )
            else if (threat.ignored)
              const StatusPill(
                label: 'تم تجاهله',
                color: ShieldColors.warning,
                icon: Icons.visibility_off_rounded,
              )
            else
              Row(
                children: [
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: onQuarantine,
                      style: FilledButton.styleFrom(
                        backgroundColor: ShieldColors.danger,
                        foregroundColor: Colors.white,
                      ),
                      icon: const Icon(Icons.lock_rounded, size: 16),
                      label: const Text('نقل للحجر الصحي'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  OutlinedButton(
                    onPressed: onIgnore,
                    child: const Text('تجاهل'),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
