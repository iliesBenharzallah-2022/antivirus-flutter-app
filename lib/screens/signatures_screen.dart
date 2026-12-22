import 'package:material_ui/material_ui.dart';

import '../models/security_models.dart';
import '../state/antivirus_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/severity_badge.dart';

class SignaturesScreen extends StatefulWidget {
  const SignaturesScreen({super.key, required this.controller});

  final AntivirusController controller;

  @override
  State<SignaturesScreen> createState() => _SignaturesScreenState();
}

class _SignaturesScreenState extends State<SignaturesScreen> {
  String _query = '';
  ThreatCategory? _categoryFilter;

  Future<void> _handleUpdateDb() async {
    final added = await widget.controller.updateSignatureDatabase();
    if (mounted && added > 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'تم تحديث قاعدة البيانات إلى ${widget.controller.dbVersion} (+$added تواقيع جديدة)',
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Future<void> _showAddSignatureSheet() async {
    final nameCtrl = TextEditingController();
    final patternCtrl = TextEditingController();
    final hashCtrl = TextEditingController(
      text: widget.controller.generateRandomHash(),
    );
    final descCtrl = TextEditingController();
    var category = ThreatCategory.custom;
    var severity = ThreatSeverity.high;
    final formKey = GlobalKey<FormState>();

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => Directionality(
          textDirection: TextDirection.rtl,
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              20,
              0,
              20,
              MediaQuery.of(context).viewInsets.bottom + 24,
            ),
            child: SingleChildScrollView(
              child: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'إضافة توقيع مخصص',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'سيُستخدم هذا التوقيع تلقائياً في الفحوصات التجريبية القادمة.',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: nameCtrl,
                      decoration: const InputDecoration(
                        labelText: 'اسم التهديد',
                        hintText: 'مثال: Custom.Trojan.DemoApp',
                      ),
                      validator: (v) =>
                          (v == null || v.trim().isEmpty) ? 'أدخل اسم التهديد' : null,
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: DropdownButtonFormField<ThreatCategory>(
                            initialValue: category,
                            decoration: const InputDecoration(labelText: 'التصنيف'),
                            items: ThreatCategory.values
                                .map(
                                  (c) => DropdownMenuItem(
                                    value: c,
                                    child: Text(c.labelAr),
                                  ),
                                )
                                .toList(),
                            onChanged: (v) {
                              if (v != null) setModalState(() => category = v);
                            },
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: DropdownButtonFormField<ThreatSeverity>(
                            initialValue: severity,
                            decoration: const InputDecoration(labelText: 'الخطورة'),
                            items: ThreatSeverity.values
                                .map(
                                  (s) => DropdownMenuItem(
                                    value: s,
                                    child: Text(s.labelAr),
                                  ),
                                )
                                .toList(),
                            onChanged: (v) {
                              if (v != null) setModalState(() => severity = v);
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: patternCtrl,
                      textDirection: TextDirection.ltr,
                      decoration: const InputDecoration(
                        labelText: 'كلمة/نمط اسم الملف (اختياري)',
                        hintText: 'مثال: suspicious_mod',
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: hashCtrl,
                      textDirection: TextDirection.ltr,
                      decoration: InputDecoration(
                        labelText: 'بصمة SHA-256',
                        suffixIcon: IconButton(
                          tooltip: 'توليد بصمة تجريبية',
                          icon: const Icon(Icons.casino_outlined),
                          onPressed: () => setModalState(
                            () => hashCtrl.text = widget.controller.generateRandomHash(),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: descCtrl,
                      maxLines: 2,
                      decoration: const InputDecoration(
                        labelText: 'وصف مختصر (اختياري)',
                      ),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: () {
                          if (!formKey.currentState!.validate()) return;
                          widget.controller.addCustomSignature(
                            name: nameCtrl.text,
                            category: category,
                            severity: severity,
                            sha256: hashCtrl.text,
                            pattern: patternCtrl.text,
                            description: descCtrl.text,
                          );
                          Navigator.pop(context);
                          ScaffoldMessenger.of(this.context).showSnackBar(
                            const SnackBar(
                              content: Text('تمت إضافة التوقيع المخصص بنجاح.'),
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                        },
                        icon: const Icon(Icons.add_moderator_rounded),
                        label: const Text('حفظ التوقيع'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );

    nameCtrl.dispose();
    patternCtrl.dispose();
    hashCtrl.dispose();
    descCtrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ctrl = widget.controller;
    final filtered = ctrl.signatures.where((sig) {
      final matchesCat = _categoryFilter == null || sig.category == _categoryFilter;
      final q = _query.trim().toLowerCase();
      final matchesQuery = q.isEmpty ||
          sig.name.toLowerCase().contains(q) ||
          sig.pattern.toLowerCase().contains(q) ||
          sig.sha256.toLowerCase().contains(q);
      return matchesCat && matchesQuery;
    }).toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        // Database Status Card
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: ShieldColors.info.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.cloud_done_rounded,
                        color: ShieldColors.info,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'قاعدة التواقيع • ${ctrl.dbVersion}',
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          Text(
                            'آخر تحديث: ${formatRelativeTimeAr(ctrl.lastDbUpdate)} • ${ctrl.signatures.length} توقيع نشط',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                if (ctrl.isUpdatingDb) ...[
                  const SizedBox(height: 12),
                  LinearProgressIndicator(value: ctrl.dbUpdateProgress),
                  const SizedBox(height: 6),
                  Text(
                    'جاري تنزيل التحديثات التجريبية... ${(ctrl.dbUpdateProgress * 100).round()}%',
                    style: theme.textTheme.labelSmall,
                  ),
                ],
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: ctrl.isUpdatingDb ? null : _handleUpdateDb,
                        icon: const Icon(Icons.sync_rounded, size: 18),
                        label: Text(
                          ctrl.isUpdatingDb ? 'جاري التحديث...' : 'تحديث القاعدة',
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _showAddSignatureSheet,
                        icon: const Icon(Icons.add_rounded, size: 18),
                        label: const Text('توقيع مخصص'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),

        TextField(
          onChanged: (v) => setState(() => _query = v),
          decoration: const InputDecoration(
            hintText: 'ابحث باسم التهديد أو النمط أو SHA-256...',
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
                selected: _categoryFilter == null,
                onSelected: (_) => setState(() => _categoryFilter = null),
              ),
              const SizedBox(width: 8),
              for (final cat in ThreatCategory.values) ...[
                FilterChip(
                  label: Text(cat.labelAr),
                  selected: _categoryFilter == cat,
                  onSelected: (_) => setState(
                    () => _categoryFilter = _categoryFilter == cat ? null : cat,
                  ),
                ),
                const SizedBox(width: 8),
              ],
            ],
          ),
        ),
        const SizedBox(height: 14),

        for (final sig in filtered) ...[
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
                          sig.name,
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      SeverityBadge(severity: sig.severity),
                      if (sig.isCustom)
                        IconButton(
                          tooltip: 'حذف التوقيع المخصص',
                          icon: const Icon(
                            Icons.delete_outline_rounded,
                            size: 20,
                            color: ShieldColors.danger,
                          ),
                          onPressed: () => ctrl.deleteSignature(sig.id),
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    children: [
                      StatusPill(
                        label: sig.category.labelAr,
                        color: sig.isCustom ? ShieldColors.primaryDark : ShieldColors.info,
                      ),
                      if (sig.isCustom)
                        const StatusPill(
                          label: 'مضاف يدوياً',
                          color: ShieldColors.safe,
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(sig.description, style: theme.textTheme.bodySmall),
                  if (sig.pattern.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(
                      'النمط: ${sig.pattern}',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: theme.colorScheme.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                  const SizedBox(height: 4),
                  Text(
                    'SHA-256: ${sig.sha256.substring(0, 20)}...${sig.sha256.substring(sig.sha256.length - 8)}',
                    textDirection: TextDirection.ltr,
                    textAlign: TextAlign.right,
                    style: theme.textTheme.labelSmall?.copyWith(
                      fontFamily: 'monospace',
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
        ],
      ],
    );
  }
}
