import 'package:material_ui/material_ui.dart';

import '../models/security_models.dart';
import '../state/antivirus_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/severity_badge.dart';
import '../widgets/shield_hero.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.controller,
    required this.onStartScanAndNavigate,
    required this.onOpenTab,
  });

  final AntivirusController controller;
  final void Function(ScanType type) onStartScanAndNavigate;
  final void Function(int tabIndex) onOpenTab;

  ShieldVisualState get _visualState {
    if (controller.scanStatus == ScanStatus.running) {
      return ShieldVisualState.scanning;
    }
    if (controller.activeUnresolvedThreats > 0) {
      return ShieldVisualState.threat;
    }
    if (!controller.realtimeEnabled) {
      return ShieldVisualState.warning;
    }
    return ShieldVisualState.protected;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final recentEvents = controller.realtimeEvents.take(5).toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        ShieldHero(
          state: _visualState,
          badgeText: 'وضع المحاكاة التفاعلية',
          headline: controller.protectionHeadline,
          subtitle: controller.protectionSubtitle,
          primaryActionLabel: controller.scanStatus == ScanStatus.running
              ? 'عرض تقدم الفحص'
              : controller.activeUnresolvedThreats > 0
                  ? 'مراجعة التهديدات الآن'
                  : 'ابدأ الفحص السريع',
          onPrimaryAction: () {
            if (controller.scanStatus == ScanStatus.running ||
                controller.activeUnresolvedThreats > 0) {
              onOpenTab(1);
            } else {
              onStartScanAndNavigate(ScanType.quick);
            }
          },
        ),
        const SizedBox(height: 16),

        // Quick Stats Grid
        Row(
          children: [
            Expanded(
              child: _StatCard(
                icon: Icons.gpp_good_rounded,
                color: ShieldColors.safe,
                label: 'تم حظره',
                value: '${controller.totalBlockedCount}',
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _StatCard(
                icon: Icons.lock_rounded,
                color: ShieldColors.warning,
                label: 'الحجر الصحي',
                value: '${controller.quarantine.length}',
                onTap: () => onOpenTab(2),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _StatCard(
                icon: Icons.fingerprint_rounded,
                color: ShieldColors.info,
                label: 'التواقيع',
                value: '${controller.signatures.length}',
                onTap: () => onOpenTab(4),
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),

        // Real-time Protection Card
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
                        color: (controller.realtimeEnabled
                                ? ShieldColors.safe
                                : ShieldColors.warning)
                            .withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        controller.realtimeEnabled
                            ? Icons.radar_rounded
                            : Icons.pause_circle_outline_rounded,
                        color: controller.realtimeEnabled
                            ? ShieldColors.safe
                            : ShieldColors.warning,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'المراقبة الفورية للملفات',
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            controller.realtimeEnabled
                                ? 'مفعّلة — تفحص التنزيلات والتطبيقات الجديدة تلقائياً'
                                : 'متوقفة — قد تمر الملفات المشبوهة دون تنبيه',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Switch(
                      value: controller.realtimeEnabled,
                      onChanged: controller.setRealtimeEnabled,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () {
                      controller.simulateRealtimeThreat();
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            controller.realtimeEnabled
                                ? 'تم اعتراض تهديد تجريبي وعزله في الحجر الصحي!'
                                : 'تم رصد تهديد تجريبي — فعّل الحماية الفورية لحظره تلقائياً.',
                          ),
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                    },
                    icon: const Icon(Icons.bolt_rounded, size: 18),
                    label: const Text('محاكاة تنبيه تهديد فوري'),
                    style: OutlinedButton.styleFrom(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 18),

        Text(
          'أنواع الفحص',
          style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 10),

        _ScanModeTile(
          icon: Icons.flash_on_rounded,
          color: ShieldColors.primaryDark,
          title: 'فحص سريع',
          subtitle: 'التطبيقات المثبتة والتنزيلات والنظام (~1,240 ملف تجريبي)',
          onTap: () => onStartScanAndNavigate(ScanType.quick),
        ),
        const SizedBox(height: 10),
        _ScanModeTile(
          icon: Icons.manage_search_rounded,
          color: ShieldColors.info,
          title: 'فحص كامل للجهاز',
          subtitle: 'فحص عميق لجميع المجلدات وحزم APK (~4,820 ملف تجريبي)',
          onTap: () => onStartScanAndNavigate(ScanType.full),
        ),
        const SizedBox(height: 10),
        _ScanModeTile(
          icon: Icons.folder_open_rounded,
          color: ShieldColors.warning,
          title: 'فحص ملف أو مجلد محدد',
          subtitle: 'المسار الحالي: ${controller.customTarget}',
          onTap: () {
            controller.selectScanType(ScanType.custom);
            onOpenTab(1);
          },
        ),
        const SizedBox(height: 20),

        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'آخر نشاطات الحماية الفورية',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            TextButton(
              onPressed: () => onOpenTab(3),
              child: const Text('السجل'),
            ),
          ],
        ),
        const SizedBox(height: 6),

        Card(
          child: Column(
            children: [
              for (var i = 0; i < recentEvents.length; i++) ...[
                _RealtimeEventRow(event: recentEvents[i]),
                if (i != recentEvents.length - 1) const Divider(height: 1),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.color,
    required this.label,
    required this.value,
    this.onTap,
  });

  final IconData icon;
  final Color color;
  final String label;
  final String value;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
          child: Column(
            children: [
              Icon(icon, color: color, size: 22),
              const SizedBox(height: 6),
              Text(
                value,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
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
      ),
    );
  }
}

class _ScanModeTile extends StatelessWidget {
  const _ScanModeTile({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(
                Icons.chevron_left_rounded,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RealtimeEventRow extends StatelessWidget {
  const _RealtimeEventRow({required this.event});

  final RealtimeEvent event;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = event.blocked
        ? ShieldColors.danger
        : event.severity != null
            ? severityColor(event.severity!)
            : ShieldColors.safe;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            margin: const EdgeInsets.only(top: 3),
            width: 10,
            height: 10,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  event.title,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  event.filePath,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textDirection: TextDirection.ltr,
                  textAlign: TextAlign.right,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            formatRelativeTimeAr(event.timestamp),
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
