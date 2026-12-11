import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../data/repositories/readlog_repository.dart';
import '../../../data/services/google_drive_sync_service.dart';
import '../../../l10n/context_localizations.dart';

class ResponsiveShellScaffold extends StatelessWidget {
  const ResponsiveShellScaffold({
    super.key,
    required this.navigationShell,
    required this.repository,
    required this.onOpenAddBook,
  });

  final StatefulNavigationShell navigationShell;
  final ReadlogRepository repository;
  final VoidCallback onOpenAddBook;

  static const double _desktopBreakpoint = 720;

  void _onSelectIndex(int branchIndex) {
    navigationShell.goBranch(
      branchIndex,
      initialLocation: branchIndex == navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final width = MediaQuery.sizeOf(context).width;
    final isDesktop = width >= _desktopBreakpoint;

    if (isDesktop) {
      return Scaffold(
        body: Row(
          children: [
            NavigationRail(
              selectedIndex: navigationShell.currentIndex,
              onDestinationSelected: _onSelectIndex,
              extended: width >= 1100,
              labelType: width >= 1100
                  ? NavigationRailLabelType.none
                  : NavigationRailLabelType.all,
              leading: Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Column(
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.menu_book_rounded,
                          color: Theme.of(context).colorScheme.primary,
                          size: 28,
                        ),
                        if (width >= 1100) ...[
                          const SizedBox(width: 8),
                          Text(
                            'Readlog',
                            style: Theme.of(context).textTheme.titleLarge
                                ?.copyWith(fontWeight: FontWeight.bold),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 14),
                    width >= 1100
                        ? FilledButton.icon(
                            onPressed: onOpenAddBook,
                            icon: const Icon(Icons.add_rounded),
                            label: Text(l10n.addBook),
                          )
                        : FloatingActionButton.small(
                            heroTag: 'rail_add_book',
                            onPressed: onOpenAddBook,
                            tooltip: l10n.addBook,
                            child: const Icon(Icons.add_rounded),
                          ),
                  ],
                ),
              ),
              trailing: Expanded(
                child: Align(
                  alignment: Alignment.bottomCenter,
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: ListenableBuilder(
                      listenable: repository,
                      builder: (context, _) => _SyncBadge(
                        state: repository.syncState,
                        compact: width < 1100,
                        onTap: () => context.push('/settings'),
                      ),
                    ),
                  ),
                ),
              ),
              destinations: [
                NavigationRailDestination(
                  icon: Icon(Icons.shelves),
                  selectedIcon: Icon(Icons.shelves),
                  label: Text(l10n.library),
                ),
                NavigationRailDestination(
                  icon: Icon(Icons.bar_chart_rounded),
                  selectedIcon: Icon(Icons.bar_chart_rounded),
                  label: Text(l10n.statistics),
                ),
                NavigationRailDestination(
                  icon: Icon(Icons.explore_outlined),
                  selectedIcon: Icon(Icons.explore_rounded),
                  label: Text(l10n.explore),
                ),
                NavigationRailDestination(
                  icon: Icon(Icons.person_outline_rounded),
                  selectedIcon: Icon(Icons.person_rounded),
                  label: Text(l10n.profile),
                ),
              ],
            ),
            const VerticalDivider(width: 1),
            Expanded(child: navigationShell),
          ],
        ),
      );
    }

    // Móvil: Barra inferior con Biblioteca, Estadísticas, botón +, Explorar y Perfil
    final currentBranch = navigationShell.currentIndex;
    final visualIndex = currentBranch >= 2 ? currentBranch + 1 : currentBranch;

    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: visualIndex,
        onDestinationSelected: (idx) {
          if (idx == 2) {
            onOpenAddBook();
            return;
          }
          final branchIdx = idx > 2 ? idx - 1 : idx;
          _onSelectIndex(branchIdx);
        },
        destinations: [
          NavigationDestination(icon: Icon(Icons.shelves), label: l10n.library),
          NavigationDestination(
            icon: Icon(Icons.bar_chart_rounded),
            label: l10n.statistics,
          ),
          NavigationDestination(
            icon: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primary,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.add_rounded,
                color: Theme.of(context).colorScheme.onPrimary,
              ),
            ),
            label: l10n.add,
          ),
          NavigationDestination(
            icon: Icon(Icons.explore_outlined),
            selectedIcon: Icon(Icons.explore_rounded),
            label: l10n.explore,
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline_rounded),
            selectedIcon: Icon(Icons.person_rounded),
            label: l10n.profile,
          ),
        ],
      ),
    );
  }
}

class _SyncBadge extends StatelessWidget {
  const _SyncBadge({
    required this.state,
    required this.compact,
    required this.onTap,
  });

  final SyncConnectionState state;
  final bool compact;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final (icon, color) = switch (state) {
      SyncConnectionState.disconnected => (
        Icons.cloud_off_rounded,
        Colors.grey,
      ),
      SyncConnectionState.connecting || SyncConnectionState.syncing => (
        Icons.cloud_sync_rounded,
        Theme.of(context).colorScheme.primary,
      ),
      SyncConnectionState.idle => (
        Icons.cloud_done_rounded,
        const Color(0xFF52B788),
      ),
      SyncConnectionState.offlinePending => (
        Icons.cloud_queue_rounded,
        const Color(0xFFFFB703),
      ),
      SyncConnectionState.error => (Icons.cloud_off_rounded, Colors.redAccent),
    };

    if (compact) {
      return IconButton(
        onPressed: onTap,
        tooltip: l10n.driveSyncTooltip(state.label),
        icon: Icon(icon, color: color),
      );
    }

    return TextButton.icon(
      onPressed: onTap,
      icon: Icon(icon, size: 18, color: color),
      label: Text(state.label, style: TextStyle(fontSize: 12, color: color)),
    );
  }
}
