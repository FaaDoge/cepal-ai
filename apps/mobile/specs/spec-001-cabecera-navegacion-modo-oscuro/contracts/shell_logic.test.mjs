import test from 'node:test';
import assert from 'node:assert/strict';
import {
  CEPAL_MAIN_TABS,
  resolveNextThemeMode,
  evaluateOperatorConnectionBadge,
  buildBottomNavTabsMap,
  computeTabTransitionEffects,
  buildAppShellStateMap,
  containsEmoji
} from './shell_logic_contract.mjs';

const HOY = '2026-11-28T12:00:00-04:00';

test('SPEC-001 [RF-01.4]: CEPAL_MAIN_TABS contiene exactamente las 4 pestañas en orden y sin emojis', () => {
  assert.equal(CEPAL_MAIN_TABS.length, 4);
  assert.deepEqual(
    CEPAL_MAIN_TABS.map((t) => t.label),
    ['Escáner', 'Historial', 'Agente IA', 'Riego']
  );
  for (const tab of CEPAL_MAIN_TABS) {
    assert.equal(containsEmoji(tab.label), false);
    assert.equal(containsEmoji(tab.iconKey), false);
  }
});

test('SPEC-001 [RF-01.2]: resolveNextThemeMode alterna entre modo claro y oscuro usando parámetro hoy', () => {
  const toDark = resolveNextThemeMode('light_field_high_contrast', HOY);
  assert.equal(toDark.nextThemeMode, 'dark_cellar_low_glare');
  assert.equal(toDark.topBarActionIconKey, 'sun_vector');
  assert.equal(toDark.toggledAtIso, HOY);

  const toLight = resolveNextThemeMode('dark_cellar_low_glare', HOY);
  assert.equal(toLight.nextThemeMode, 'light_field_high_contrast');
  assert.equal(toLight.topBarActionIconKey, 'moon_vector');
  assert.equal(toLight.toggledAtIso, HOY);
});

test('SPEC-001 [RF-01.3]: evaluateOperatorConnectionBadge calcula antigüedad respecto a hoy', () => {
  const recentDto = {
    connectionStatus: 'offline_local_ready',
    lastSyncIso: '2026-11-28T08:00:00-04:00'
  };
  const badgeRecent = evaluateOperatorConnectionBadge(recentDto, HOY);
  assert.equal(badgeRecent.semanticStatus, 'healthy');
  assert.equal(badgeRecent.hoursSinceLastSync, 4);
  assert.equal(badgeRecent.syncStaleWarning, false);

  const staleDto = {
    connectionStatus: 'offline_local_ready',
    lastSyncIso: '2026-11-26T12:00:00-04:00'
  };
  const badgeStale = evaluateOperatorConnectionBadge(staleDto, HOY);
  assert.equal(badgeStale.hoursSinceLastSync, 48);
  assert.equal(badgeStale.syncStaleWarning, true);
});

test('SPEC-001 [RF-01.4]: buildBottomNavTabsMap marca la pestaña activa y respeta tokens VidSana (#631D36 / #FFFFFF)', () => {
  const tabsMap = buildBottomNavTabsMap(2, {}, HOY);
  assert.equal(Object.keys(tabsMap).length, 4);
  assert.equal(tabsMap[2].label, 'Agente IA');
  assert.equal(tabsMap[2].isSelected, true);
  assert.equal(tabsMap[2].bgColor, '#FFFFFF');
  assert.equal(tabsMap[2].fgColor, '#631D36');
  assert.equal(tabsMap[0].isSelected, false);
  assert.equal(tabsMap[0].bgColor, '#631D36');
  assert.equal(tabsMap[0].fgColor, '#FFFFFF');
});

test('SPEC-001 [RF-01.5]: computeTabTransitionEffects y buildAppShellStateMap pausan cámara y redirigen a Historial con Dictamen', () => {
  const effect = computeTabTransitionEffects(0, 1, false, HOY);
  assert.equal(effect.shouldPauseCameraStream, true);

  const preferencesDto = {
    themeMode: 'light_field_high_contrast',
    activeTabIndex: 0,
    connectionStatus: 'offline_local_ready',
    lastSyncIso: '2026-11-28T10:00:00-04:00',
    operatorProfile: {
      operatorId: 'OP-01',
      displayName: 'Viticultor Campo',
      assignedVineyard: 'Cuartel Norte - Lote 4'
    }
  };

  const redirectedState = buildAppShellStateMap(preferencesDto, false, 'DIC-2026-0042', HOY);
  assert.equal(redirectedState.activeTabIndex, 1);
  assert.equal(redirectedState.historySubView, 'DICTAMEN_DETAIL');
  assert.equal(redirectedState.pendingDictamenId, 'DIC-2026-0042');
  assert.equal(redirectedState.shouldPauseCameraStream, true);
  assert.equal(redirectedState.theme.primaryBerryHex, '#902C4E');
  assert.equal(redirectedState.theme.secondaryLimeHex, '#D4E990');
  assert.equal(redirectedState.theme.onSecondaryLimeTextHex, '#2F3B12');
});
