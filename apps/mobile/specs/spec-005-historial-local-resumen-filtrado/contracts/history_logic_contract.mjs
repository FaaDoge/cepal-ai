// Contrato Puro Ejecutable — SPEC-005 (HU-05: Listado de Historial Local, Resumen Sanitario y Filtrado)

export const HISTORY_FILTER_CATEGORIES = Object.freeze([
  Object.freeze({ key: 'todas', label: 'Todas' }),
  Object.freeze({ key: 'mildiu', label: 'Mildiu' }),
  Object.freeze({ key: 'oidio', label: 'Oídio' }),
  Object.freeze({ key: 'botrytis', label: 'Botrytis' }),
  Object.freeze({ key: 'hoja_sana', label: 'Hoja Sana' })
]);

export const SAMPLE_SAVED_RECORDS = Object.freeze([
  Object.freeze({
    dictamenId: 'DIC-2026-0042',
    thumbnailPath: 'assets/mocks/leaf_mildiu.jpg',
    blockName: 'Cuartel Sur',
    lotName: 'Lote 2',
    analyzedAtIso: '2026-11-28T10:42:00-04:00',
    diagnosisLabel: 'Mildiu',
    pathogenScientificName: 'Plasmopara viticola',
    categoryKey: 'mildiu',
    confidencePercent: 94,
    riskLevel: 'alerta',
    riskBadgeLabel: 'Riesgo Alto'
  }),
  Object.freeze({
    dictamenId: 'DIC-2026-0041',
    thumbnailPath: 'assets/mocks/leaf_oidio.jpg',
    blockName: 'Cuartel Norte',
    lotName: 'Lote 4',
    analyzedAtIso: '2026-11-28T08:15:00-04:00',
    diagnosisLabel: 'Oídio',
    pathogenScientificName: 'Uncinula necator',
    categoryKey: 'oidio',
    confidencePercent: 91,
    riskLevel: 'alerta',
    riskBadgeLabel: 'Riesgo Medio'
  }),
  Object.freeze({
    dictamenId: 'DIC-2026-0040',
    thumbnailPath: 'assets/mocks/leaf_botrytis.jpg',
    blockName: 'Parcela Este',
    lotName: 'Lote 1',
    analyzedAtIso: '2026-11-27T17:20:00-04:00',
    diagnosisLabel: 'Botrytis',
    pathogenScientificName: 'Botrytis cinerea',
    categoryKey: 'botrytis',
    confidencePercent: 96,
    riskLevel: 'critico',
    riskBadgeLabel: 'Crítico'
  }),
  Object.freeze({
    dictamenId: 'DIC-2026-0039',
    thumbnailPath: 'assets/mocks/leaf_healthy.jpg',
    blockName: 'Parral Central',
    lotName: 'Lote 3',
    analyzedAtIso: '2026-11-27T11:10:00-04:00',
    diagnosisLabel: 'Hoja Sana',
    pathogenScientificName: 'Vitis vinifera',
    categoryKey: 'hoja_sana',
    confidencePercent: 98,
    riskLevel: 'sana',
    riskBadgeLabel: 'Óptimo'
  })
]);

export function normalizeSearchText(input) {
  return String(input ?? '')
    .toLowerCase()
    .normalize('NFD')
    .replace(/[\u0300-\u036f]/g, '')
    .trim();
}

export function computeSanitaryDistribution(savedRecords, hoy) {
  if (!hoy) throw new Error('El parámetro "hoy" es obligatorio');
  const total = Array.isArray(savedRecords) ? savedRecords.length : 0;
  let sanaCount = 0;
  let alertaCount = 0;
  let criticoCount = 0;

  for (const r of savedRecords ?? []) {
    if (r.riskLevel === 'sana') sanaCount++;
    else if (r.riskLevel === 'alerta') alertaCount++;
    else if (r.riskLevel === 'critico') criticoCount++;
  }

  if (total === 0) {
    return Object.freeze({
      totalSavedRecords: 0,
      sanaCount: 0,
      sanaPercent: 0,
      alertaCount: 0,
      alertaPercent: 0,
      criticoCount: 0,
      criticoPercent: 0,
      computedAtIso: hoy
    });
  }

  const sanaPercent = Number(((sanaCount * 100) / total).toFixed(1));
  const alertaPercent = Number(((alertaCount * 100) / total).toFixed(1));
  const criticoPercent = Number((100 - sanaPercent - alertaPercent).toFixed(1));

  return Object.freeze({
    totalSavedRecords: total,
    sanaCount,
    sanaPercent,
    alertaCount,
    alertaPercent,
    criticoCount,
    criticoPercent,
    computedAtIso: hoy
  });
}

