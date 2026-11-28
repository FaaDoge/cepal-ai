import 'package:flutter/material.dart';
import '../theme/cepal_theme_tokens.dart';
import 'cepal_vector_icons.dart';

/// Barra superior fija de Cepal VidSana siguiendo fielmente Stitch y HU-01.
class CepalTopAppBar extends StatelessWidget implements PreferredSizeWidget {
  const CepalTopAppBar({
    super.key,
    required this.isDarkMode,
    required this.onOpenDrawer,
    required this.onToggleTheme,
    this.operatorName = 'Viticultor Campo',
  });

  final bool isDarkMode;
  final VoidCallback onOpenDrawer;
  final VoidCallback onToggleTheme;
  final String operatorName;

  @override
  Size get preferredSize => const Size.fromHeight(64.0);

  @override
  Widget build(BuildContext context) {
    final surfaceBg = isDarkMode
        ? CepalThemeTokens.surfaceDark
        : CepalThemeTokens.surfaceLight;
    final borderColor = isDarkMode
        ? CepalThemeTokens.outlineSubtleDark
        : CepalThemeTokens.outlineSubtleLight;
    final primaryBerry = isDarkMode
        ? CepalThemeTokens.berryDark
        : CepalThemeTokens.berry;
    final iconColor = isDarkMode
        ? CepalThemeTokens.onSurfaceDark
        : CepalThemeTokens.onSurfaceLight;

    return Container(
      decoration: BoxDecoration(
        color: surfaceBg,
        border: Border(
          bottom: BorderSide(color: borderColor, width: 1.0),
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: SizedBox(
          height: 64.0,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Botón Izquierdo: Menú Lateral (48x48 dp touch target, pill-rounded)
                SizedBox(
                  width: 48.0,
                  height: 48.0,
                  child: Material(
                    color: Colors.transparent,
                    shape: const StadiumBorder(),
                    child: InkWell(
                      key: const Key('cepal_drawer_toggle_btn'),
                      customBorder: const StadiumBorder(),
                      onTap: onOpenDrawer,
                      child: Container(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: borderColor),
                        ),
                        alignment: Alignment.center,
                        child: CepalVectorIcon(
                          iconKey: 'lucide_menu_vector',
                          color: iconColor,
                          size: 20.0,
                        ),
                      ),
                    ),
                  ),
                ),

                // Centro: Marca Cepal con icono vectorial de racimo/vid
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 36.0,
                      height: 36.0,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: primaryBerry.withValues(alpha: 0.12),
                        border: Border.all(
                          color: primaryBerry.withValues(alpha: 0.24),
                        ),
                      ),
                      alignment: Alignment.center,
                      child: CepalVectorIcon(
                        iconKey: 'lucide_grape_vector',
                        color: primaryBerry,
                        size: 20.0,
                      ),
                    ),
                    const SizedBox(width: 8.0),
                    Text(
                      'Cepal',
                      key: const Key('cepal_brand_title'),
                      style: TextStyle(
                        fontSize: 17.0,
                        fontWeight: FontWeight.w700,
                        color: primaryBerry,
                        letterSpacing: -0.2,
                      ),
                    ),
                  ],
                ),

                // Derecha: Botón Modo Oscuro (Luna/Sol) y Perfil
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      width: 48.0,
                      height: 48.0,
                      child: Material(
                        color: Colors.transparent,
                        shape: const StadiumBorder(),
                        child: InkWell(
                          key: const Key('cepal_theme_toggle_btn'),
                          customBorder: const StadiumBorder(),
                          onTap: onToggleTheme,
                          child: Container(
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(color: borderColor),
                            ),
                            alignment: Alignment.center,
                            child: CepalVectorIcon(
                              key: ValueKey(
                                isDarkMode ? 'sun_vector' : 'moon_vector',
                              ),
                              iconKey: isDarkMode ? 'sun_vector' : 'moon_vector',
                              color: iconColor,
                              size: 20.0,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8.0),
                    Semantics(
                      label: 'Perfil de $operatorName',
                      child: Container(
                        key: const Key('cepal_profile_badge'),
                        width: 40.0,
                        height: 40.0,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: primaryBerry,
                        ),
                        alignment: Alignment.center,
                        child: const CepalVectorIcon(
                          iconKey: 'lucide_user_vector',
                          color: Colors.white,
                          size: 18.0,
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
    );
  }
}
