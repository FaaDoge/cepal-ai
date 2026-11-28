// Contrato Puro Ejecutable — SPEC-001 (HU-01: Cabecera Global, Modo Oscuro y Barra de Navegación Inferior)

const EMOJI_REGEX = /[\p{Extended_Pictographic}\u{1F300}-\u{1FAFF}]/u;

export function containsEmoji(text) {
  return EMOJI_REGEX.test(String(text ?? ''));
}

export const CEPAL_MAIN_TABS = Object.freeze([
  Object.freeze({ index: 0, id: 'scanner', label: 'Escáner', iconKey: 'lucide_scan_vector' }),
  Object.freeze({ index: 1, id: 'history', label: 'Historial', iconKey: 'lucide_history_vector' }),
  Object.freeze({ index: 2, id: 'aiAgent', label: 'Agente IA', iconKey: 'lucide_bot_vector' }),
  Object.freeze({ index: 3, id: 'irrigation', label: 'Riego', iconKey: 'lucide_droplet_vector' })
]);

export function resolveNextThemeMode(currentThemeMode, hoy) {
  if (!hoy) throw new Error('El parámetro "hoy" es obligatorio');
  const isCurrentlyDark = currentThemeMode === 'dark_cellar_low_glare';
  const nextThemeMode = isCurrentlyDark
    ? 'light_field_high_contrast'
    : 'dark_cellar_low_glare';

  return Object.freeze({
    nextThemeMode,
    topBarActionIconKey: nextThemeMode === 'dark_cellar_low_glare' ? 'sun_vector' : 'moon_vector',
    toggledAtIso: hoy
  });
}

export function evaluateOperatorConnectionBadge(preferencesDto, hoy) {
  if (!hoy) throw new Error('El parámetro "hoy" es obligatorio');
  const nowMs = Date.parse(hoy);
  const lastSyncMs = Date.parse(preferencesDto?.lastSyncIso || hoy);
  const hoursSinceLastSync = Math.max(0, Math.round((nowMs - lastSyncMs) / 3600000));
  const isOfflineReady = preferencesDto?.connectionStatus === 'offline_local_ready';

  return Object.freeze({
    badgeLabel: isOfflineReady ? 'Offline · Respaldo Local Activo' : 'En línea · Sincronizado',
    semanticStatus: 'healthy',
    hoursSinceLastSync,
    syncStaleWarning: hoursSinceLastSync >= 24,
    evaluatedAtIso: hoy
  });
}

export function buildBottomNavTabsMap(activeTabIndex, pendingAlertsByTab = {}, hoy) {
  if (!hoy) throw new Error('El parámetro "hoy" es obligatorio');
  const safeIndex =
    Number.isInteger(activeTabIndex) && activeTabIndex >= 0 && activeTabIndex <= 3
      ? activeTabIndex
      : 0;

  const map = {};
  for (const tab of CEPAL_MAIN_TABS) {
    const isSelected = tab.index === safeIndex;
    map[tab.index] = Object.freeze({
      index: tab.index,
      id: tab.id,
      label: tab.label,
      iconKey: tab.iconKey,
      isSelected,
      bgColor: isSelected ? '#FFFFFF' : '#631D36',
      fgColor: isSelected ? '#631D36' : '#FFFFFF',
      badgeCount: pendingAlertsByTab[tab.id] ?? 0,
      minTouchDp: 48
    });
  }
  return Object.freeze(map);
}

export function computeTabTransitionEffects(previousTabIndex, nextTabIndex, isDrawerOpen, hoy) {
  if (!hoy) throw new Error('El parámetro "hoy" es obligatorio');
  const targetTabIndex =
    Number.isInteger(nextTabIndex) && nextTabIndex >= 0 && nextTabIndex <= 3 ? nextTabIndex : 0;
  const shouldPauseCameraStream = targetTabIndex !== 0 || Boolean(isDrawerOpen);

  return Object.freeze({
    previousTabIndex,
    targetTabIndex,
    shouldPauseCameraStream,
    shouldResumeCameraStream: !shouldPauseCameraStream,
    transitionAtIso: hoy
  });
}

export function buildAppShellStateMap(preferencesDto, isDrawerOpen, pendingDictamenId, hoy) {
  if (!hoy) throw new Error('El parámetro "hoy" es obligatorio');
  const hasPendingDictamen =
    typeof pendingDictamenId === 'string' && pendingDictamenId.trim().length > 0;
  const activeTabIndex = hasPendingDictamen
    ? 1
    : Math.min(3, Math.max(0, Number(preferencesDto?.activeTabIndex ?? 0)));
  const historySubView = hasPendingDictamen ? 'DICTAMEN_DETAIL' : 'HISTORY_LIST';

  const isDark = preferencesDto?.themeMode === 'dark_cellar_low_glare';
  const theme = Object.freeze({
    mode: isDark ? 'dark_cellar_low_glare' : 'light_field_high_contrast',
    canvasBg: isDark ? '#141110' : '#FAF7F5',
    surfaceBg: isDark ? '#1E1918' : '#FFFFFF',
    surfaceElevatedBg: isDark ? '#292321' : '#FDFBFA',
    surfaceSunkenBg: isDark ? '#2E2724' : '#F3EEEB',
    primaryText: isDark ? '#F5F0EC' : '#1F1A18',
    secondaryText: isDark ? '#C4B9B3' : '#5E544F',
    tertiaryText: isDark ? '#9D918B' : '#756A64',
    primaryBerryHex: isDark ? '#A93D63' : '#902C4E',
    primaryBerryActiveHex: '#631D36',
    secondaryLimeHex: '#D4E990',
    onSecondaryLimeTextHex: '#2F3B12',
    outlineSubtleHex: isDark ? '#38302D' : '#E7E0DC',
    toggleButtonIconKey: isDark ? 'sun_vector' : 'moon_vector',
    buttonBorderRadiusPx: 9999
  });

  const badge = evaluateOperatorConnectionBadge(preferencesDto, hoy);
  const topBar = Object.freeze({
    leftDrawerButton: Object.freeze({
      iconKey: 'lucide_menu_vector',
      minTouchDp: 48,
      isOpen: Boolean(isDrawerOpen)
    }),
    centerBrand: Object.freeze({
      title: 'Cepal',
      logoVectorKey: 'lucide_grape_vector'
    }),
    rightThemeButton: Object.freeze({
      iconKey: theme.toggleButtonIconKey,
      minTouchDp: 48
    }),
    rightProfileButton: Object.freeze({
      iconKey: 'lucide_user_vector',
      minTouchDp: 48,
      operatorName: preferencesDto?.operatorProfile?.displayName ?? 'Viticultor Campo',
      connectionBadge: badge.badgeLabel,
      syncStaleWarning: badge.syncStaleWarning
    })
  });

  const bottomTabs = buildBottomNavTabsMap(activeTabIndex, {}, hoy);
  const shouldPauseCameraStream = activeTabIndex !== 0 || Boolean(isDrawerOpen);

  return Object.freeze({
    evaluatedAtIso: hoy,
    activeTabIndex,
    historySubView,
    pendingDictamenId: hasPendingDictamen ? pendingDictamenId : null,
    shouldPauseCameraStream,
    theme,
    topBar,
    bottomTabs
  });
}
