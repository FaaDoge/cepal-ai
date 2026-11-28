import test from 'node:test';
import assert from 'node:assert/strict';
import {
  QUICK_SUGGESTION_CHIPS,
  resolveBrixyHeaderStatus,
  matchAgronomicProtocolResponse,
  buildBrixyChatStateMap
} from './brixy_logic_contract.mjs';

const HOY = '2026-11-28T12:00:00-04:00';

test('SPEC-006 [RF-06.1, RF-06.5]: resolveBrixyHeaderStatus muestra En línea · Asistente Vitivinícola o modo sin conexión con versión Agro v2.4', () => {
  const onlineHeader = resolveBrixyHeaderStatus(true, 'Agro v2.4', HOY);
  assert.equal(onlineHeader.assistantName, 'Brixy IA');
  assert.equal(onlineHeader.availabilityLabel, 'En línea · Asistente Vitivinícola');
  assert.equal(onlineHeader.engineVersion, 'Agro v2.4');
  assert.equal(onlineHeader.evaluatedAtIso, HOY);

  const offlineHeader = resolveBrixyHeaderStatus(false, 'Agro v2.4', HOY);
  assert.equal(
    offlineHeader.availabilityLabel,
    'Sin conexión · Protocolos Locales Activos'
  );
});

test('SPEC-006 [RF-06.2, RF-06.3]: QUICK_SUGGESTION_CHIPS incluye Dosis azufre Oídio y Riego en envero, y matchAgronomicProtocolResponse devuelve 3 tarjetas de acción', () => {
  const labels = QUICK_SUGGESTION_CHIPS.map((c) => c.label);
  assert.equal(labels.includes('Dosis azufre Oídio'), true);
  assert.equal(labels.includes('Riego en envero'), true);

  const oidioReply = matchAgronomicProtocolResponse('Dosis azufre Oídio', null, true, HOY);
  assert.equal(oidioReply.sender, 'brixy_assistant');
  assert.equal(oidioReply.isOfflineGenerated, true);
  assert.equal(oidioReply.timestampIso, HOY);
  assert.equal(oidioReply.actionCards.length, 3);
  assert.deepEqual(
    oidioReply.actionCards.map((c) => c.category),
    ['preventive_application', 'canopy_management', 'field_monitoring']
  );

  const enveroReply = matchAgronomicProtocolResponse('Riego en envero', null, false, HOY);
  assert.equal(enveroReply.text.includes('déficit hídrico controlado'), true);
  assert.equal(enveroReply.actionCards.length, 3);
});

test('SPEC-006 [RF-06.4]: buildBrixyChatStateMap adjunta contexto de Dictamen (HU-04) y conserva conversaciones previas offline', () => {
  const dictamenCtx = {
    dictamenId: 'DIC-2026-0042',
    pathogenCommonName: 'Mildiu de la Vid',
    blockAndLotLabel: 'Parcela Norte · Lote 4',
    confidencePercent: 94
  };

  const stateMap = buildBrixyChatStateMap(
    [],
    [{ sessionId: 'SES-01', title: 'Consulta Mildiu Lote 2' }],
    false,
    'Agro v2.4',
    'Dosis preventiva',
    dictamenCtx,
    HOY
  );

  assert.equal(stateMap.header.previousSessionsCount, 1);
  assert.equal(stateMap.activeDictamenBanner.pathogenCommonName, 'Mildiu de la Vid');
  assert.equal(stateMap.inputBar.isSendEnabled, true);
});
