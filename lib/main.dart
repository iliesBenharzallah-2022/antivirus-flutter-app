import 'package:material_ui/material_ui.dart';

import 'models/security_models.dart';
import 'screens/history_screen.dart';
import 'screens/home_screen.dart';
import 'screens/quarantine_screen.dart';
import 'screens/scan_screen.dart';
import 'screens/signatures_screen.dart';
import 'state/antivirus_controller.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const DiraaShieldApp());
}

class DiraaShieldApp extends StatefulWidget {
  const DiraaShieldApp({super.key, this.controller});

  final AntivirusController? controller;

  @override
  State<DiraaShieldApp> createState() => _DiraaShieldAppState();
}

class _DiraaShieldAppState extends State<DiraaShieldApp> {
  late final AntivirusController _controller;
  late final bool _ownsController;

  @override
  void initState() {
    super.initState();
    _ownsController = widget.controller == null;
    _controller = widget.controller ?? AntivirusController();
  }

  @override
  void dispose() {
    if (_ownsController) {
      _controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _controller,
      builder: (context, _) {
        return MaterialApp(
          title: 'دِرع | مضاد فيروسات تجريبي',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: _controller.themeMode,
          builder: (context, child) {
            return Directionality(
              textDirection: TextDirection.rtl,
              child: child ?? const SizedBox.shrink(),
            );
          },
          home: AppShell(controller: _controller),
        );
      },
    );
  }
}

class AppShell extends StatefulWidget {
  const AppShell({super.key, required this.controller});

  final AntivirusController controller;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _currentIndex = 0;

  static const _titles = [
    'دِرع — الحماية الذكية',
    'مركز الفحص',
    'الحجر الصحي',
    'السجل والتقارير',
    'قاعدة التواقيع',
  ];

  void _startScanAndOpen(ScanType type) {
    setState(() => _currentIndex = 1);
    widget.controller.startScan(type: type);
  }

  @override
  Widget build(BuildContext context) {
    final ctrl = widget.controller;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final pages = [
      HomeScreen(
        controller: ctrl,
        onStartScanAndNavigate: _startScanAndOpen,
        onOpenTab: (idx) => setState(() => _currentIndex = idx),
      ),
      ScanScreen(
        controller: ctrl,
        onOpenQuarantine: () => setState(() => _currentIndex = 2),
        onOpenHistory: () => setState(() => _currentIndex = 3),
      ),
      QuarantineScreen(controller: ctrl),
      HistoryScreen(controller: ctrl),
      SignaturesScreen(controller: ctrl),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                Icons.shield_rounded,
                size: 20,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
            const SizedBox(width: 10),
            Flexible(
              child: Text(
                _titles[_currentIndex],
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: isDark ? 'الوضع الفاتح' : 'الوضع الداكن',
            onPressed: ctrl.toggleTheme,
            icon: Icon(
              isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
            ),
          ),
        ],
      ),
      body: IndexedStack(
        index: _currentIndex,
        children: pages,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (idx) => setState(() => _currentIndex = idx),
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'الرئيسية',
          ),
          NavigationDestination(
            icon: Badge(
              isLabelVisible: ctrl.activeUnresolvedThreats > 0,
              label: Text('${ctrl.activeUnresolvedThreats}'),
              child: const Icon(Icons.radar_outlined),
            ),
            selectedIcon: Badge(
              isLabelVisible: ctrl.activeUnresolvedThreats > 0,
              label: Text('${ctrl.activeUnresolvedThreats}'),
              child: const Icon(Icons.radar_rounded),
            ),
            label: 'الفحص',
          ),
          NavigationDestination(
            icon: Badge(
              isLabelVisible: ctrl.quarantine.isNotEmpty,
              label: Text('${ctrl.quarantine.length}'),
              child: const Icon(Icons.lock_outline_rounded),
            ),
            selectedIcon: Badge(
              isLabelVisible: ctrl.quarantine.isNotEmpty,
              label: Text('${ctrl.quarantine.length}'),
              child: const Icon(Icons.lock_rounded),
            ),
            label: 'الحجر',
          ),
          const NavigationDestination(
            icon: Icon(Icons.history_outlined),
            selectedIcon: Icon(Icons.history_rounded),
            label: 'السجل',
          ),
          const NavigationDestination(
            icon: Icon(Icons.fingerprint_outlined),
            selectedIcon: Icon(Icons.fingerprint_rounded),
            label: 'التواقيع',
          ),
        ],
      ),
    );
  }
}