export function filterAndSortHistoryRecords(savedRecords, categoryFilter, searchQuery, hoy) {
  if (!hoy) throw new Error('El parámetro "hoy" es obligatorio');
  const activeCat = categoryFilter || 'todas';
  const normalizedQuery = normalizeSearchText(searchQuery);
  const dayHoy = String(hoy).slice(0, 10);

  const sorted = [...(savedRecords ?? [])].sort(
    (a, b) => Date.parse(b.analyzedAtIso) - Date.parse(a.analyzedAtIso)
  );

  const filtered = [];
  for (const rec of sorted) {
    const matchesCat = activeCat === 'todas' || rec.categoryKey === activeCat;
    const searchable = normalizeSearchText(
      `${rec.blockName} ${rec.lotName} ${rec.diagnosisLabel} ${rec.pathogenScientificName ?? ''}`
    );
    const matchesQuery = normalizedQuery === '' || searchable.includes(normalizedQuery);

    if (matchesCat && matchesQuery) {
      const recDay = String(rec.analyzedAtIso).slice(0, 10);
      const recTime = String(rec.analyzedAtIso).slice(11, 16);
      const dateTimeLabel = recDay === dayHoy ? `Hoy, ${recTime}` : `${recDay}, ${recTime}`;

      filtered.push(
        Object.freeze({
          dictamenId: rec.dictamenId,
          thumbnailPath: rec.thumbnailPath,
          thumbnailCachePx: 128,
          blockAndLotLabel: `${rec.blockName} - ${rec.lotName}`,
          dateTimeLabel,
          diagnosisLabel: rec.diagnosisLabel,
          confidenceLabel: `${rec.confidencePercent}%`,
          riskLevel: rec.riskLevel,
          riskBadgeLabel: rec.riskBadgeLabel ?? 'Alerta',
          actionButtonLabel: 'Ver Dictamen'
        })
      );
    }
  }

  return Object.freeze(filtered);
}

export function buildHistoryOverviewStateMap(
  savedRecords,
  activeCategoryFilter,
  rawSearchQuery,
  selectedDictamenId,
  hoy
) {
  if (!hoy) throw new Error('El parámetro "hoy" es obligatorio');
  const dist = computeSanitaryDistribution(savedRecords, hoy);
  const filteredCards = filterAndSortHistoryRecords(
    savedRecords,
    activeCategoryFilter,
    rawSearchQuery,
    hoy
  );

  const recordsById = {};
  for (const rec of savedRecords ?? []) {
    recordsById[rec.dictamenId] = rec;
  }

  const isViewingDetail =
    Boolean(selectedDictamenId) && Boolean(recordsById[selectedDictamenId]);

  const filterChips = HISTORY_FILTER_CATEGORIES.map((c) =>
    Object.freeze({
      key: c.key,
      label: c.label,
      isSelected: c.key === (activeCategoryFilter || 'todas'),
      minTouchDp: 38
    })
  );

  return Object.freeze({
    evaluatedAtIso: hoy,
    activeMode: isViewingDetail ? 'DICTAMEN_DETAIL_VIEW' : 'HISTORY_LIST_VIEW',
    selectedDictamen: isViewingDetail ? recordsById[selectedDictamenId] : null,
    summaryCard: Object.freeze({
      title: 'Historial Local',
      subtitle: 'Guardado en dispositivo • Sin conexión',
      totalSavedRecords: dist.totalSavedRecords,
      totalBadgeLabel: `${dist.totalSavedRecords} registros`,
      segments: Object.freeze({
        sana: Object.freeze({
          count: dist.sanaCount,
          percent: dist.sanaPercent,
          colorHex: '#D4E990',
          label: `Sana ${dist.sanaPercent}%`
        }),
        alerta: Object.freeze({
          count: dist.alertaCount,
          percent: dist.alertaPercent,
          colorHex: '#9A5B00',
          label: `Alerta ${dist.alertaPercent}%`
        }),
        critico: Object.freeze({
          count: dist.criticoCount,
          percent: dist.criticoPercent,
          colorHex: '#B42318',
          label: `Crítico ${dist.criticoPercent}%`
        })
      })
    }),
    searchAndFilters: Object.freeze({
      searchQuery: rawSearchQuery ?? '',
      activeCategoryFilter: activeCategoryFilter || 'todas',
      filterChips: Object.freeze(filterChips)
    }),
    filteredCards,
    recordsById: Object.freeze(recordsById)
  });
}
