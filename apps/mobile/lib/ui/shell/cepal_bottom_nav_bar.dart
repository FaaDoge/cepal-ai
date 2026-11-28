import 'package:flutter/material.dart';
import '../../domain/shell/cepal_main_tab.dart';
import '../theme/cepal_theme_tokens.dart';
import 'cepal_vector_icons.dart';

/// Barra de navegación inferior de 4 pestañas con fondo Berry Active (#631D36)
/// y pestaña activa en blanco (#FFFFFF) con texto/icono Berry (#631D36), fiel a Stitch y HU-01.
class CepalBottomNavBar extends StatelessWidget {
  const CepalBottomNavBar({
    super.key,
    required this.activeTab,
    required this.onSelectTab,
  });

  final CepalMainTab activeTab;
  final ValueChanged<CepalMainTab> onSelectTab;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: CepalThemeTokens.berryActive,
        border: Border(
          top: BorderSide(color: CepalThemeTokens.berryActive, width: 1.0),
        ),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 64.0,
          child: Row(
            children: CepalMainTab.values.map((tab) {
              final isSelected = tab == activeTab;
              final bgColor = isSelected
                  ? CepalThemeTokens.surfaceLight
                  : CepalThemeTokens.berryActive;
              final fgColor = isSelected
                  ? CepalThemeTokens.berryActive
                  : CepalThemeTokens.surfaceLight;

              return Expanded(
                child: Material(
                  color: bgColor,
                  child: InkWell(
                    key: Key('cepal_bottom_tab_${tab.id}'),
                    onTap: () => onSelectTab(tab),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        minHeight: 48.0,
                        minWidth: 48.0,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          CepalVectorIcon(
                            iconKey: tab.iconKey,
                            color: fgColor,
                            size: 20.0,
                            strokeWidth: isSelected ? 2.3 : 2.0,
                          ),
                          const SizedBox(height: 4.0),
                          Text(
                            tab.label,
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: isSelected
                                  ? FontWeight.w700
                                  : FontWeight.w600,
                              color: fgColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }).toList(growable: false),
          ),
        ),
      ),
    );
  }
}
