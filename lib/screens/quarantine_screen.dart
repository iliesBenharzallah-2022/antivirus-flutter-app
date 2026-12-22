import 'package:material_ui/material_ui.dart';

import '../models/security_models.dart';
import '../state/antivirus_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/severity_badge.dart';

class QuarantineScreen extends StatefulWidget {
  const QuarantineScreen({super.key, required this.controller});

  final AntivirusController controller;

  @override
  State<QuarantineScreen> createState() => _QuarantineScreenState();
}

class _QuarantineScreenState extends State<QuarantineScreen> {
  String _query = '';
  ThreatSeverity? _severityFilter;

  Future<void> _confirmDeleteAll() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: const Text('حذف جميع العناصر المعزولة؟'),
          content: const Text(
            'سيتم حذف جميع الملفات الموجودة في الحجر الصحي نهائياً من المحاكاة ولن تتمكن من استعادتها.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('إلغاء'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: ShieldColors.danger),
              onPressed: () => Navigator.pop(context, true),
              child: const Text('حذف الكل'),
            ),
          ],
        ),
      ),
    );
    if (confirmed == true) {
      widget.controller.deleteAllQuarantineItems();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('تم إفراغ الحجر الصحي بالكامل.'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  void _showItemDetails(QuarantineItem item) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => Directionality(
        textDirection: TextDirection.rtl,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      item.threatName,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  SeverityBadge(severity: item.severity),
                ],
              ),
              const SizedBox(height: 12),
              _DetailRow(label: 'اسم الملف', value: item.fileName),
              _DetailRow(label: 'المسار الأصلي', value: item.originalPath, ltr: true),
              _DetailRow(label: 'التصنيف', value: item.category.labelAr),
              _DetailRow(label: 'الحجم', value: formatSize(item.sizeKb)),
              _DetailRow(
                label: 'وقت العزل',
                value: formatRelativeTimeAr(item.quarantinedAt),
              ),
              _DetailRow(label: 'بصمة SHA-256', value: item.sha256, ltr: true),
              const SizedBox(height: 10),
              Text(
                'سبب العزل',
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 4),
              Text(item.reason),
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        Navigator.pop(context);
                        widget.controller.restoreQuarantineItem(item.id);
                        ScaffoldMessenger.of(this.context).showSnackBar(
                          SnackBar(
                            content: Text('تمت استعادة ${item.fileName}'),
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                      },
                      icon: const Icon(Icons.restore_rounded),
                      label: const Text('استعادة'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: ShieldColors.danger,
                        foregroundColor: Colors.white,
                      ),
                      onPressed: () {
                        Navigator.pop(context);
                        widget.controller.deleteQuarantineItem(item.id);
                        ScaffoldMessenger.of(this.context).showSnackBar(
                          SnackBar(
                            content: Text('تم حذف ${item.fileName} نهائياً'),
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                      },
                      icon: const Icon(Icons.delete_forever_rounded),
                      label: const Text('حذف نهائي'),
                    ),
                  ),
                ],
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
    final items = widget.controller.quarantine.where((item) {
      final matchesSeverity =
          _severityFilter == null || item.severity == _severityFilter;
      final q = _query.trim().toLowerCase();
      final matchesQuery = q.isEmpty ||
          item.fileName.toLowerCase().contains(q) ||
          item.threatName.toLowerCase().contains(q) ||
          item.originalPath.toLowerCase().contains(q);
      return matchesSeverity && matchesQuery;
    }).toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: ShieldColors.warning.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.lock_rounded,
                    color: ShieldColors.warning,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${widget.controller.quarantine.length} ملفات معزولة بأمان',
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        'الملفات هنا غير قابلة للتشغيل حتى تقرر استعادتها أو حذفها',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                if (widget.controller.quarantine.isNotEmpty)
                  TextButton(
                    onPressed: _confirmDeleteAll,
                    child: const Text(
                      'حذف الكل',
                      style: TextStyle(color: ShieldColors.danger),
                    ),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),

        TextField(
          onChanged: (v) => setState(() => _query = v),
          decoration: const InputDecoration(
            hintText: 'ابحث باسم الملف أو التهديد...',
            prefixIcon: Icon(Icons.search_rounded),
          ),
        ),
        const SizedBox(height: 10),

        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              FilterChip(
                label: const Text('الكل'),
                selected: _severityFilter == null,
                onSelected: (_) => setState(() => _severityFilter = null),
              ),
              const SizedBox(width: 8),
              for (final sev in ThreatSeverity.values.reversed) ...[
                FilterChip(
                  label: Text(sev.labelAr),
                  selected: _severityFilter == sev,
                  onSelected: (_) => setState(
                    () => _severityFilter = _severityFilter == sev ? null : sev,
                  ),
                ),
                const SizedBox(width: 8),
              ],
            ],
          ),
        ),
        const SizedBox(height: 14),

        if (items.isEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 42, horizontal: 20),
              child: Column(
                children: [
                  const Icon(
                    Icons.verified_user_outlined,
                    size: 52,
                    color: ShieldColors.safe,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    widget.controller.quarantine.isEmpty
                        ? 'الحجر الصحي فارغ حالياً'
                        : 'لا توجد نتائج مطابقة للبحث',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    widget.controller.quarantine.isEmpty
                        ? 'عند اكتشاف أي ملف مشبوه وعزله سيظهر هنا لإدارته بأمان.'
                        : 'جرّب تغيير كلمات البحث أو إزالة الفلتر.',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          )
        else
          for (final item in items) ...[
            Card(
              child: InkWell(
                borderRadius: BorderRadius.circular(18),
                onTap: () => _showItemDetails(item),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              item.fileName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              textDirection: TextDirection.ltr,
                              textAlign: TextAlign.right,
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          SeverityBadge(severity: item.severity),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${item.threatName} • ${item.category.labelAr}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: ShieldColors.danger,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${formatSize(item.sizeKb)} • عُزل ${formatRelativeTimeAr(item.quarantinedAt)}',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () {
                                widget.controller.restoreQuarantineItem(item.id);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text('تمت استعادة ${item.fileName}'),
                                    behavior: SnackBarBehavior.floating,
                                  ),
                                );
                              },
                              icon: const Icon(Icons.restore_rounded, size: 17),
                              label: const Text('استعادة'),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: FilledButton.tonalIcon(
                              onPressed: () {
                                widget.controller.deleteQuarantineItem(item.id);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text('تم حذف ${item.fileName} نهائياً'),
                                    behavior: SnackBarBehavior.floating,
                                  ),
                                );
                              },
                              icon: const Icon(
                                Icons.delete_outline_rounded,
                                size: 17,
                                color: ShieldColors.danger,
                              ),
                              label: const Text(
                                'حذف نهائي',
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
            ),
            const SizedBox(height: 10),
          ],
      ],
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.label,
    required this.value,
    this.ltr = false,
  });

  final String label;
  final String value;
  final bool ltr;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 96,
            child: Text(
              label,
              style: theme.textTheme.labelMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              textDirection: ltr ? TextDirection.ltr : TextDirection.rtl,
              textAlign: ltr ? TextAlign.right : TextAlign.start,
              style: theme.textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w600,
                fontFamily: ltr ? 'monospace' : null,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
