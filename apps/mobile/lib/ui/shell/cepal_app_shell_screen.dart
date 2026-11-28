import 'package:flutter/material.dart';
import '../../controllers/shell/app_shell_controller.dart';
import '../../domain/shell/cepal_main_tab.dart';
import '../theme/cepal_theme_tokens.dart';
import 'cepal_bottom_nav_bar.dart';
import 'cepal_top_app_bar.dart';

/// Pantalla raíz App Shell de Cepal VidSana (HU-01 / SPEC-001).
class CepalAppShellScreen extends StatefulWidget {
  const CepalAppShellScreen({
    super.key,
    required this.controller,
    this.drawer,
    this.scannerTabBuilder,
    this.historyTabBuilder,
    this.aiAgentTabBuilder,
    this.irrigationTabBuilder,
    this.hoy = '2026-11-28T12:00:00-04:00',
  });

  final AppShellController controller;
  final Widget? drawer;
  final WidgetBuilder? scannerTabBuilder;
  final WidgetBuilder? historyTabBuilder;
  final WidgetBuilder? aiAgentTabBuilder;
  final WidgetBuilder? irrigationTabBuilder;
  final String hoy;

  @override
  State<CepalAppShellScreen> createState() => _CepalAppShellScreenState();
}

class _CepalAppShellScreenState extends State<CepalAppShellScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  void _openDrawer() {
    widget.controller.setDrawerOpen(true, widget.hoy);
    _scaffoldKey.currentState?.openDrawer();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final isDark = widget.controller.isDarkMode;
        final activeTab = widget.controller.activeTab;

        return Theme(
          data: CepalThemeTokens.buildTheme(isDark: isDark),
          child: Scaffold(
            key: _scaffoldKey,
            backgroundColor: isDark
                ? CepalThemeTokens.canvasDark
                : CepalThemeTokens.canvasLight,
            onDrawerChanged: (isOpen) {
              widget.controller.setDrawerOpen(isOpen, widget.hoy);
            },
            appBar: CepalTopAppBar(
              isDarkMode: isDark,
              onOpenDrawer: _openDrawer,
              onToggleTheme: () =>
                  widget.controller.toggleThemeMode(widget.hoy),
              operatorName:
                  widget.controller.preferences.operatorProfile.displayName,
            ),
            drawer: widget.drawer ??
                const Drawer(
                  key: Key('cepal_default_drawer_placeholder'),
                  child: SafeArea(
                    child: Center(child: Text('Catálogo Cepal')),
                  ),
                ),
            body: IndexedStack(
              index: activeTab.indexOrder,
              children: [
                widget.scannerTabBuilder?.call(context) ??
                    const Center(
                      key: Key('tab_view_scanner'),
                      child: Text('Vista Escáner Foliar'),
                    ),
                widget.historyTabBuilder?.call(context) ??
                    Center(
                      key: const Key('tab_view_history'),
                      child: Text(
                        widget.controller.pendingDictamenId != null
                            ? 'Dictamen Activo: ${widget.controller.pendingDictamenId}'
                            : 'Vista Historial Local',
                      ),
                    ),
                widget.aiAgentTabBuilder?.call(context) ??
                    const Center(
                      key: Key('tab_view_ai_agent'),
                      child: Text('Vista Brixy IA'),
                    ),
                widget.irrigationTabBuilder?.call(context) ??
                    const Center(
                      key: Key('tab_view_irrigation'),
                      child: Text('Vista Control de Riego'),
                    ),
              ],
            ),
            bottomNavigationBar: CepalBottomNavBar(
              activeTab: activeTab,
              onSelectTab: (tab) =>
                  widget.controller.selectTab(tab, widget.hoy),
            ),
          ),
        );
      },
    );
  }
}
