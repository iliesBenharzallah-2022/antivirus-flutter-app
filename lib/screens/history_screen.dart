import 'package:material_ui/material_ui.dart';

import '../models/security_models.dart';
import '../state/antivirus_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/severity_badge.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key, required this.controller});

  final AntivirusController controller;

  void _showReportSheet(BuildContext context, ScanRecord record) {
    final theme = Theme.of(context);
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => Directionality(
        textDirection: TextDirection.rtl,
        child: DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.68,
          maxChildSize: 0.92,
          minChildSize: 0.4,
          builder: (context, scrollCtrl) => ListView(
            controller: scrollCtrl,
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'تقرير ${record.type.labelAr}',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  StatusPill(
                    label: record.wasCancelled
                        ? 'ملغى'
                        : record.isClean
                            ? 'نظيف'
                            : '${record.threatsCount} تهديد',
                    color: record.wasCancelled
                        ? ShieldColors.warning
                        : record.isClean
                            ? ShieldColors.safe
                            : ShieldColors.danger,
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    children: [
                      _ReportMetricRow(
                        label: 'نطاق الفحص',
                        value: record.targetLabel,
                      ),
                      const Divider(height: 18),
                      _ReportMetricRow(
                        label: 'وقت البدء',
                        value: formatRelativeTimeAr(record.startedAt),
                      ),
                      const Divider(height: 18),
                      _ReportMetricRow(
                        label: 'المدة المستغرقة',
                        value: '${record.duration.inSeconds} ثانية',
                      ),
                      const Divider(height: 18),
                      _ReportMetricRow(
                        label: 'إجمالي الملفات المفحوصة',
                        value: '${record.filesScanned} ملف',
                      ),
                      const Divider(height: 18),
                      _ReportMetricRow(
                        label: 'التهديدات المرصودة',
                        value: '${record.threatsCount}',
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'تفاصيل النتائج',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 10),
              if (record.findings.isEmpty)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.check_circle_rounded,
                          color: ShieldColors.safe,
                          size: 30,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            record.wasCancelled
                                ? 'تم إلغاء الفحص قبل اكتشاف أي تهديدات.'
                                : 'لم يتم العثور على أي برمجيات ضارة أو أنماط مشبوهة في هذا الفحص.',
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              else
                for (final f in record.findings) ...[
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  f.threatName,
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              SeverityBadge(severity: f.severity),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            f.filePath,
                            textDirection: TextDirection.ltr,
                            textAlign: TextAlign.right,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            f.description,
                            style: theme.textTheme.bodySmall,
                          ),
                          const SizedBox(height: 8),
                          StatusPill(
                            label: f.quarantined
                                ? 'تم العزل'
                                : f.ignored
                                    ? 'تم التجاهل'
                                    : 'بحاجة لمراجعة',
                            color: f.quarantined
                                ? ShieldColors.safe
                                : f.ignored
                                    ? ShieldColors.warning
                                    : ShieldColors.danger,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
              const SizedBox(height: 12),
              FilledButton.tonalIcon(
                onPressed: () {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('تم تجهيز ملخص التقرير التجريبي بنجاح (وضع المحاكاة).'),
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                },
                icon: const Icon(Icons.download_rounded),
                label: const Text('تصدير التقرير (محاكاة)'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final records = controller.history;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        // KPI Strip
        Row(
          children: [
            Expanded(
              child: _KpiTile(
                label: 'عدد الفحوصات',
                value: '${records.length}',
                color: ShieldColors.primaryDark,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _KpiTile(
                label: 'ملفات مفحوصة',
                value: '${controller.totalFilesScannedAllTime}',
                color: ShieldColors.info,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _KpiTile(
                label: 'تهديدات مرصودة',
                value: '${controller.totalThreatsDetectedAllTime}',
                color: ShieldColors.danger,
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),

        Text(
          'سجل الفحوصات السابقة',
          style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 10),

        for (final record in records) ...[
          Card(
            child: InkWell(
              borderRadius: BorderRadius.circular(18),
              onTap: () => _showReportSheet(context, record),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: (record.wasCancelled
                                ? ShieldColors.warning
                                : record.isClean
                                    ? ShieldColors.safe
                                    : ShieldColors.danger)
                            .withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        record.wasCancelled
                            ? Icons.cancel_outlined
                            : record.isClean
                                ? Icons.verified_rounded
                                : Icons.gpp_bad_rounded,
                        color: record.wasCancelled
                            ? ShieldColors.warning
                            : record.isClean
                                ? ShieldColors.safe
                                : ShieldColors.danger,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  record.type.labelAr,
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              Text(
                                formatRelativeTimeAr(record.startedAt),
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 3),
                          Text(
                            record.targetLabel,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Wrap(
                            spacing: 8,
                            runSpacing: 4,
                            children: [
                              StatusPill(
                                label: record.wasCancelled
                                    ? 'أُلغي'
                                    : record.isClean
                                        ? 'نظيف'
                                        : '${record.threatsCount} تهديد',
                                color: record.wasCancelled
                                    ? ShieldColors.warning
                                    : record.isClean
                                        ? ShieldColors.safe
                                        : ShieldColors.danger,
                              ),
                              Text(
                                '${record.filesScanned} ملف • ${record.duration.inSeconds} ث',
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 6),
                    Icon(
                      Icons.chevron_left_rounded,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
        ],
      ],
    );
  }
}

class _KpiTile extends StatelessWidget {
  const _KpiTile({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
        child: Column(
          children: [
            Text(
              value,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
                color: color,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ReportMetricRow extends StatelessWidget {
  const _ReportMetricRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Text(
          label,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.left,
            style: theme.textTheme.bodySmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}
