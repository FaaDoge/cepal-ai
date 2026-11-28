import 'package:flutter/material.dart';
import '../../data/remote/cepal_cloud_connector.dart';
import '../theme/cepal_theme_tokens.dart';
import 'cepal_vector_icons.dart';

/// Barra superior fija de Cepal VidSana con acceso interactivo a Sesión JWT y Sincronización Cloud.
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

  void _showAccountAndSyncDialog(BuildContext context) {
    final emailCtrl = TextEditingController(
      text: CepalCloudConnector.instance.currentEmail,
    );
    final passCtrl = TextEditingController(text: 'passwordSeguro2026');
    final nameCtrl = TextEditingController(
      text: CepalCloudConnector.instance.currentFarmerName,
    );
    String statusMsg = CepalCloudConnector.instance.isBackendConnected
        ? '✓ Tu cuenta está conectada y tus datos están respaldados'
        : 'Ingresa tus datos para respaldar tus diagnósticos y riegos';

    showDialog<void>(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            return AlertDialog(
              title: const Text(
                'Mi Cuenta de Productor',
                style: TextStyle(
                  fontSize: 16.0,
                  fontWeight: FontWeight.w700,
                  color: CepalThemeTokens.berry,
                ),
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10.0),
                      decoration: BoxDecoration(
                        color: CepalThemeTokens.lime.withValues(alpha: 0.35),
                        borderRadius: BorderRadius.circular(12.0),
                      ),
                      child: Text(
                        statusMsg,
                        style: const TextStyle(
                          fontSize: 12.0,
                          fontWeight: FontWeight.w700,
                          color: CepalThemeTokens.onLimeText,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12.0),
                    TextField(
                      controller: nameCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Tu nombre',
                        isDense: true,
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 10.0),
                    TextField(
                      controller: emailCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Correo electrónico',
                        isDense: true,
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 10.0),
                    TextField(
                      controller: passCtrl,
                      obscureText: true,
                      decoration: const InputDecoration(
                        labelText: 'Contraseña',
                        isDense: true,
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(ctx).pop(),
                  child: const Text('Cerrar'),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: CepalThemeTokens.berry,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () async {
                    setModalState(() {
                      statusMsg =
                          'Conectando tu cuenta y guardando tus datos...';
                    });
                    final ok = await CepalCloudConnector.instance
                        .switchFarmerAccount(
                          email: emailCtrl.text.trim(),
                          password: passCtrl.text,
                          name: nameCtrl.text.trim(),
                        );
                    setModalState(() {
                      statusMsg = ok
                          ? '✓ Cuenta conectada como ${nameCtrl.text.trim()}'
                          : 'No se pudo conectar en este momento. Tus datos siguen guardados en el celular.';
                    });
                  },
                  child: const Text('Guardar y Conectar'),
                ),
              ],
            );
          },
        );
      },
    );
  }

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
                // Botón Izquierdo: Menú Lateral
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

                // Centro: Marca Cepal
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

                // Derecha: Perfil Interactivo (Botón de tema oculto)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (!CepalCloudConnector.instance.isEnabled) ...[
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
                                iconKey: isDarkMode
                                    ? 'sun_vector'
                                    : 'moon_vector',
                                color: iconColor,
                                size: 20.0,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8.0),
                    ],
                    Semantics(
                      label: 'Perfil de $operatorName',
                      child: InkWell(
                        customBorder: const CircleBorder(),
                        onTap: () => _showAccountAndSyncDialog(context),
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
